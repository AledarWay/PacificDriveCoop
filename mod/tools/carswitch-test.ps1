# Repeated switching between the own car and the other's (owner, 2026-11-13): each side own -> other -> own ->
# other, to catch bugs that only show up on a SECOND entry (a stale door/seat/highlight left from the first visit,
# the lever/key still wired to the car just left, a light state bled from the other car). At every switch point
# both sides' full car readouts (stateLine: every part's health/fuel/battery/wear; lights; door-open flags) are
# compared between this side's own car and the other side's twin VIEW of it - a generic sync check, not just the
# few fields the other tests happen to look at.
# -SetupOnly: the pair in the zone with the sync running, nothing checked (probes by hand); -Reuse: such a pair.
param([ValidateSet('host','guest','both')][string]$Disconnect, [switch]$Keep, [switch]$Reuse, [switch]$SetupOnly)
$root = "C:\PacificDriveCoop"; $t = "$root\mod\tools"; $inst = "$root\local\instances"
$hd = "$inst\host\coopdev"; $cd = "$inst\client\coopdev"
$lib = "CoopSync = dofile('C:/PacificDriveCoop/mod/CoopSync/Scripts/spawnsync.lua') CoopSyncState = dofile('C:/PacificDriveCoop/mod/CoopSync/Scripts/statesync.lua') CoopPlayers = dofile('C:/PacificDriveCoop/mod/CoopSync/Scripts/playersync.lua')"
function Send($dir, [string]$code) {
    $f = "$dir\_send.lua"; Set-Content $f $code -Encoding ascii
    (((& "$t\send.ps1" -File $f -Dir $dir -TimeoutSec 120) -split "`r?`n" | Where-Object { $_ -match '^(OK|RUNTIME|COMPILE)' }) -join ' ') -replace '^OK ', ''
}
function P($p) { $p.Replace('\', '/') }
function KV($s) { $h = @{}; foreach ($kv in ($s -split ' ')) { $k, $v = $kv -split '=', 2; if ($v -ne $null) { $h[$k] = $v } }; $h['raw'] = $s; $h }
$script:pass = 0; $script:fail = 0
function Check($name, [bool]$ok, $detail) {
    if ($ok) { $script:pass++ } else { $script:fail++ }
    "  [{0}] {1} -- {2}" -f $(if ($ok) { 'PASS' } else { 'FAIL' }), $name, $detail
}

if (-not $Reuse) {
    Get-Process PenDriverPro-Win64-Shipping -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
    & "$t\deploy.ps1"
    "=== 0. the guest joins with its own car"
    & "$t\sync-test.ps1" -KeepHost -KeepClient -Net -GuestJoin | Select-String 'arrived|matched on client'
    $sess = @{}; Get-Content "$inst\net-session.txt" | ForEach-Object { $k, $v = $_ -split '=', 2; $sess[$k] = $v }
    # (the guest's own car beside the host's, never ahead of it - cars-test's own freeSpot placement, item 8b note)
    "  guest car aside: " + (Send $cd "local c = FindFirstOf('BP_CarManager_C').NewCarActor local R = dofile('$($t.Replace('\', '/'))/../CoopSync/Scripts/runsync.lua') local at = $(Send $hd "local c = FindFirstOf('BP_CarManager_C').NewCarActor local l, r = c:K2_GetActorLocation(), c:K2_GetActorRotation() return string.format('{X=%.1f,Y=%.1f,Z=%.1f,Yaw=%.2f}', l.X, l.Y, l.Z, r.Yaw)") local fy, ry = math.rad(at.Yaw), math.rad(at.Yaw + 90) local to, why = R.freeSpot(c, at, function(q) local dx, dy = q.X - at.X, q.Y - at.Y local along, side = dx * math.cos(fy) + dy * math.sin(fy), dx * math.cos(ry) + dy * math.sin(ry) return dx * dx + dy * dy < 450 ^ 2 or (along > 0 and math.abs(side) < 350) end) c.RootComponent:SetSimulatePhysics(false) c:K2_SetActorLocationAndRotation(to, { Pitch = 0, Yaw = at.Yaw, Roll = 0 }, false, {}, true) c.RootComponent:SetSimulatePhysics(true) c.RootComponent:SetPhysicsLinearVelocity({ X = 0, Y = 0, Z = -50 }, false, FName('None')) return 'moved: ' .. tostring(why)")
    Start-Sleep 3
    "host: " + (Send $hd "CoopSyncNative = true $lib CoopSyncState.start(CoopSync, 'host', '$(P $sess.hchan)') return CoopPlayers.start(CoopSync, 'host', '$(P $sess.hchan)')")
    "client: " + (Send $cd "CoopSyncNative = true $lib CoopSyncState.start(CoopSync, 'client', '$(P $sess.cchan)', '$(P "$($sess.cchan)\inbox\host-spawnlist.tsv")') return CoopPlayers.start(CoopSync, 'client', '$(P $sess.cchan)', { ownCar = true })")
    Start-Sleep 15 # the car layouts come every 10 s
}
if ($SetupOnly) { "=== pair ready (probes by hand; carswitch-test -Reuse runs the checks)"; return }

function InCar($dir) { Send $dir "local a = FindFirstOf('PlayerController').Pawn:GetAttachParentActor() return tostring(a ~= nil and a:IsValid())" }
function Ghost($dir) { KV (Send $dir "return CoopPlayers.ghostInfo()") }
function Twin() { "local T = CoopPlayers.twinModule() local tw for _, c in ipairs(FindAllOf('BP_PlayerCarNew_C') or {}) do if c:IsValid() and T.isTwin(c) then tw = c end end" }
function OwnAt($dir) { Send $dir "local l = CoopPlayers.twinModule().ownCar():K2_GetActorLocation() return string.format('%.0f,%.0f', l.X, l.Y)" }
function Moved($a, $b) { $p = $a -split ','; $q = $b -split ','; [math]::Round([math]::Sqrt(([double]$q[0] - [double]$p[0]) * ([double]$q[0] - [double]$p[0]) + ([double]$q[1] - [double]$p[1]) * ([double]$q[1] - [double]$p[1]))) }
function E($dir, [string]$pre) { Send $dir "$pre $(Get-Content "$t\cmds\car-e.lua" -Raw)" }
# look at the other's twin driver door until the game highlights it, then E (cars-test's Tap, trimmed to door 1 only)
$look = Get-Content "$t\cmds\twin-parts-look.lua" -Raw
# No blind E when the aim missed (cars-test's own safeguard - an E on something else got the host into
# the car and the next spot's try started seated, 2026-11-10); returns whether it actually found and tapped the door
function TapDriver($dir, $dx, $which, [switch]$AimOnly) {
    $own = ($which -eq 'own').ToString().ToLowerInvariant()
    $h = ''
    foreach ($dz in 0, 20, -20, 40, -40) {
        Send $dir "LOOK_OWN = $own LOOK_DX = $dx LOOK_DZ = $dz LOOK_SLOT = 'DoorsFL' $look" | Out-Null
        Start-Sleep -Milliseconds 500
        $h = Send $dir "local h = FindFirstOf('BP_HighlightManager_C').CurrentHighlight return CoopPlayers.driverDoorAimed() == '$which' and '1' or (h and h:IsValid() and h:GetFName():ToString() or '-')"
        if ($h -match "^(OK )?1\s*$") { break }
    }
    if ($h -notmatch "^(OK )?1\s*$") { return @{ ok = $false; msg = "no E (highlighted: $($h.Trim()))" } }
    if ($AimOnly) { return @{ ok = $true } }
    Send $dir "local p = FindFirstOf('PlayerController').Pawn p['Command Interact'](p, true) Dev.after(100, function() local q = FindFirstOf('PlayerController').Pawn q['Command Interact'](q, false) end) return 'E'" | Out-Null
    @{ ok = $true; msg = "tap driver door (highlighted: $($h.Trim()))" }
}
function StepAwayFromOwn($dir) {
    Send $dir "local p = FindFirstOf('PlayerController').Pawn local car = CoopPlayers.twinModule().ownCar() local l, r = car:K2_GetActorLocation(), car:GetActorRightVector() p:K2_SetActorLocation({ X = l.X - r.X * 500, Y = l.Y - r.Y * 500, Z = l.Z + 80 }, false, {}, true) return 'away'"
}
# A posed twin door can be open with physics disabled. Compare physical angles
# against the same 20 degree cutoff used by the game sync.
# every readable car indicator at once: part health/fuel/battery/wear (stateLine), how many lamps are lit, and
# which of the 5 doors are open - of the local player's OWN car, or of this side's view of the OTHER's (twin)
$metricsFn = "local function CSW_metrics(which) local T = CoopPlayers.twinModule() local car if which == 'own' then car = T.ownCar() else for _, c in ipairs(FindAllOf('BP_PlayerCarNew_C') or {}) do if c:IsValid() and T.isTwin(c) then car = c end end end if not (car and car:IsValid()) then return 'NOCAR' end local cont if which == 'twin' then cont = T.twinContainer(car) if not cont then return 'NOCONTAINER' end end local st = T.stateLine(cont) or '' local capFuel = -1 for _, cap in ipairs(FindAllOf('BP_FuelableComponent_GasCap_C') or {}) do local parent = cap.CarActor if parent and parent:IsValid() and parent:GetAddress() == car:GetAddress() then local f = {} cap:GetFuelStatus(f,{},{},{},{},{},{}) capFuel = f.Fuel or -1 break end end local li = T.lightLine(car, cont) or '' local lit = 0 for v, h in li:gmatch('=([%d.]+)(h?)') do if tonumber(v) > 0.5 and h == '' then lit = lit + 1 end end local doors = {} local k = StaticFindObject('/Script/Engine.Default__KismetMathLibrary') for n = 1,5 do local d=T.door(car,n) local rel=k:ComposeTransforms(d.MainMesh:K2_GetComponentToWorld(), k:InvertTransform(car:GetTransform())) local r=k:Quat_Rotator(rel.Rotation) doors[n]=math.max(math.abs(r.Yaw), math.abs(r.Pitch))>20 and 'T' or 'F' end return string.format('STATE[%s] LIT=%d DOORS=%s CAP=%.2f', st, lit, table.concat(doors), capFuel) end"
function Metrics($dir, [string]$which) { Send $dir "$metricsFn return CSW_metrics('$which')" }
function ParseLine($s) {
    $m = @{}
    if ($s) { foreach ($kv in (($s -replace '^STATE\[', '') -replace '\].*$', '' -split ';')) { if ($kv -match '^([^=]+)=(.*)$') { $m[$Matches[1]] = $Matches[2] -split ',' } } }
    $m
}
# every numeric field of two stateLine readouts (same slot, same position in the comma list), within a loose
# tolerance - not an exact-replica of the sync code's own epsilon, just a net wide enough to miss float jitter and
# catch a real desync (one side's value holding still while the other moved, or a part missing on one side)
function StateDiff($a, $b, [double]$eps = 1.0) {
    $ma = ParseLine $a; $mb = ParseLine $b
    $bad = @()
    if (!$ma.Count -or !$mb.Count) { return 'missing state' }
    foreach ($k in $ma.Keys) {
        if (-not $mb.ContainsKey($k)) { $bad += "$k missing on the other side"; continue }
        if ($ma[$k].Count -ne 8 -or $mb[$k].Count -ne 8) { $bad += "$k malformed"; continue }
        for ($i = 0; $i -lt 8; $i++) {
            $x = $ma[$k][$i]; $y = $mb[$k][$i]
            if ($i -eq 7) {
                if ((($x -split '\+' | Sort-Object) -join '+') -ne (($y -split '\+' | Sort-Object) -join '+')) { $bad += "$k effects $x vs $y" }
            } elseif (!$x -or !$y) {
                if ($x -ne $y) { $bad += "$k field $i absent on one side" }
            } else {
                $dx = [double]$x; $dy = [double]$y
                if ([math]::Abs($dx - $dy) -gt $eps) { $bad += "$k`[$i]: $x vs $y" }
            }
        }
    }
    foreach ($k in $mb.Keys) { if (-not $ma.ContainsKey($k)) { $bad += "$k missing on this side" } }
    $bad
}
function MetricLine($s) { if ($s -match '^(STATE\[.*\]) LIT=(\d+) DOORS=(\w+) CAP=([-\d.]+)$') { @{ state = $Matches[1]; lit = [int]$Matches[2]; doors = $Matches[3]; cap = [double]$Matches[4] } } else { @{ state = ''; lit = -1; doors = '?????' } } }
# compares this side's OWN car readout against the other side's TWIN-of-it readout: what should be the same car
function CompareSync($label, $ownRaw, $twinRaw) {
    $o = MetricLine $ownRaw; $w = MetricLine $twinRaw
    $diff = @(StateDiff $o.state $w.state)
    Check "${label}: gas cap totals agree independently of tank replication" ($o.cap -ge 0 -and $w.cap -ge 0 -and [math]::Abs($o.cap - $w.cap) -le 1.0) "owner=$($o.cap) twin=$($w.cap)"
    Check "${label}: real fuel reserves replicated without duplicate cap fuel" ($o.state -match 'FuelReserve=,[0-9]' -and $w.state -match 'FuelReserve=,[0-9]' -and ($o.state + $w.state) -notmatch 'GasCap=[^,]*,[0-9]') ''
    Check "${label}: the other side's twin matches every part's health/fuel/battery/wear" ($diff.Count -eq 0) $(if ($diff.Count -eq 0) { "ok ($($o.state.Length) chars)" } else { ($diff | Select-Object -First 5) -join ' | ' })
    Check "${label}: the other side's twin shows the same lamps lit" ($o.lit -ge 0 -and $o.lit -eq $w.lit) "own lit=$($o.lit), twin lit=$($w.lit)"
    Check "${label}: the other side's twin shows the same doors open" ($o.doors -match '^[TF]{5}$' -and $o.doors -eq $w.doors) "own doors=$($o.doors), twin doors=$($w.doors)"
}

function EnterOwn($dir, $who) {
    if ((InCar $dir) -ne 'true') { "  $who in (own): " + (Send $dir "return CoopPlayers.botEnterCar()"); Start-Sleep 3 }
}
# the native ExitDoor E sometimes opens the door but does not let go (still attached a moment later - caught once
# live: the guest stayed in its own car, which then blocked both sides' phase-4 entries since the game correctly
# saw that seat as taken); press again until InCar is actually false
function ExitCar($dir, [string]$kind, $who) {
    if ((InCar $dir) -ne 'true') { return "  $who already out ($kind)" }
    for ($i = 0; $i -lt 3; $i++) {
        E $dir "CE_CAR = '$kind' CE_HL = 'ExitDoor'" | Out-Null
        Start-Sleep 4
        if ((InCar $dir) -eq 'false') { return "  $who out ($kind), try $($i + 1)" }
    }
    "  $who STILL IN after 3 exit tries ($kind)"
}
function ExitOwn($dir, $who) { ExitCar $dir 'own' $who }
# Exercise the mod callbacks alone, without a native entry masking a bad fallback.
function Test-CancelEntry($dir, $who, $mode) {
    foreach ($dx in 0,-32,20) {
        $r = TapDriver $dir $dx twin -AimOnly
        if ($r.ok) { break }
    }
    if (!$r.ok) { Check "$who aimed for $mode" $false $r.msg; return }
    $ms = if ($mode -eq 'hold') { 550 } else { 100 }
    $away = if ($mode -eq 'walk') { "local p=FindFirstOf('PlayerController').Pawn local l=p:K2_GetActorLocation() p:K2_SetActorLocation({X=l.X+450,Y=l.Y,Z=l.Z+50},false,{},true)" } else { '' }
    $armed = Send $dir "CoopSyncHighlightHook.on(true) Dev.after($ms, function() CoopSyncPawnHooks.on('interact',false) $away end) return CoopPlayers.nativeInfo():match('pending_tap=%S+') or '-'"
    Start-Sleep 3
    $pending = Send $dir "return CoopPlayers.nativeInfo():match('pending_tap=%S+') or '-'"
    Check "$who $mode cancels fallback" ($armed -eq 'pending_tap=true' -and $pending -eq 'pending_tap=false' -and (InCar $dir) -eq 'false') "$armed -> $pending"
}
function EnterDriver($dir, $who, $which = 'twin') {
    # twin-parts-look moves the pawn itself. Move the aim off the hinge on retry.
    foreach ($dx in 0,-32,20) {
        $r = TapDriver $dir $dx $which
        "  $who -> $which`: $($r.msg)"
        if ($r.ok) {
            Start-Sleep 5
            $info = Send $dir "return CoopPlayers.nativeInfo():match('recovered_taps=%S+') or '-'"
            Check "$who boarded $which on first highlighted tap" ((InCar $dir) -eq 'true') $info
            return
        }
    }
    Check "$who found $which driver highlight" $false (Send $dir "return CoopPlayers.nativeInfo()")
}
function ExitOther($dir, $who) { ExitCar $dir 'twin' $who }
function ToggleLights($dir) { Send $dir "local m = FindFirstOf('BP_CarManager_C') m.NewCarActor:ToggleHeadlights() return 'toggled'" | Out-Null }
function Test-ControllerRecovery($dir, $which, $who) {
    $result = Send $dir "$(Twin) local ctl = CoopPlayers.nativeModule().controller() local a,b = T.ownCar(),tw if '$which' == 'twin' then a,b=b,a end if ctl.PlayerCarReference:GetAddress() ~= a:GetAddress() then return 'wrong start' end ctl.PlayerCarReference=b return tostring(ctl.PlayerCarReference:GetAddress()==b:GetAddress())"
    Start-Sleep 1
    $r = KV (Send $dir "return dofile('$(P $t)/cmds/car-routing.lua')")
    Check "$who recovers wrong input reference in $which" ($result -eq 'true' -and $r.input -eq $which -and $r.seatCar -eq $which -and $r.manager -eq $which) "$result $($r.raw)"
    if ($r.input -ne $which) { Send $dir "local n=CoopPlayers.nativeModule() n.controller().PlayerCarReference=n.manager().NewCarActor return 'restored'" | Out-Null }
}
function Read-Headlight($dir) {
    $info = KV (Send $dir "return CoopPlayers.twinCtlInfo()")
    if ($info.own_ltw -match '^([01])') { return $Matches[1] }
    return '?'
}
function Test-BorrowedLights($driver,$owner,$who) {
    $idle = Read-Headlight $driver
    $before = Read-Headlight $owner
    ToggleLights $driver
    Start-Sleep 4
    $after = Read-Headlight $owner
    $still = Read-Headlight $driver
    Check "$who changes borrowed headlights only" ("$before$after" -match '^(01|10)$' -and $idle -ne '?' -and $still -eq $idle) "target $before->$after idle $idle->$still"
}
function Test-Routing($phase, $expected, [switch]$ResetIds) {
    foreach ($dir in $hd, $cd) {
        $side = if ($dir -eq $hd) { 'host' } else { 'guest' }
        $tag = if ($dir -eq $hd) { 'G' } else { 'H' }
        $resetFlag = $ResetIds.IsPresent.ToString().ToLowerInvariant()
        $r = KV (Send $dir "CSW_RESET = $resetFlag return dofile('$(P $t)/cmds/car-routing.lua')")
        $wantedHooks = if ($expected -eq 'twin') { '00000' } else { '11111' }
        Check "$phase $side owner hinge callbacks" ($r.hinges -eq $wantedHooks) $r.raw
        if ($expected -eq 'none') {
            Check "$phase $side driver door stays at hinge" ($r.gap -match '^[0-9.]+' -and [double]$r.gap -le 10) $r.raw
        }
        Check "$phase $side stable pair" ($r.count -eq '2' -and $r.stable -eq 'true') $r.raw
        Check "$phase $side actual attachment" ($r.seatCar -eq $expected) $r.raw
        if ($expected -ne 'none') {
            Check "$phase $side manager, controller and context follow seat" ($r.manager -eq $expected -and $r.input -eq $expected -and $r.context -eq $expected) $r.raw
        }
        $physics = if ($expected -eq 'twin') { '01' } else { '10' }
        $driver = if ($expected -eq 'twin') { $tag } else { 'nil' }
        Check "$phase $side physics and remote driving" ($r.physics -eq $physics -and $r.driving -eq $driver -and $r.driven_by -eq ($expected -eq 'twin').ToString()) $r.raw
    }
}
function Test-DriveTarget($dir, $owner, $label) {
    $expected = if ($owner -eq $dir) { 'own' } else { 'twin' }
    $r = KV (Send $dir "return dofile('$(P $t)/cmds/car-routing.lua')")
    if ($r.seatCar -ne $expected -or $r.input -ne $expected) {
        Check "$label safe to apply throttle" $false $r.raw
        return
    }
    $idle = if ($owner -eq $hd) { $cd } else { $hd }
    $start = OwnAt $owner
    $park = OwnAt $idle
    Send $dir "local m = FindFirstOf('BP_CarManager_C') m.CarIgnitionState = 2 m.MyCarGearBox = 0 return 'drive'" | Out-Null
    Start-Sleep 2
    "  $label " + (Send $dir "return dofile('$(P $t)/cmds/drive-controlled.lua')(225)")
    Start-Sleep 8
    Send $dir "FindFirstOf('BP_CarManager_C').MyCarGearBox = 1 return 'park'" | Out-Null
    Start-Sleep 3
    $travel = Moved $start (OwnAt $owner)
    $drift = Moved $park (OwnAt $idle)
    Check "$label intended car moves" ($travel -ge 300) "travel=$travel drift=$drift"
    Check "$label other car stays parked" ($drift -le 150) "travel=$travel drift=$drift"
}

function Test-DoorRefit {
# Refit a closed passenger door while the host chassis is driven remotely.
$refit = Send $hd @'
local T = CoopPlayers.twinModule()
local slot = "Car.Equip.Body.DoorsFR"
local item = T.equipLine():match("Car%.Equip%.Body%.DoorsFR=([^;]+)")
local door = T.door(T.ownCar(), 2)
if not (door and item) then return "missing" end
CSW_OLD_FR = CoopNative_RefPath(CoopSync.ref(door))
local version = T.parseState(T.stateLine(nil,true))[slot].version
local result = T.ownerEquip(slot, item)
if not version or result ~= "ok" then return "setup failed" end
local before = T.parseState(T.stateLine())[slot].h
local reply = T.ownerState(slot, "h", -3, version)
local after = T.parseState(T.stateLine())[slot].h
return result .. "/" .. tostring(reply == "old door" and before == after)
'@
Start-Sleep 2
$replaced = Send $hd "local T=CoopPlayers.twinModule() local d=T.door(T.ownCar(),2) local old=CoopNative_Get(CSW_OLD_FR) return tostring(d and (not old or old:GetAddress() ~= d:GetAddress()))"
$afterRefit = KV (Send $hd "return dofile('$(P $t)/cmds/car-routing.lua')")
Check 'replacement passenger door protected during remote drive' ($refit -eq 'ok/true' -and $replaced -eq 'true' -and $afterRefit.driven_by -eq 'true' -and $afterRefit.hinges -eq '00000') "$refit replaced=$replaced $($afterRefit.raw)"
}
function Test-Doors($phase) {
    foreach ($dir in $hd,$cd) {
        $who = if ($dir -eq $hd) { 'host' } else { 'guest' }
        $doors = Send $dir "$(Twin) local function doors(c) local a = {} for i=1,5 do local d = T.door(c,i) a[i] = d and d:GetClass():GetFName():ToString() or '-' end return table.concat(a,',') end return 'own='..doors(T.ownCar())..' twin='..doors(tw)"
        Check "$phase $who keeps all five doors on both cars" ($doors -match '^own=(\w*Door_Base\w*,){4}\w*Door_Base\w* twin=(\w*Door_Base\w*,){4}\w*Door_Base\w*$') $doors
    }
}
# Record missing doors separately so an unavailable interaction cannot pass silently.
function HasDriverDoor($dir) {
    $c = Send $dir "local T = CoopPlayers.twinModule() local d = T.door(T.ownCar(), 1) return d and d:GetClass():GetFName():ToString() or '-'"
    $c -match 'Door_Base'
}
$hostCanEnterGuest = HasDriverDoor $cd
$guestCanEnterHost = HasDriverDoor $hd
if (-not $hostCanEnterGuest) { "  NOTE: the guest's car has no driver's door this run - skipping the host's entry into it" }
if (-not $guestCanEnterHost) { "  NOTE: the host's car has no driver's door this run - skipping the guest's entry into it" }

"=== phase 1: each side in its OWN car - baseline metrics, both ways"
EnterOwn $hd 'host'; EnterOwn $cd 'guest'
Test-Routing 'baseline' 'own' -ResetIds
Test-ControllerRecovery $hd own host
Test-ControllerRecovery $cd own guest
foreach ($dir in $hd,$cd) { Send $dir "FindFirstOf('BP_CarManager_C').MyCarGearBox = 1 return 'park'" | Out-Null }
ToggleLights $hd; ToggleLights $cd
Start-Sleep 3
$h1 = Metrics $hd 'own'; $c1 = Metrics $cd 'own'
$h1w = Metrics $hd 'twin'; $c1w = Metrics $cd 'twin' # this side's view of the other's car
CompareSync "phase 1, host's car" $h1 $c1w
CompareSync "phase 1, guest's car" $c1 $h1w
# Reproduce local electronics overwriting the remote computer lamp between LI packets.
$computer = Send $hd @'
local T = CoopPlayers.twinModule()
for _, car in ipairs(FindAllOf("BP_PlayerCarNew_C") or {}) do
    if car:IsValid() and T.isTwin(car) then
        local cont = T.twinContainer(car)
        local old = T.lightLine(car, cont)
        local line, n = old:gsub("Car%.Equip%.Internal%.Computer|GreenLight2=[^;]+", "Car.Equip.Internal.Computer|GreenLight2=58.8")
        if n ~= 1 then return "missing lamp" end
        local part = cont:GetSlot(FName("Car.Equip.Internal.Computer")).Items[1]:GetActorManifestation()
        local lights = part:K2_GetComponentsByClass(StaticFindObject("/Script/Engine.LightComponent"))
        for i = 1, #lights do
            local lamp = lights[i]:get()
            if lamp:GetFName():ToString() == "GreenLight2" then
                T.applyLights(car, line)
                lamp:SetIntensity(21.1)
                local before = lamp.Intensity
                CoopSyncCarLightHook.on(car)
                local after = lamp.Intensity
                T.applyLights(car, old)
                return string.format("%.1f -> %.1f", before, after)
            end
        end
    end
end
return "no computer"
'@
Check "computer lamp recovers on the electronic update without another packet" ($computer -eq '21.1 -> 58.8') $computer
ExitOwn $hd 'host'; ExitOwn $cd 'guest'
foreach ($dir in $hd,$cd) { if ((InCar $dir) -eq 'false') { StepAwayFromOwn $dir | Out-Null } }
Start-Sleep 3
Test-Doors 'own exit'
Test-CancelEntry $hd host hold
Test-CancelEntry $cd guest walk

"=== phase 2: each side in the OTHER's car for the first time"
if ($Disconnect) {
    $beforeLoss = @{}
    foreach ($dir in $hd,$cd) { $beforeLoss[$dir] = (MetricLine (Metrics $dir own)).state }
}
if ($Disconnect -eq 'host') { $guestCanEnterHost = $false }
if ($Disconnect -eq 'guest') { $hostCanEnterGuest = $false }
if ($hostCanEnterGuest) { EnterDriver $hd 'host' }
if ($guestCanEnterHost) { EnterDriver $cd 'guest' }
if ($hostCanEnterGuest) { $gh = Ghost $hd; Check "the host sits at the guest car's wheel" ($gh.in_ghost -eq 'G' -and $gh.seat -eq '1') $gh.raw }
if ($guestCanEnterHost) { $gc = Ghost $cd; Check "the guest sits at the host car's wheel" ($gc.in_ghost -eq 'H' -and $gc.seat -eq '1') $gc.raw }
if ($Disconnect) {
    if ($Disconnect -eq 'both') { Test-Routing 'both borrowed' 'twin' }
    else {
        $owner = if ($Disconnect -eq 'host') { $cd } else { $hd }
        $r = KV (Send $owner "return CoopPlayers.driveInfo()")
        Check "remote driver took control before disconnect" ($r.driven_by -eq 'true') $r.raw
    }
    Stop-Process -Id ([int]$sess.relayHost) -Force -ErrorAction Stop
    Start-Sleep 20
    foreach ($dir in $hd,$cd) {
        $side = if ($dir -eq $hd) { 'host' } else { 'guest' }
        $probe = "return dofile('$(P $t)/cmds/car-routing.lua')"
        $r = KV (Send $dir $probe)
        $diff = @(StateDiff $beforeLoss[$dir] (MetricLine (Metrics $dir own)).state)
        Check "$side keeps part health, fuel and battery" ($diff.Count -eq 0) ($diff -join ' | ')
        Check "$side driver hinge aligned" ($r.gap -match '^[0-9.]+$' -and [double]$r.gap -le 10) $r.raw
        Check "$side kept original car only" ($r.count -eq '1' -and $r.stable -eq 'true') $r.raw
        Check "$side regained physics and hinges" ($r.physics -eq '10' -and $r.driven_by -eq 'false' -and $r.hinges -eq '11111') $r.raw
        Check "$side left borrowed car" ($r.seatCar -eq 'none' -and $r.driving -eq 'nil' -and $r.manager -eq 'own') $r.raw
        if ($r.physics -eq '10' -and $r.count -eq '1') {
            EnterDriver $dir $side own
            $r = KV (Send $dir $probe)
            Check "$side keeps driver door after entry" ((HasDriverDoor $dir) -and $r.gap -match '^[0-9.]+$' -and [double]$r.gap -le 10) $r.raw
            Check "$side controls own car again" ($r.seatCar -eq 'own' -and $r.input -eq 'own' -and $r.physics -eq '10') $r.raw
        }
    }
} else {
Test-ControllerRecovery $hd twin host
Test-ControllerRecovery $cd twin guest
Test-BorrowedLights $hd $cd host
Test-BorrowedLights $cd $hd guest
Test-Routing 'both borrowed' 'twin'
Test-Doors 'seated in borrowed cars'
if ($hostCanEnterGuest) { Test-DriveTarget $hd $cd 'host in guest car' }
if ($guestCanEnterHost) { Test-DriveTarget $cd $hd 'guest in host car' }
Test-Doors 'after driving borrowed cars'
Test-DoorRefit
Start-Sleep 4 # let the state sync (checked every 1 s) catch up with the wear from driving before comparing
if ($guestCanEnterHost) { $h2 = Metrics $hd 'own'; $c2w = Metrics $cd 'twin'; CompareSync "phase 2, host's car (guest driving it)" $h2 $c2w }
if ($hostCanEnterGuest) { $c2 = Metrics $cd 'own'; $h2w = Metrics $hd 'twin'; CompareSync "phase 2, guest's car (host driving it)" $c2 $h2w }
if ($hostCanEnterGuest) { ExitOther $hd 'host' }
Test-Doors 'host just exited borrowed car'
Start-Sleep 2
$left = KV (Send $hd "return dofile('$(P $t)/cmds/car-routing.lua')")
$stillDriving = KV (Send $cd "return dofile('$(P $t)/cmds/car-routing.lua')")
Check 'host outside, own car still controlled remotely' ($left.seatCar -eq 'none' -and $left.physics -eq '00' -and $left.driven_by -eq 'true') $left.raw
Check 'guest still driving host car, own physics restored' ($stillDriving.seatCar -eq 'twin' -and $stillDriving.input -eq 'twin' -and $stillDriving.physics -eq '11') $stillDriving.raw
if ($guestCanEnterHost) { ExitOther $cd 'guest' }
Start-Sleep 3
Test-Routing 'both out' 'none'
Test-Doors 'first handback'
"=== phase 3: each side back in its OWN car - no stale wiring from the other car"
EnterDriver $hd 'host' own; EnterDriver $cd 'guest' own
Start-Sleep 2
Test-Doors 'after returning on foot'
# the lever/key must affect THIS car again, not the one just left (the stale-reference bug this test exists for)
Test-Routing 'returned' 'own'
Test-DriveTarget $hd $hd 'host after return'
Test-DriveTarget $cd $cd 'guest after return'
Test-Doors 'after driving own cars'
# Compare both replicas after returning to the original seats.
$h3 = Metrics $hd 'own'; $c3 = Metrics $cd 'own'
$h3w = Metrics $hd 'twin'; $c3w = Metrics $cd 'twin'
CompareSync "phase 3, host's car (re-entered)" $h3 $c3w
CompareSync "phase 3, guest's car (re-entered)" $c3 $h3w
ExitOwn $hd 'host'; ExitOwn $cd 'guest'
foreach ($dir in $hd,$cd) { if ((InCar $dir) -eq 'false') { StepAwayFromOwn $dir | Out-Null } }
Start-Sleep 3
Test-Doors 'second own exit'
Start-Sleep 3
"=== phase 4: each side in the OTHER's car a second time - no leftover twin / ghost state from phase 2"
$hostCanEnterGuest = HasDriverDoor $cd
$guestCanEnterHost = HasDriverDoor $hd
if (-not $hostCanEnterGuest) { "  NOTE: the guest's car has no driver's door by now - skipping the host's entry into it" }
if (-not $guestCanEnterHost) { "  NOTE: the host's car has no driver's door by now - skipping the guest's entry into it" }
if ($hostCanEnterGuest) { EnterDriver $hd 'host' }
if ($guestCanEnterHost) { EnterDriver $cd 'guest' }
if ($hostCanEnterGuest) { $gh = Ghost $hd; Check "the host sits at the guest car's wheel again (not stuck in a phase-2 ghost state)" ($gh.in_ghost -eq 'G' -and $gh.seat -eq '1') $gh.raw }
if ($guestCanEnterHost) { $gc = Ghost $cd; Check "the guest sits at the host car's wheel again" ($gc.in_ghost -eq 'H' -and $gc.seat -eq '1') $gc.raw }
Test-Routing 'both borrowed' 'twin'
Test-Doors 'seated in borrowed cars'
if ($hostCanEnterGuest) { Test-DriveTarget $hd $cd 'host in guest car' }
if ($guestCanEnterHost) { Test-DriveTarget $cd $hd 'guest in host car' }
Test-Doors 'after driving borrowed cars'
Test-DoorRefit
Start-Sleep 4 # let the state sync (checked every 1 s) catch up with the wear from driving before comparing
if ($guestCanEnterHost) { $h4 = Metrics $hd 'own'; $c4w = Metrics $cd 'twin'; CompareSync "phase 4, host's car (guest driving it again)" $h4 $c4w }
if ($hostCanEnterGuest) { $c4 = Metrics $cd 'own'; $h4w = Metrics $hd 'twin'; CompareSync "phase 4, guest's car (host driving it again)" $c4 $h4w }
# exactly two cars should still exist on each side - no leaked duplicate twin from four switches
$cars = (Send $hd "local n = 0 for _, c in ipairs(FindAllOf('BP_PlayerCarNew_C') or {}) do if c:IsValid() and c.RootComponent and c.RootComponent:IsValid() then n = n + 1 end end return n") + '/' + (Send $cd "local n = 0 for _, c in ipairs(FindAllOf('BP_PlayerCarNew_C') or {}) do if c:IsValid() and c.RootComponent and c.RootComponent:IsValid() then n = n + 1 end end return n")
Check "still exactly two cars on each side after four switches (no leaked duplicate)" ($cars -eq '2/2') "cars host/guest: $cars"
$probeDamage = "return dofile('$(P $t)/cmds/door-handoff.lua')"
"  host damage probe: " + (Send $hd "${probeDamage}(true,7)")
"  guest damage probe: " + (Send $cd "${probeDamage}(true,5,true)")
if ($hostCanEnterGuest) { ExitOther $hd 'host' }
Test-Doors 'host just exited borrowed car'
Start-Sleep 2
$left = KV (Send $hd "return dofile('$(P $t)/cmds/car-routing.lua')")
$stillDriving = KV (Send $cd "return dofile('$(P $t)/cmds/car-routing.lua')")
Check 'host outside, own car still controlled remotely' ($left.seatCar -eq 'none' -and $left.physics -eq '00' -and $left.driven_by -eq 'true') $left.raw
Check 'guest still driving host car, own physics restored' ($stillDriving.seatCar -eq 'twin' -and $stillDriving.input -eq 'twin' -and $stillDriving.physics -eq '11') $stillDriving.raw
if ($guestCanEnterHost) { ExitOther $cd 'guest' }
Start-Sleep 3
Test-Routing 'both out' 'none'
Start-Sleep 6 # pending part changes expire after four seconds
$hits = @((KV (Send $hd "${probeDamage}(false)")), (KV (Send $cd "${probeDamage}(false)")))
foreach ($i in 0,1) {
    $side = if ($i) { 'guest' } else { 'host' }
    $d = $hits[$i]
    $other = $hits[1-$i]
    $hit = if ($i) { 7 } else { 5 }
    if (@($d.initial,$d.received,$d.localHit,$d.own,$other.sent,$other.twin | Where-Object { $_ -notmatch '^[0-9]+(\.[0-9]+)?$' }).Count) {
        Check "$side damage probe completed" $false "$($d.raw) peer=$($other.raw)"
        continue
    }
    Check "$side last driver hit arrived before physics" ([double]$other.sent -eq $hit -and [math]::Abs([double]$d.initial - [double]$d.received - $hit) -lt 0.2) $d.raw
    Check "$side simulated hinge break repaired" ($d.broken -eq 'true' -and $d.joined -eq 'true' -and [int]$d.loads -ge 1) $d.raw
    Check "$side both damage events preserved on both cars' views" ([double]$d.localHit -eq 3 -and [math]::Abs([double]$d.initial - [double]$d.own - $hit - 3) -lt 0.2 -and [math]::Abs([double]$other.twin - [double]$d.own) -lt 0.2) "$($d.raw) peer=$($other.twin)"
}
Test-Doors 'after hinge and health damage'

$hr = Send $hd "return CoopPlayers.report()"; $cr = Send $cd "return CoopPlayers.report()"
Check "no errors on either side after the whole cycle" ($hr -notmatch 'ERRORS' -and $cr -notmatch 'ERRORS') "host: $hr | guest: $cr"
}
"=== RESULT: $script:pass passed, $script:fail failed -> $(if ($script:fail -eq 0) { 'PASS' } else { 'FAIL' })"
if (-not $Keep) {
    Get-Process PenDriverPro-Win64-Shipping -ErrorAction SilentlyContinue | Stop-Process -Force
    $sess = @{}; Get-Content "$inst\net-session.txt" | ForEach-Object { $k, $v = $_ -split '=', 2; $sess[$k] = $v }
    if (-not $Disconnect) { Stop-Process -Id ([int]$sess.relayHost) -Force -ErrorAction SilentlyContinue }
    Stop-Process -Id ([int]$sess.relayClient) -Force -ErrorAction SilentlyContinue
}

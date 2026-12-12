# Perf harness (owner, 2026-11-21: "smooth the event bursts, profile deeper, optimize the Lua tick"). Two headless
# games from the advanced save, the session's normal way (lobby, the host departs, the guest follows into its zone),
# then two kinds of window on each side, read from hitches.log's F lines (F <time> <fps> <frame ms> <worst> <mod ms
# per frame> <world> <the costliest labels>):
#   1. quiet: both in the zone, nothing happening - the tick's steady cost (the parts session.lua reports per lookup);
#   2. burst: the bots' actions (drive, loot, ram) for -Rounds rounds - the event batches and the passes they start.
# Prints the hot paths' cost per call (cmds/perf-probe.lua: what a tick looks up), the F lines per window (with the
# tick's per-part labels), and the same shape again after an optimization, so a change is judged on the same work. Runs write to
# local\instances\perf\<time>\perf.log (compare a before/after pair there).
#   perf-test.ps1 [-Rounds 6] [-QuietSec 30] [-Seed 5] [-Keep] [-NoBots] [-Kill]
# -Kill: stop the game instances even if one is already running (only when no other test owns them - the suite
# sequences its instances itself, so a perf run while a suite is running invalidates both).
param([int]$Rounds = 6, [int]$QuietSec = 30, [int]$Seed = 5, [switch]$Keep, [switch]$NoBots, [switch]$Kill,
    [int]$Port = 47857, [string]$Save = "C:\PacificDriveCoop\local\advsave\odsave9.sav")
$root = "C:\PacificDriveCoop"; $t = "$root\mod\tools"; $inst = "$root\local\instances"
$hd = "$inst\host\coopdev"; $cd = "$inst\client\coopdev"
$run = "Run = dofile('C:/PacificDriveCoop/mod/CoopSync/Scripts/runsync.lua')"
$out = "$inst\perf\$(Get-Date -Format yyyyMMdd-HHmmss)"; New-Item -ItemType Directory -Force $out | Out-Null
function Log([string]$s) {
    $s
    try { $fs = [IO.File]::Open("$out\perf.log", 'Append', 'Write', 'ReadWrite'); $b = [Text.Encoding]::UTF8.GetBytes($s + "`r`n"); $fs.Write($b, 0, $b.Length); $fs.Close() } catch {}
}
function Send($dir, [string]$code, [int]$sec = 120) {
    $f = "$dir\_send.lua"; Set-Content $f $code -Encoding ascii
    ((((& "$t\send.ps1" -File $f -Dir $dir -TimeoutSec $sec -Session) -split "`r?`n" | Where-Object { $_ -match '^(OK|RUNTIME|COMPILE)' }) -join ' ') -replace '^OK ', '')
}
function KV($s) { $h = @{}; foreach ($kv in ("$s" -split ' ')) { $k, $v = $kv -split '=', 2; if ($v -ne $null) { $h[$k] = $v } }; $h['raw'] = "$s"; $h }
function Status($chan) { KV ((Get-Content "$chan\status.txt" -ErrorAction SilentlyContinue | Select-Object -First 1) -as [string]) }
function WaitFor($chan, [scriptblock]$cond, [int]$sec) {
    $end = (Get-Date).AddSeconds($sec)
    do { $s = Status $chan; if (& $cond $s) { return $s }; Start-Sleep 3 } while ((Get-Date) -lt $end)
    Status $chan
}
function NetCtl($chan, [string]$line) { Add-Content "$chan\net-control.txt" $line -Encoding ascii }
function HitchFile($chan) { @(Get-ChildItem $chan -Recurse -Filter hitches.log -ErrorAction SilentlyContinue | Select-Object -First 1) }
# the F lines written after the file had $since lines
function FLines($chan, [int]$since) {
    $f = HitchFile $chan
    if (-not $f) { return @() }
    @(@(Get-Content $f.FullName -ErrorAction SilentlyContinue) | Select-Object -Skip $since) | Where-Object { $_ -like "F`t*" }
}
# the O lines (a mod operation over OP_MS) written after the file had $since lines: what a burst actually did
function OpLines($chan, [int]$since) {
    $f = HitchFile $chan
    if (-not $f) { return @() }
    @(@(Get-Content $f.FullName -ErrorAction SilentlyContinue) | Select-Object -Skip $since) | Where-Object { $_ -like "O`t*" }
}
function TopOps($lines, [int]$n) {
    # pscustomobject, not hashtable: Sort-Object on a hashtable does not order by the property in PS 5.1
    $x = @($lines | ForEach-Object { $f = $_ -split "`t"; [pscustomobject]@{ t = $f[1]; label = $f[2]; ms = [double]$f[3] } })
    if ($x.Count -eq 0) { return "-" }
    $s = @($x | Sort-Object ms -Descending)
    ((($s | Select-Object -First $n) | ForEach-Object { "$($_.label)=$([math]::Round($_.ms))" }) -join ',') + " (" + $x.Count + " ops, worst " + [math]::Round($s[0].ms) + ")"
}
function FParts([string]$line) { $f = "$line" -split "`t"; @{ t = $f[1]; fps = $f[2]; frame = $f[3]; worst = $f[4]; mod = $f[5]; world = $f[6]; by = $f[7]; parts = $f[8] } }
function FLine($tag, $p) {
    $s = "  $tag fps $($p.fps) frame $($p.frame) worst $($p.worst) mod $($p.mod) ms/frame -- $($p.by)"
    if ($p.parts) { $s += " || tick parts: $($p.parts)" }
    $s
}
function Mark($chan) { @(@(Get-Content (HitchFile $chan).FullName -ErrorAction SilentlyContinue).Count) }
function DriveInto($dir, [string]$gate) {
    $pick = if ($gate) { "e:GetFName():ToString() == '$gate'" } else { "e.IsGarageExit" }
    Send $dir ("local pc = FindFirstOf('PlayerController') local p = pc.Pawn local car = FindFirstOf('BP_CarManager_C').NewCarActor " +
        "local par = p:GetAttachParentActor() if not (par and par:IsValid()) then p:CommandEnterCar(true, nil, false) end " +
        "local ex for _, e in ipairs(FindAllOf('BP_LevelTransition_EnterExit_C') or {}) do if e:IsValid() and $pick then ex = e end end " +
        "if not ex then return 'no such exit' end " +
        "local c = ex.Collision_Exit:K2_GetComponentLocation() local r = ex:K2_GetActorRotation() " +
        "Dev.after(1500, function() car:K2_SetActorLocationAndRotation({ X = c.X, Y = c.Y, Z = c.Z + 100 }, { Pitch = 0, Yaw = r.Yaw, Roll = 0 }, false, {}, true) end) " +
        "return 'into ' .. ex:GetFName():ToString() .. ' (exit=' .. tostring(ex.ExitActive) .. ')'")
}

# Guard: a running game means another test owns the instances (perf-test stops every PenDriverPro process, which
# killed a running suite's instance and invalidated that suite run, 2026-11-22). Refuse unless -Kill says it is ours.
$live = @(Get-Process PenDriverPro-Win64-Shipping -ErrorAction SilentlyContinue)
if ($live.Count -gt 0 -and -not $Kill) {
    Write-Output "REFUSED: $($live.Count) game instance(s) already running (pid $($live[0].Id)) - another test owns them."
    Write-Output "Wait for it, or pass -Kill to stop them."
    exit 2
}
$live | Stop-Process -Force; Start-Sleep 2
$deployment = & "$t\deploy.ps1"
if ($LASTEXITCODE) { throw "Perf deployment failed: $deployment" }
$runId = Get-Date -f HHmmss
$hchan = "$inst\host\chan-p$runId"; $cchan = "$inst\client\chan-p$runId"
New-Item -ItemType Directory -Force "$hchan\outbox", "$hchan\inbox", "$cchan\outbox", "$cchan\inbox" | Out-Null
. "$t\netlink.ps1"
$rh = NetExeStart $hchan Host
$rc = NetExeStart $cchan Guest

Log "=== 0. both from the advanced save, home to their garages, the lobby, one zone"
foreach ($x in @(@{ tag = 'host'; chan = $hchan; dir = $hd }, @{ tag = 'client'; chan = $cchan; dir = $cd })) {
    $env:COOPSYNC_CHAN = $x.chan.Replace('\', '/'); $env:COOPSYNC_NET = NetSpec $(if ($x.tag -eq 'host') { 'Host' } else { 'Guest' })
    & "$t\start-save.ps1" -Tag $x.tag -Save $Save -Slot 9 | Select-Object -Last 1 | ForEach-Object { Log "  $($x.tag): $_" }
    Log ("  $($x.tag): " + (Send $x.dir "$run return Run.goHome(false, 0)"))
    & "$t\wait-state.ps1" -State 4 -Dir $x.dir -TimeoutSec 240 | Select-Object -Last 1 | ForEach-Object { Log "  $($x.tag): $_" }
}
Remove-Item Env:COOPSYNC_CHAN, Env:COOPSYNC_NET -ErrorAction SilentlyContinue
Start-Sleep 5
NetCtl $hchan 'create'; Start-Sleep 2; NetCtl $cchan 'join 1'
WaitFor $cchan { param($s) [int](($s.map -split '/')[1]) -ge 1 } 90 | Out-Null
Send $hd 'local p = FindFirstOf("PlayerController").Pawn local par = p:GetAttachParentActor() if not (par and par:IsValid()) then p:CommandEnterCar(true, nil, false) end StaticFindObject("/Game/Systems/ScriptingLibraries/BFL_ProgressionHelpers.Default__BFL_ProgressionHelpers_C"):TravelToNextLeg(FindFirstOf("PlayerController")) return "host departs"' | Out-Null
& "$t\wait-state.ps1" -State 5 -Dir $hd -TimeoutSec 240 | Select-Object -Last 1 | ForEach-Object { Log "  host: $_" }
Log ("  guest: " + (DriveInto $cd ''))
$c = WaitFor $cchan { param($s) $s.state -eq 'playing' } 480
$h = Status $hchan
if ($c.state -ne 'playing') {
    Log "  the guest did not reach the zone: $($c.raw)"
    if (-not $Keep) { Get-Process PenDriverPro-Win64-Shipping -ErrorAction SilentlyContinue | Stop-Process -Force }
    exit 1
}
$end = (Get-Date).AddSeconds(60)
do { Start-Sleep 3; $h = Status $hchan; $c = Status $cchan } while (-not ($h.cars -eq '2/1' -and $c.cars -eq '2/1' -and $h.puppet -eq 'yes' -and $c.puppet -eq 'yes') -and (Get-Date) -lt $end)
Log "  zone $(if ($c.world -eq $h.world) { 'same on both' } else { 'DIFFERENT' }): host $($h.cars) $($h.puppet) | guest $($c.cars) $($c.puppet)"

Log "=== 1. what a tick looks up (ms per call, cmds/perf-probe.lua)"
foreach ($x in @(@{ tag = 'host'; dir = $hd }, @{ tag = 'guest'; dir = $cd })) {
    Log ("  $($x.tag): " + (Send $x.dir (Get-Content "$t\cmds\perf-probe.lua" -Raw)))
}

Log "=== 2. quiet ($QuietSec s, nothing happening)"
$m = @{ host = Mark $hchan; guest = Mark $cchan }
Start-Sleep $QuietSec
foreach ($x in @(@{ tag = 'host'; chan = $hchan }, @{ tag = 'guest'; chan = $cchan })) {
    foreach ($l in (FLines $x.chan $m[$x.tag])) { Log (FLine $x.tag (FParts $l)) }
    Log ("  $($x.tag) ops: " + (TopOps (OpLines $x.chan $m[$x.tag]) 8))
}

if (-not $NoBots) {
    Log "=== 3. burst ($Rounds rounds of bot actions)"
    $m = @{ host = Mark $hchan; guest = Mark $cchan }
    $SettleSec = 15
    . "$t\bot-lib.ps1"   # needs Send, KV, Log, $t, $hd, $cd, $out, $Seed, $SettleSec
    for ($r = 1; $r -le $Rounds; $r++) {
        $hw = KV (Ops $hd 'where'); $gw = KV (Ops $cd 'where')
        $ha = Act 'host' $hd $hw $gw
        $ga = Act 'guest' $cd $gw $hw
        Log "  round $r [host $($hw.where)/$($hw.seat)] $ha | [guest $($gw.where)/$($gw.seat)] $ga"
        Start-Sleep -Seconds ([int](Rnd 5 10))
    }
    Start-Sleep 20
    foreach ($x in @(@{ tag = 'host'; chan = $hchan }, @{ tag = 'guest'; chan = $cchan })) {
        foreach ($l in (FLines $x.chan $m[$x.tag])) { Log (FLine $x.tag (FParts $l)) }
        Log ("  $($x.tag) burst ops: " + (TopOps (OpLines $x.chan $m[$x.tag]) 10))
        Log ("  $($x.tag) gaps: " + ((Status $x.chan).hitch))
    }
}

if (-not $Keep) { Get-Process PenDriverPro-Win64-Shipping -ErrorAction SilentlyContinue | Stop-Process -Force }

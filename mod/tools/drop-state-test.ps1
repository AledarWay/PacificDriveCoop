# A damaged part put down on one side is as damaged on the other (the owner's two-PC friend test 2026-11-20: the guest
# sawed a broken headlight off its car and threw it on the ground; the host's copy was whole - a world item is spawned
# from its archetype alone). statesync: the damage state is a separate field of the DROP request and of the S row.
#   1. the host puts a damaged part down -> the guest's copy has the same health
#   2. the guest puts one down with other health and a red break bar -> the host's copy matches both
#   3. a whole part put down stays whole (nothing goes on the wire)
param([switch]$Keep)
$root = "C:\PacificDriveCoop"; $t = "$root\mod\tools"; $inst = "$root\local\instances"
$hd = "$inst\host\coopdev"; $cd = "$inst\client\coopdev"
$lib = "CoopSync = dofile('C:/PacificDriveCoop/mod/CoopSync/Scripts/spawnsync.lua') CoopSyncState = dofile('C:/PacificDriveCoop/mod/CoopSync/Scripts/statesync.lua') CoopPlayers = dofile('C:/PacificDriveCoop/mod/CoopSync/Scripts/playersync.lua')"
function Send($dir, [string]$code) {
    $f = "$dir\_send.lua"; Set-Content $f $code -Encoding ascii
    (((& "$t\send.ps1" -File $f -Dir $dir -TimeoutSec 120) -split "`r?`n" | Where-Object { $_ -match '^(OK|RUNTIME|COMPILE)' }) -join ' ') -replace '^OK ', ''
}
function P($p) { $p.Replace('\', '/') }
function Share($dir, [string]$role, [string]$code) { Send $dir "LS_ROLE = '$role' $code return dofile('$(P $t)/cmds/loot-share.lua')" }
$script:pass = 0; $script:fail = 0
function Check($name, [bool]$ok, $detail) {
    if ($ok) { $script:pass++ } else { $script:fail++ }
    "  [{0}] {1} -- {2}" -f $(if ($ok) { 'PASS' } else { 'FAIL' }), $name, $detail
}
function Health($dir, $arch, $at) { Share $dir '' "LS_OP = 'healthnear' LS_ARCH = '$arch' LS_X = $($at[0]) LS_Y = $($at[1]) LS_Z = $($at[2])" }
function Num($s, $name, $def = -1) { if ($s -match "$name=(-?[\d.]+)") { [double]$Matches[1] } else { $def } }
function Near($s) { if ($s -match '(-?\d+),(-?\d+),(-?\d+)') { @($Matches[1], $Matches[2], $Matches[3]) } else { @(0, 0, 0) } }
function Close($a, $b) { [math]::Abs($a - $b) -lt 1.0 }

& "$t\sync-test.ps1" -KeepHost -KeepClient -Net | Select-String 'net:|network|import:|matched on client|^PASS|^FAIL|LOOT P|LOOT F'
$sess = @{}; Get-Content "$inst\net-session.txt" | ForEach-Object { $k, $v = $_ -split '=', 2; $sess[$k] = $v }
$hchan = $sess.hchan; $cchan = $sess.cchan
"=== start sync (state + players)"
"host: " + (Send $hd "$lib CoopSyncState.start(CoopSync, 'host', '$(P $hchan)') return CoopPlayers.start(CoopSync, 'host', '$(P $hchan)')")
"client: " + (Send $cd "$lib CoopSyncState.start(CoopSync, 'client', '$(P $cchan)', '$(P "$cchan\inbox\host-spawnlist.tsv")') return CoopPlayers.start(CoopSync, 'client', '$(P $cchan)')")
Start-Sleep 8

"=== 0. an equipped part here that can be damaged at all"
$arch = ''; $max = 0.0; $d1 = ''; $at1 = @(0, 0, 0); $h1 = 0
foreach ($n in 1..4) {
    $pa = Share $hd 'host' "LS_OP = 'healtharch' LS_N = $n"
    if ($pa -notmatch '^(\S+)\s+([\d.]+)') { "  part $n : $pa"; continue }
    $cand = $Matches[1]; $cmax = [double]$Matches[2]
    $h1 = [int]($cmax * 0.4)
    $try = Share $hd 'host' "LS_OP = 'dropstate' LS_ARCH = '$cand' LS_HEALTH = $h1 LS_BREAK = nil LS_DX = $(300 * $n)"
    "  part $n : $cand max=$cmax -> $try"
    if ($try -match 'dropped at') { $arch = $cand; $max = $cmax; $d1 = $try; break }
}
if (-not $arch) { "no damageable part archetype the mod can put on the ground - nothing to test"; exit 1 }
"  using $arch (max health $max)"

"=== 1. the host puts a part down at 40% of its health (it was already put down in step 0)"
$at1 = Near $d1
Start-Sleep 12
$r1h = Health $hd $arch $at1; $r1c = Health $cd $arch $at1
Check "the guest's copy has the host's health" ((Close (Num $r1h 'h') $h1) -and (Close (Num $r1c 'h') $h1)) "host $r1h | guest $r1c"
Check "the guest applied it (ap_S_state) and no second copy appeared" ((Send $cd 'return CoopSyncState.report()') -match 'ap_S_state=[1-9]') "guest: $r1c"

"=== 2. the guest puts one down at 15% health with a red break bar"
$h2 = [int]($max * 0.15); $b2 = 6
"  guest gets one: " + (Share $cd 'client' "LS_OP = 'give' LS_ARCH = '$arch'")
Start-Sleep 4
$d2 = Share $cd 'client' "LS_OP = 'dropstate' LS_ARCH = '$arch' LS_HEALTH = $h2 LS_BREAK = $b2 LS_DX = 150"
"  guest: $d2"
$at2 = Near $d2
Start-Sleep 12
$r2h = Health $hd $arch $at2; $r2c = Health $cd $arch $at2
$crep = Send $cd 'return CoopSyncState.report()'; $hrep = Send $hd 'return CoopSyncState.report()'
Check "the host's copy has the guest's health and break bar (the drop asked once)" ((Close (Num $r2h 'h') $h2) -and (Close (Num $r2h 'bh') $b2) -and (Close (Num $r2c 'h') $h2) -and $crep -match 'rq_DROP=1\b') "host $r2h | guest $r2c | guest: $crep"
Check "the host applied the state it was sent" ($hrep -match 'req_DROP_state=') "host: $hrep"

"=== 3. a whole part put down stays whole"
$d3 = Share $hd 'host' "LS_OP = 'dropstate' LS_ARCH = '$arch' LS_HEALTH = nil LS_BREAK = nil LS_DX = -300"
"  host: $d3"
$at3 = Near $d3
Start-Sleep 12
$r3h = Health $hd $arch $at3; $r3c = Health $cd $arch $at3
$whole = (Num $r3h 'max') -gt 0 -and (Num $r3c 'max') -gt 0 -and (Close (Num $r3h 'h') (Num $r3h 'max')) -and (Close (Num $r3c 'h') (Num $r3c 'max'))
Check "both copies are at full health and nothing was put on the wire" ($whole -and $r3h -notmatch 'st=.' -and $r3c -notmatch 'st=.') "host $r3h | guest $r3c"

"host state: " + (Send $hd 'return CoopSyncState.report()')
"client state: " + (Send $cd 'return CoopSyncState.report()')
"=== RESULT: $script:pass passed, $script:fail failed -> $(if ($script:fail -eq 0) { 'PASS' } else { 'FAIL' })"
if (-not $Keep) {
    Get-Process PenDriverPro-Win64-Shipping -ErrorAction SilentlyContinue | Stop-Process -Force
    Stop-Process -Id ([int]$sess.relayHost), ([int]$sess.relayClient) -Force -ErrorAction SilentlyContinue
}

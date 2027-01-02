# Both local games calibrate CoopPlayers.nowMs against the same wall clock.
# Schedule one snapshot before collecting either result. Never pick a sample
# based on position error. Called by drive-test and owncar-test.
function Measure-CarPair([string]$method) {
    $at = [DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds() + 2000
    $code = @"
local p = CoopPlayers
local delay = $at - p.nowMs()
PAIR_RESULT = nil
if delay <= 0 then return 'late' end
Dev.after(delay, function()
    local stamp = p.nowMs()
    PAIR_RESULT = 'sample_ms=' .. stamp .. ' ' .. p.$method()
end)
return 'armed'
"@
    foreach ($dir in $hd, $cd) {
        $armed = Send $dir $code
        if ($armed -ne 'armed') { throw "Cannot schedule $method on $dir ($armed)" }
    }
    Start-Sleep -Milliseconds 2300
    $hostSample = KV (Send $hd 'return PAIR_RESULT or "missing"')
    $guestSample = KV (Send $cd 'return PAIR_RESULT or "missing"')
    foreach ($s in $hostSample, $guestSample) {
        if (-not $s.sample_ms -or [math]::Abs([long]$s.sample_ms - $at) -gt 150) {
            throw "Missed $method sample at $at ($($s.raw))"
        }
    }
    $hostSample
    $guestSample
}

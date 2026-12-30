function Status($chan) {
    # session.lua removes the old file before renaming its complete replacement.
    # Retry only unavailable snapshots. Never reuse an earlier zone's counters.
    for ($attempt = 0; $attempt -lt 10; $attempt++) {
        $line = Get-Content "$chan\status.txt" -TotalCount 1 -ErrorAction SilentlyContinue
        if ($line) { return KV $line }
        Start-Sleep -Milliseconds 25
    }
    KV ''
}

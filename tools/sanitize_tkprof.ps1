$ErrorActionPreference = 'Stop'

$projectRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
$target = Join-Path $projectRoot 'trace\rhff_phase10_tkprof.txt'
$encoding = New-Object System.Text.UTF8Encoding($false)
$text = [System.IO.File]::ReadAllText($target)
$text = $text -replace 'C:\\app\\dejoie\\product\\21c\\diag\\rdbms\\xe\\xe\\trace\\xe_ora_6824_RHFF_PHASE10\.trc', '<ORACLE_DIAGNOSTIC_TRACE>\xe_ora_6824_RHFF_PHASE10.trc'
$header = @"
Rwanda Health Facility Finder - sanitized TKPROF evidence
Student: Sangwa De Joie (20251SEN209), Group C
Trace date: 10 December 2026
Trace controls: waits enabled, bind capture disabled, plan statistics enabled
Privilege control: temporary direct ALTER SESSION grant revoked immediately after trace

"@
[System.IO.File]::WriteAllText($target, $header + $text, $encoding)
Write-Output "Sanitized $target"

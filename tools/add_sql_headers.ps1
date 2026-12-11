$ErrorActionPreference = 'Stop'

$projectRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
$header = "-- Student: Sangwa De Joie (20251SEN209), Group C`r`n-- Project: Rwanda Health Facility Finder`r`n"
$encoding = New-Object System.Text.UTF8Encoding($false)
$updated = 0

Get-ChildItem -LiteralPath $projectRoot -Recurse -File -Filter '*.sql' |
    Where-Object { $_.FullName -notmatch '[\\/]tmp[\\/]' } |
    ForEach-Object {
        $content = [System.IO.File]::ReadAllText($_.FullName)
        if ($content -notmatch '(?m)^-- Student: Sangwa De Joie \(20251SEN209\), Group C\s*$' -or
            $content -notmatch '(?m)^-- Project: Rwanda Health Facility Finder\s*$') {
            [System.IO.File]::WriteAllText($_.FullName, $header + $content, $encoding)
            $updated++
        }
    }

Write-Output "Updated $updated SQL files with the required student/project header."

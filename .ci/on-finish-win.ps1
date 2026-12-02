# ABOUT
# Appveyor CI Windows script called from on-finish to review log for warnings and errors
#
# LICENSE
# This program or module is free software: you can redistribute it and/or
# modify it under the terms of the GNU General Public License as published
# by the Free Software Foundation, either version 2 of the License, or
# version 3 of the License, or (at your option) any later versison. It is
# provided for educational purposes and is distributed in the hope that
# it will be useful, but WITHOUT ANY WARRANTY; without even the implied
# warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See
# the GNU General Public License for more details.
#
# AUTHOR
# Dave Baxter, 2027

# Delay to allow flushing to the log
Start-Sleep -Seconds 5

# Get the Appveyor console log
$jobId = $env:APPVEYOR_JOB_ID
$logUrl = "https://ci.appveyor.com/api/buildjobs/$jobId/log"

$response = Invoke-WebRequest -Uri $logUrl -UseBasicParsing

if ($response.Content -is [byte[]]) {
    $log = [System.Text.Encoding]::UTF8.GetString($response.Content)
} else {
    $log = $response.Content
}

if (-not $log) {
    Write-Host "No log content returned from API, skipping scan." -ForegroundColor Red
    exit 0
}

# Parse the log for lines with warnings or errors
$lines = $log -split "`r?`n"

$found = $lines | Where-Object { $_ -match '(?i)(error|warning)' }

if ($found) {
    Write-Host "`n=== $($found.Count) matching line(s) ===" -ForegroundColor Yellow
    $found | ForEach-Object { Write-Host $_ }
} else {
    Write-Host "`nNo errors or warnings found." -ForegroundColor Green
}

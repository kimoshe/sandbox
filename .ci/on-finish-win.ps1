Start-Sleep -Seconds 5
$jobId = $env:APPVEYOR_JOB_ID
$logUrl = "https://ci.appveyor.com/api/buildjobs/$jobId/log"

$response = Invoke-WebRequest -Uri $logUrl -UseBasicParsing

if ($response.Content -is [byte[]]) {
    $log = [System.Text.Encoding]::UTF8.GetString($response.Content)
} else {
    $log = $response.Content
}

if (-not $log) { exit 0 }

$lines = $log -split "`r?`n"

# Tag script-echo lines, then exclude them
$lines = $lines | ForEach-Object {
    if ($_ -match 'Write-Host|\$matches|\$lines|\$log|\$response|\.ps1') {
        "[SCRIPT]$_"
    } else {
        $_
    }
} | Where-Object { $_ -notmatch '^\[SCRIPT\]' }

$found = $lines | Where-Object { $_ -match '(?i)(error|warning)' }

if ($found) {
    Write-Host "`n=== $($found.Count) matching line(s) ===" -ForegroundColor Yellow
    $found | ForEach-Object { Write-Host $_ }
} else {
    Write-Host "`nNo errors or warnings found." -ForegroundColor Green
}

$logFile = "C:\Temp\https_test_log.txt"
$intervalSeconds = 3
$url = "https://www.google.com"

if (!(Test-Path "C:\Temp")) {
    New-Item -ItemType Directory -Path "C:\Temp" | Out-Null
}

while ($true) {
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

    try {
        $response = Invoke-WebRequest -Uri $url -Method Head -TimeoutSec 5 -UseBasicParsing
        $line = "$timestamp SUCCESS HTTP $($response.StatusCode)"
    }
    catch {
        $line = "$timestamp CONNECTION ERROR"
    }

    Write-Host $line
    Add-Content -Path $logFile -Value $line

    Start-Sleep -Seconds $intervalSeconds
}

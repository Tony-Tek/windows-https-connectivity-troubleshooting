$logFile = "C:\Temp\https_tcp_test_log.txt"
$intervalSeconds = 3
$hostName = "www.google.com"
$url = "https://www.google.com"

if (!(Test-Path "C:\Temp")) {
    New-Item -ItemType Directory -Path "C:\Temp" | Out-Null
}

while ($true) {
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

    try {
        $tcpResult = Test-NetConnection $hostName -Port 443 -WarningAction SilentlyContinue
        if ($tcpResult.TcpTestSucceeded) {
            $tcpStatus = "TCP OK"
        } else {
            $tcpStatus = "TCP FAIL"
        }
    }
    catch {
        $tcpStatus = "TCP ERROR"
    }

    try {
        $response = Invoke-WebRequest -Uri $url -Method Head -TimeoutSec 5 -UseBasicParsing
        $httpsStatus = "HTTPS OK"
    }
    catch {
        $httpsStatus = "HTTPS FAIL"
    }

    $line = "$timestamp | $tcpStatus | $httpsStatus"
    Write-Host $line
    Add-Content -Path $logFile -Value $line

    Start-Sleep -Seconds $intervalSeconds
}

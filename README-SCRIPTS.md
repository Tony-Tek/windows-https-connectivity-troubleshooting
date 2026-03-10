# Script Usage Notes

## 1. HTTPS-only monitor
File: `https_monitor.ps1`

### Purpose
Continuously test HTTPS connectivity and log whether the request succeeds or fails.

### What it helps validate
- Whether HTTPS traffic is intermittently failing
- Whether the timing of failures aligns with the observed user impact

### Output example
```text
2026-03-10 09:41:01 SUCCESS HTTP 200
2026-03-10 09:41:04 SUCCESS HTTP 200
2026-03-10 09:41:07 CONNECTION ERROR
```

## 2. HTTPS + TCP monitor
File: `https_tcp_monitor.ps1`

### Purpose
Compare basic TCP 443 reachability with a higher-layer HTTPS request.

### Important note
For very short outages, `Test-NetConnection` may block long enough that it misses the transient failure and returns after the connection has already recovered.

Use this script as a reference tool, not as the only source of truth.

### Output example
```text
2026-03-10 09:55:01 | TCP OK | HTTPS OK
2026-03-10 09:55:04 | TCP OK | HTTPS FAIL
```

## Running a script
From PowerShell:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\https_monitor.ps1
```

or

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\https_tcp_monitor.ps1
```

## Log files
The scripts write logs to:
- `C:\Temp\https_test_log.txt`
- `C:\Temp\https_tcp_test_log.txt`

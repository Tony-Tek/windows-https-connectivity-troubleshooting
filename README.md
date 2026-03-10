# Intermittent HTTPS Connectivity Troubleshooting (Windows)

## Overview
This repository documents a real-world troubleshooting case involving intermittent internet issues on a Windows PC where basic connectivity appeared stable, but HTTPS-based traffic intermittently failed.

The goal was not only to resolve the issue, but to use the incident as a structured troubleshooting exercise aligned with an infrastructure engineering mindset: define the problem, scope the blast radius, test by layer, validate assumptions, and isolate the most likely root cause through controlled changes.

## Problem Summary
### Reported symptoms
- Internet connectivity on one Windows PC appeared intermittent.
- The issue occurred roughly every 5 to 10 minutes.
- Web pages would stop loading or error out.
- An AVD session would occasionally drop and then re-establish.
- The Wi-Fi icon continued to show as connected.
- Other devices on the same Wi-Fi network, such as a phone, continued working normally.

### Network context
- A VPN was being used at the network level, not as a device VPN on the PC.
- Antivirus was installed on the PC with Web Protection and Real-time Protection enabled.

## Troubleshooting Objective
Determine whether the failure existed at the physical/link layer, IP connectivity layer, DNS layer, TCP connectivity layer, or higher in the HTTPS/TLS/application path.

## Troubleshooting Process
### 1. Scope and blast radius
The issue affected only one PC while other devices on the same network remained functional.

**Interpretation:**
- Less likely to be ISP-wide.
- Less likely to be a full router/network outage.
- More likely to be client-specific.

### 2. Continuous ping baselining
Continuous pings were run to:
- The local gateway
- `8.8.8.8`
- `google.com`

**Observed behavior:**
- Pings were generally stable.
- Packet loss did not cleanly align with the user-facing outage.
- During some outages, pings remained consistent while browsing and AVD traffic failed.

**Interpretation:**
- Basic reachability existed.
- ICMP alone was not an adequate measure of user experience.

### 3. DNS validation
`nslookup google.com` succeeded during the outage.

**Interpretation:**
- DNS resolution was functioning.
- The issue was likely above basic name resolution.

### 4. HTTPS behavior validation
`curl`/HTTPS-style requests failed during the outage even when pings remained stable.

**Interpretation:**
- The issue was affecting HTTPS traffic more directly than ICMP or DNS.
- Suspicion moved higher in the stack toward TCP/TLS/session/application behavior.

### 5. TCP 443 spot checks
`Test-NetConnection` / `tnc` to port 443 was tested.

**Observed limitation:**
- The command often completed only after connectivity had already recovered.
- This made it too slow/blocking to reliably capture very short outages.

**Interpretation:**
- The TCP test had limited value for short transient failures.
- The HTTPS test remained the more trustworthy symptom-aligned indicator.

### 6. Continuous HTTPS monitoring
A PowerShell script was built to continuously test HTTPS connectivity and log results to screen and file for later review.

**Purpose:**
- Catch short-lived HTTPS failures.
- Build a timeline of success/failure events.
- Improve repeatability for future troubleshooting.

### 7. Security stack review
Because the problem affected multiple browsers and appeared higher than ICMP/DNS, endpoint security software became a stronger suspect.

Antivirus was identified on the PC with the following enabled:
- Web Protection
- Real-time Protection
- Scheduled scans

### 8. Controlled change
Only **Web Protection** was disabled.
Real-time Protection remained enabled.

**Observed result:**
- Pages began loading faster/snappier.
- The intermittent outages stopped.
- Over 30 minutes of testing showed the issue appeared resolved.

## Conclusion
The most likely root cause was **Web Protection interfering with HTTPS traffic on the client**.

This likely manifested as:
- HTTPS inspection delays
- TLS/session handling interference
- client-side filtering instability

## Why this conclusion is reasonable
The evidence chain supported it:
- Only one PC was affected.
- Wi-Fi remained associated.
- Other devices on the same network worked normally.
- DNS succeeded during outages.
- ICMP remained mostly stable.
- HTTPS requests failed during outages.
- Disabling Web Protection resolved the issue.

## Key Engineering Takeaways
### 1. ICMP is not user experience
A healthy ping does not prove that TCP, TLS, or application traffic is healthy.

### 2. Test as close to the symptom as possible
Because the user impact was web/AVD disruption, HTTPS-based tests provided better signal than ping alone.

### 3. Validate the measurement method
Some commands, like `Test-NetConnection`, may be too slow or blocking to catch short transient failures.

### 4. Controlled changes matter
Disabling a single feature (Web Protection) instead of broadly turning off all security controls improved confidence in the root cause.

### 5. Endpoint security can mimic network problems
Web filtering and HTTPS inspection can create symptoms that feel like general internet instability while leaving ICMP and DNS mostly intact.

## Files in This Repository
- `scripts/https_monitor.ps1` — continuous HTTPS status logger
- `scripts/https_tcp_monitor.ps1` — combined HTTPS + TCP 443 logger (included for comparison, though TCP checks may miss brief outages)
- `scripts/README-SCRIPTS.md` — usage notes for the scripts

## Recommended Next Validation
If full confirmation is desired:
1. Re-enable Web Protection.
2. Re-run the HTTPS monitoring script.
3. Confirm whether the intermittent issue returns.
4. Disable Web Protection again and confirm stability resumes.

This would provide a stronger before/after validation loop.

## Portfolio Value
This project demonstrates:
- structured troubleshooting
- layered network analysis
- instrumentation design
- evidence-based isolation
- disciplined change control
- clear technical documentation

These are directly relevant to infrastructure engineering, platform engineering, SRE, and systems troubleshooting roles.

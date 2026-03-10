# Windows HTTPS Connectivity Troubleshooting Case Study

## Overview

This case study demonstrates a real-world troubleshooting workflow used to isolate intermittent HTTPS failures on a Windows workstation.

The goal of this investigation was to methodically isolate the root cause using structured infrastructure troubleshooting techniques and lightweight instrumentation scripts.

This project also serves as a reusable diagnostic toolkit for future HTTPS connectivity investigations.

---

## Environment

Client Device:
- Windows PC

Network:
- Home network with VPN running at the router level
- Wi-Fi connectivity

Security Software:
- Antivirus
- Web Protection enabled

---

## Initial Symptoms

The following behavior was observed:

- Web pages intermittently failed to load
- Azure Virtual Desktop (AVD) sessions dropped briefly
- Wi-Fi remained connected
- Issue occurred approximately every 5–10 minutes
- Other devices on the network were unaffected

---

## Troubleshooting Methodology

A layered troubleshooting approach was used to isolate the issue.

### Step 1 — Connectivity Validation

Continuous ping tests were used to validate network reachability.

Tests included:

- Gateway ping
- Public IP ping (8.8.8.8)
- DNS-based ping (google.com)

Results:
- Connectivity remained mostly stable
- Packet loss was minimal and inconsistent with the user-facing failure

---

### Step 2 — DNS Validation

DNS resolution was tested using:

nslookup google.com

Result:
- DNS resolution succeeded even during outage events

---

### Step 3 — HTTPS Testing

HTTPS requests were tested using curl and PowerShell web requests.

Results:
- HTTPS requests intermittently failed while ICMP and DNS remained functional

This suggested the issue existed **above basic network connectivity**.

---

### Step 4 — Instrumentation

PowerShell scripts were created to continuously monitor:

- HTTPS connectivity
- TCP port 443 reachability

Scripts log timestamps and success/failure events for later analysis.

---

### Step 5 — Root Cause Isolation

Endpoint security software was investigated.

Antivirus **Web Protection** was temporarily disabled while maintaining other protections.

Results:

- HTTPS failures stopped
- Page load performance improved
- No additional connectivity interruptions occurred

---

## Root Cause

The issue was caused by Antivirus Web Protection interfering with HTTPS traffic inspection.

This module likely introduced instability during TLS session handling.

---

## Resolution

Disabling Antivirus Web Protection resolved the issue while maintaining real-time antivirus protection.

---

## Engineering Skills Demonstrated

This troubleshooting exercise demonstrates several core infrastructure engineering skills:

- Layered network troubleshooting methodology
- Evidence-driven root cause analysis
- Use of PowerShell to build diagnostic instrumentation
- Identification of application-layer failures despite lower-layer connectivity success
- Controlled testing and validation of environmental changes
- Technical documentation of real-world investigations

These skills are critical for infrastructure engineering, site reliability engineering (SRE), and cybersecurity operations roles.

---

## Scripts Included

https_monitor.ps1  
Continuous HTTPS connectivity monitoring.

https_tcp_monitor.ps1  
Combined TCP and HTTPS monitoring for deeper diagnostics.

---

## Lessons Learned

Key takeaways from this investigation:

- Always troubleshoot **layer by layer**
- ICMP success does not guarantee application connectivity
- Endpoint security software can interfere with encrypted traffic
- Continuous instrumentation helps capture short-lived network events

---

## Author

Tony-Tek

Infrastructure / Cybersecurity Engineering

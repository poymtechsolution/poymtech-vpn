# POYMTECH VPN

Free WireGuard VPN starter by **Abubakar Muhammad Basheer** (POYMTECHSolution, Ilorin, Nigeria).

**First free server: UK London.** Other countries (USA, Germany, Netherlands,
Canada, Japan, Australia) are planned expansion and go live only when a real
server exists in each country.

> Honest limit: no VPN is 100% anonymous or completely undetectable. Some
> websites detect and block VPN/cloud IP addresses. This project improves
> privacy and changes your apparent location; it does not promise invisibility.

## Project structure

```
poymtech-vpn/
├── index.html                  # Mobile-first website (deploy free on Cloudflare Pages)
├── README.md                   # This file
├── server/
│   └── setup-wireguard.sh      # Ubuntu WireGuard server setup + add-client helper
├── android/                    # Android app source skeleton (Kotlin)
│   ├── settings.gradle.kts
│   ├── build.gradle.kts
│   └── app/
│       ├── build.gradle.kts
│       └── src/main/
│           ├── AndroidManifest.xml
│           ├── java/com/poymtech/vpn/
│           │   ├── MainActivity.kt
│           │   ├── PoymtechVpnService.kt
│           │   ├── Server.kt
│           │   └── WireGuardConfig.kt
│           └── res/values/strings.xml
└── docs/
    └── PRIVACY.md              # No-log design and its limits
```

## Free server setup — Oracle Cloud UK London (step by step)

Oracle Always Free gives one home region. Choose carefully: it cannot be
changed easily later.

1. Go to Oracle Cloud Free Tier signup (oracle.com/cloud/free).
2. Sign up with your email. **Home region: UK South (London)**.
3. Complete identity verification. A bank card is required for verification;
   Always Free resources are not charged, but read every screen and do not
   upgrade to Pay As You Go unless you decide to.
4. In the Oracle console: **Compute → Instances → Create instance**.
   - Image: **Ubuntu 22.04 or 24.04** (Always Free eligible shape, e.g. Ampere A1 or VM.Standard.E2.1.Micro).
   - Save the SSH private key when offered — you need it to log in.
5. Open the VPN port: **Networking → Virtual Cloud Network → Security Lists**
   → add ingress rule: source `0.0.0.0/0`, protocol **UDP**, destination port **51820**.
6. Note the instance **public IP address**.
7. SSH in from a terminal: `ssh -i your-key.key ubuntu@YOUR_PUBLIC_IP`
8. Copy `server/setup-wireguard.sh` to the server and run:
   ```bash
   chmod +x setup-wireguard.sh
   sudo ./setup-wireguard.sh
   ```
   The script installs WireGuard, enables IP forwarding + NAT, starts
   `wg-quick@wg0`, and prints how to add a client.
9. Add your phone as the first client (script option / `add-client` helper it
   installs). It generates a client config + QR code. Scan the QR with the
   official WireGuard Android app to test immediately.
10. Test: connect, then check your IP location shows **London, United Kingdom**,
    run a DNS leak test, and confirm normal browsing works.
11. Only after that test passes: put the server details into the Android app,
    build the APK, and update the website status from "in setup" to "live".

## Website deploy (free)

Upload `index.html` to Cloudflare Pages (or any static host). No build step.

## Android app

Open `android/` in Android Studio. The skeleton contains the country list,
a `VpnService` implementation shell, and a WireGuard config import placeholder.
It does **not** connect to a live server until the UK server exists and a real
config is added — the UI says so honestly.

## Security notes

- Never commit private keys or real client configs to GitHub.
- Keep the server updated: `sudo apt update && sudo apt upgrade`.
- One key pair per user/device; revoke by removing the peer from `wg0.conf`.

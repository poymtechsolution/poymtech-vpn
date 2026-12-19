# POYMTECH VPN Architecture

## Goal

Build a free-first, phone-friendly VPN service using proven open technology.

## Components

1. **Website** — mobile-first public page explaining countries, privacy, honest limits and app status.
2. **WireGuard server** — Ubuntu server in the selected country. First server: UK London on Oracle Cloud Always Free.
3. **Android app** — Kotlin app using Android `VpnService`, with a maintained WireGuard tunnel engine to be integrated before public release.
4. **Client provisioning** — each device receives its own WireGuard peer/config so access can be revoked per device.

## Traffic flow

```text
Android phone
  → encrypted WireGuard tunnel (UDP 51820)
  → POYMTECH VPN server in selected country
  → internet
```

Websites see the VPN server IP location. The user's local network sees encrypted WireGuard traffic to the server, subject to normal network metadata.

## Standard choices

- Protocol: WireGuard
- Server OS: Ubuntu LTS
- VPN subnet: `10.8.0.0/24`
- Server tunnel address: `10.8.0.1/24`
- First client address: `10.8.0.2/32`
- DNS inside tunnel: configurable; default script uses `1.1.1.1` and `1.0.0.1`
- NAT: iptables MASQUERADE on the server public interface

## Roadmap

1. UK London free server live and tested.
2. Android tunnel engine integration and Itel A70 test.
3. Kill switch, DNS-leak checks, reconnect handling.
4. Per-user provisioning/revocation.
5. Additional countries only after real servers are provisioned and tested.
6. Public APK release after security and privacy review.

## Non-goals / honest limits

- No claim of complete anonymity.
- No claim that websites cannot detect VPN/datacenter IPs.
- No custom encryption.
- No logging of browsing history by design.
- No public sharing of client configs or private keys.

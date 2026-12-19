# POYMTECH VPN Android Skeleton

Kotlin Android source skeleton for POYMTECH VPN.

## Included

- Country list: UK free first; USA coming; Germany, Netherlands, Canada, Japan and Australia planned.
- Android `VpnService` permission flow.
- Foreground VPN service placeholder.
- WireGuard `.conf` import placeholder using Android document picker.
- Honest UI copy: no undetectable or complete-anonymity claims.

## Not yet included

This is a skeleton, not a finished public VPN app. Before APK release:

1. Integrate a maintained WireGuard Android tunnel engine/library.
2. Parse and securely store imported WireGuard configs.
3. Implement connect/disconnect using the real tunnel.
4. Add kill-switch behaviour and DNS-leak protection checks.
5. Add reconnect handling for Wi-Fi/mobile-data changes.
6. Test on Basheer's Itel A70 with the UK London server.
7. Add privacy policy, support contact and Play Store compliance text if publishing.

## Package

`com.poymtech.vpn`

Founder / Developer: **Abubakar Muhammad Basheer**

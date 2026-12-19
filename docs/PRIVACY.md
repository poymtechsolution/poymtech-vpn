# Privacy design — POYMTECH VPN

## No-log design
- WireGuard server with no browsing, DNS-query or connection-history logging
  configured. WireGuard itself keeps no session history by default.
- No user data sold or shared. No ads trackers on the website.

## Limits (read this)
- The server must see your real IP while connected to route replies.
- The cloud host (e.g. Oracle) can see the server exists and its traffic volume.
- Websites you log into still know your account; cookies/fingerprinting still work.
- Some websites detect/block VPN IP ranges. No VPN is undetectable or 100% anonymous.

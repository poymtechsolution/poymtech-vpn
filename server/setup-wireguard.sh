#!/usr/bin/env bash
# POYMTECH VPN — WireGuard server setup for Ubuntu 22.04/24.04
# Run on the Oracle UK London free instance:  sudo ./setup-wireguard.sh
set -euo pipefail

WG_PORT="${WG_PORT:-51820}"
WG_NET="10.8.0.0/24"
WG_SERVER_IP="10.8.0.1/24"
IFACE="$(ip route show default | awk '/default/ {print $5; exit}')"

if [ "$(id -u)" -ne 0 ]; then echo "Run with sudo."; exit 1; fi
echo "==> Public interface: $IFACE  Port: $WG_PORT/udp"

echo "==> Installing WireGuard..."
apt-get update -y
DEBIAN_FRONTEND=noninteractive apt-get install -y wireguard qrencode iptables

echo "==> Enabling IP forwarding..."
grep -q '^net.ipv4.ip_forward=1' /etc/sysctl.conf || echo 'net.ipv4.ip_forward=1' >> /etc/sysctl.conf
sysctl -w net.ipv4.ip_forward=1 >/dev/null

umask 077
mkdir -p /etc/wireguard/clients
cd /etc/wireguard
[ -f server_private.key ] || wg genkey | tee server_private.key | wg pubkey > server_public.key
SERVER_PRIV="$(cat server_private.key)"

if [ ! -f wg0.conf ]; then
  cat > wg0.conf <<EOF
[Interface]
Address = $WG_SERVER_IP
ListenPort = $WG_PORT
PrivateKey = $SERVER_PRIV
# NAT for VPN clients (no traffic logging is configured anywhere in this setup)
PostUp = iptables -A FORWARD -i wg0 -j ACCEPT; iptables -t nat -A POSTROUTING -o $IFACE -j MASQUERADE
PostDown = iptables -D FORWARD -i wg0 -j ACCEPT; iptables -t nat -D POSTROUTING -o $IFACE -j MASQUERADE
EOF
  echo "==> Wrote /etc/wireguard/wg0.conf"
fi

# Helper: add a client, print config + QR for the WireGuard phone app
cat > /usr/local/bin/poymtech-add-client <<'EOS'
#!/usr/bin/env bash
# Usage: sudo poymtech-add-client <name> <last-ip-octet>   e.g. sudo poymtech-add-client basheer-phone 2
set -euo pipefail
NAME="${1:?client name required}"; OCTET="${2:?IP last octet required, e.g. 2}"
cd /etc/wireguard; umask 077
PRIV="$(wg genkey)"; PUB="$(echo "$PRIV" | wg pubkey)"
SERVER_PUB="$(cat server_public.key)"
PUBLIC_IP="$(curl -s https://api.ipify.org || echo YOUR_SERVER_PUBLIC_IP)"
cat >> wg0.conf <<EOF

# client: $NAME
[Peer]
PublicKey = $PUB
AllowedIPs = 10.8.0.$OCTET/32
EOF
cat > "clients/$NAME.conf" <<EOF
[Interface]
PrivateKey = $PRIV
Address = 10.8.0.$OCTET/32
DNS = 1.1.1.1

[Peer]
PublicKey = $SERVER_PUB
Endpoint = $PUBLIC_IP:51820
AllowedIPs = 0.0.0.0/0, ::/0
PersistentKeepalive = 25
EOF
systemctl restart wg-quick@wg0
echo "Client config saved: /etc/wireguard/clients/$NAME.conf"
echo "Scan this QR with the WireGuard Android app:"
qrencode -t ansiutf8 < "clients/$NAME.conf"
EOS
chmod +x /usr/local/bin/poymtech-add-client

echo "==> Starting WireGuard..."
systemctl enable --now wg-quick@wg0
wg show || true

cat <<'NEXT'

Done. Next steps:
1. Make sure Oracle Security List allows UDP 51820 inbound.
2. Add your phone:   sudo poymtech-add-client basheer-phone 2
3. Scan the QR with the official WireGuard app and connect.
4. Verify your IP location shows London, United Kingdom + run a DNS leak test.
NEXT

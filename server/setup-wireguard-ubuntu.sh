#!/usr/bin/env bash
set -euo pipefail

# POYMTECH VPN — Ubuntu WireGuard server setup
# First target: Oracle Cloud Always Free, UK London home region.
# Run as root/sudo on a fresh Ubuntu LTS server.
# This script creates one starter client config. Treat it as a secret.

WG_INTERFACE="${WG_INTERFACE:-wg0}"
WG_PORT="${WG_PORT:-51820}"
WG_SUBNET="${WG_SUBNET:-10.8.0.0/24}"
SERVER_ADDRESS="${SERVER_ADDRESS:-10.8.0.1/24}"
CLIENT_NAME="${CLIENT_NAME:-basheer-phone}"
CLIENT_ADDRESS="${CLIENT_ADDRESS:-10.8.0.2/32}"
CLIENT_DNS="${CLIENT_DNS:-1.1.1.1, 1.0.0.1}"
WG_DIR="/etc/wireguard"
CLIENT_DIR="${WG_DIR}/clients"

if [[ "${EUID}" -ne 0 ]]; then
  echo "Please run with sudo: sudo ./setup-wireguard-ubuntu.sh" >&2
  exit 1
fi

if ! command -v apt-get >/dev/null 2>&1; then
  echo "This script is for Ubuntu/Debian systems with apt-get." >&2
  exit 1
fi

echo "==> Installing WireGuard and tools"
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y wireguard iptables ufw curl iproute2

echo "==> Detecting public interface and public IP"
PUBLIC_INTERFACE="$(ip route show default | awk '/default/ {print $5; exit}')"
if [[ -z "${PUBLIC_INTERFACE}" ]]; then
  echo "Could not detect public network interface." >&2
  exit 1
fi

PUBLIC_IP="${PUBLIC_IP:-$(curl -fsS https://api.ipify.org || true)}"
if [[ -z "${PUBLIC_IP}" ]]; then
  echo "Could not detect public IP. Re-run with PUBLIC_IP=YOUR_SERVER_PUBLIC_IP" >&2
  exit 1
fi

echo "Public interface: ${PUBLIC_INTERFACE}"
echo "Public IP: ${PUBLIC_IP}"
echo "WireGuard UDP port: ${WG_PORT}"

echo "==> Enabling IPv4 forwarding"
cat >/etc/sysctl.d/99-poymtech-vpn.conf <<'EOF'
net.ipv4.ip_forward=1
EOF
sysctl --system >/dev/null

echo "==> Creating WireGuard keys and config"
umask 077
mkdir -p "${CLIENT_DIR}"
chmod 700 "${WG_DIR}" "${CLIENT_DIR}"

if [[ ! -f "${WG_DIR}/server-private.key" ]]; then
  wg genkey > "${WG_DIR}/server-private.key"
fi
chmod 600 "${WG_DIR}/server-private.key"
SERVER_PRIVATE_KEY="$(cat "${WG_DIR}/server-private.key")"
SERVER_PUBLIC_KEY="$(printf '%s' "${SERVER_PRIVATE_KEY}" | wg pubkey)"
printf '%s\n' "${SERVER_PUBLIC_KEY}" > "${WG_DIR}/server-public.key"
chmod 644 "${WG_DIR}/server-public.key"

if [[ ! -f "${CLIENT_DIR}/${CLIENT_NAME}-private.key" ]]; then
  wg genkey > "${CLIENT_DIR}/${CLIENT_NAME}-private.key"
fi
chmod 600 "${CLIENT_DIR}/${CLIENT_NAME}-private.key"
CLIENT_PRIVATE_KEY="$(cat "${CLIENT_DIR}/${CLIENT_NAME}-private.key")"
CLIENT_PUBLIC_KEY="$(printf '%s' "${CLIENT_PRIVATE_KEY}" | wg pubkey)"
printf '%s\n' "${CLIENT_PUBLIC_KEY}" > "${CLIENT_DIR}/${CLIENT_NAME}-public.key"
chmod 644 "${CLIENT_DIR}/${CLIENT_NAME}-public.key"

cat > "${WG_DIR}/${WG_INTERFACE}.conf" <<EOF
[Interface]
Address = ${SERVER_ADDRESS}
ListenPort = ${WG_PORT}
PrivateKey = ${SERVER_PRIVATE_KEY}
PostUp = iptables -A FORWARD -i ${WG_INTERFACE} -j ACCEPT; iptables -t nat -A POSTROUTING -o ${PUBLIC_INTERFACE} -j MASQUERADE
PostDown = iptables -D FORWARD -i ${WG_INTERFACE} -j ACCEPT; iptables -t nat -D POSTROUTING -o ${PUBLIC_INTERFACE} -j MASQUERADE

[Peer]
# ${CLIENT_NAME}
PublicKey = ${CLIENT_PUBLIC_KEY}
AllowedIPs = ${CLIENT_ADDRESS}
EOF
chmod 600 "${WG_DIR}/${WG_INTERFACE}.conf"

cat > "${CLIENT_DIR}/${CLIENT_NAME}.conf" <<EOF
[Interface]
PrivateKey = ${CLIENT_PRIVATE_KEY}
Address = ${CLIENT_ADDRESS}
DNS = ${CLIENT_DNS}

[Peer]
PublicKey = ${SERVER_PUBLIC_KEY}
Endpoint = ${PUBLIC_IP}:${WG_PORT}
AllowedIPs = 0.0.0.0/0
PersistentKeepalive = 25
EOF
chmod 600 "${CLIENT_DIR}/${CLIENT_NAME}.conf"

echo "==> Configuring firewall"
# Allow SSH and WireGuard. Review UFW rules before enabling on production servers.
ufw allow OpenSSH >/dev/null || true
ufw allow "${WG_PORT}/udp" >/dev/null
ufw --force enable >/dev/null || true

echo "==> Enabling and starting WireGuard"
systemctl enable "wg-quick@${WG_INTERFACE}"
systemctl restart "wg-quick@${WG_INTERFACE}"

echo
echo "POYMTECH VPN WireGuard server is running."
echo "Interface: ${WG_INTERFACE}"
echo "Endpoint: ${PUBLIC_IP}:${WG_PORT}"
echo "Client config: ${CLIENT_DIR}/${CLIENT_NAME}.conf"
echo
echo "IMPORTANT:"
echo "1. In Oracle Cloud, allow ingress UDP ${WG_PORT} in the security list/NSG."
echo "2. Copy the client config only through a secure private channel."
echo "3. Never commit the client config or private keys to GitHub."
echo "4. Test that the connected phone shows a United Kingdom IP location."
echo
wg show "${WG_INTERFACE}" || true

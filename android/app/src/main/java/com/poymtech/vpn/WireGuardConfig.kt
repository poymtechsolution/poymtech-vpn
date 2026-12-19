package com.poymtech.vpn

/**
 * WireGuard config import placeholder.
 *
 * TODO (after the Oracle UK London server is live and tested):
 *  - Parse an imported .conf (Interface: PrivateKey/Address/DNS;
 *    Peer: PublicKey/Endpoint/AllowedIPs/PersistentKeepalive).
 *  - Store the private key in Android Keystore-backed encrypted storage.
 *  - Hand the config to the WireGuard tunnel library (GoBackend).
 * Never hard-code a real private key in source or commit one to GitHub.
 */
data class WireGuardConfig(
    val privateKey: String,
    val address: String,
    val dns: String = "1.1.1.1",
    val peerPublicKey: String,
    val endpoint: String, // e.g. "203.0.113.10:51820" — real UK server IP goes here after setup
    val allowedIps: String = "0.0.0.0/0, ::/0",
    val persistentKeepalive: Int = 25
) {
    companion object {
        fun parse(confText: String): WireGuardConfig? {
            // Placeholder: full parser lands with the tunnel library integration.
            return null
        }
    }
}

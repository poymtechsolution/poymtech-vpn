package com.poymtech.vpn

import android.content.Intent
import android.net.VpnService
import android.os.ParcelFileDescriptor

/**
 * VPN service shell using Android's official VpnService framework.
 *
 * Design goals once the UK server is live:
 *  - WireGuard tunnel (via com.wireguard.android:tunnel GoBackend)
 *  - Kill switch: block traffic when the tunnel is down (addDisallowedApplication
 *    is NOT used; instead keep the TUN interface up with no route on failure,
 *    and instruct users to enable Android "Always-on VPN" + "Block connections
 *    without VPN" in system settings).
 *  - DNS inside the tunnel only (addDnsServer) to prevent DNS leaks.
 */
class PoymtechVpnService : VpnService() {

    private var tun: ParcelFileDescriptor? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        // TODO: build tunnel from the selected server's WireGuardConfig.
        // Skeleton only — no live server yet, so we do not fake a connection.
        stopSelf()
        return START_NOT_STICKY
    }

    override fun onRevoke() {
        tun?.close(); tun = null
        super.onRevoke()
    }

    override fun onDestroy() {
        tun?.close(); tun = null
        super.onDestroy()
    }
}

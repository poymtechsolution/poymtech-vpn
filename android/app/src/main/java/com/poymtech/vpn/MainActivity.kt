package com.poymtech.vpn

import android.app.Activity
import android.net.VpnService
import android.os.Bundle
import android.widget.ArrayAdapter
import android.widget.Button
import android.widget.LinearLayout
import android.widget.ListView
import android.widget.TextView
import android.widget.Toast

/**
 * POYMTECH VPN — skeleton UI.
 * Shows the country list honestly: UK London free (in setup),
 * other countries coming. Connect requests VPN permission but does not
 * pretend to connect until a real server + config exist.
 */
class MainActivity : Activity() {

    private var selected: Server = Servers.all.first()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val title = TextView(this).apply {
            text = "POYMTECH VPN"
            textSize = 26f
            setPadding(48, 64, 48, 8)
        }
        val status = TextView(this).apply {
            text = "Free starter · UK London first server in setup. " +
                "No VPN is 100% anonymous or undetectable."
            setPadding(48, 0, 48, 24)
        }
        val list = ListView(this)
        list.adapter = ArrayAdapter(
            this, android.R.layout.simple_list_item_1,
            Servers.all.map {
                "${it.code}  ${it.country} — ${it.city}  ·  " +
                    if (it.live) "Free" else if (it.code == "GB") "Free · in setup" else "Coming"
            }
        )
        list.setOnItemClickListener { _, _, position, _ ->
            selected = Servers.all[position]
            status.text = if (selected.live)
                "${selected.country} selected."
            else
                "${selected.country} is not live yet — it needs a real server there first."
        }
        val connect = Button(this).apply {
            text = "Connect"
            setOnClickListener {
                if (!selected.live) {
                    Toast.makeText(
                        this@MainActivity,
                        "Server not live yet. UK London setup comes first.",
                        Toast.LENGTH_LONG
                    ).show()
                } else {
                    val prepare = VpnService.prepare(this@MainActivity)
                    if (prepare != null) startActivityForResult(prepare, 1)
                    // TODO: start PoymtechVpnService with the imported WireGuard config.
                }
            }
        }
        val importBtn = Button(this).apply {
            text = "Import WireGuard config (coming)"
            setOnClickListener {
                Toast.makeText(
                    this@MainActivity,
                    "Config import arrives with the UK server test build.",
                    Toast.LENGTH_LONG
                ).show()
            }
        }

        setContentView(LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            addView(title); addView(status); addView(list)
            addView(connect); addView(importBtn)
        })
    }
}

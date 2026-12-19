package com.poymtech.vpn

/** A VPN country. [live] is true only when a real server exists there. */
data class Server(
    val code: String,
    val country: String,
    val city: String,
    val free: Boolean,
    val live: Boolean
)

object Servers {
    val all = listOf(
        Server("GB", "United Kingdom", "London", free = true, live = false), // first free server, in setup
        Server("US", "United States", "Coming soon", free = true, live = false),
        Server("DE", "Germany", "Coming soon", free = true, live = false),
        Server("NL", "Netherlands", "Coming soon", free = true, live = false),
        Server("CA", "Canada", "Coming soon", free = true, live = false),
        Server("JP", "Japan", "Coming soon", free = true, live = false),
        Server("AU", "Australia", "Coming soon", free = true, live = false)
    )
}

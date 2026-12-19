package com.poymtech.vpn

enum class ServerStatus(val label: String) {
    FREE_FIRST("Free first server"),
    COMING("Coming"),
    PLANNED("Planned")
}

data class ServerCountry(
    val name: String,
    val city: String,
    val flagEmoji: String,
    val status: ServerStatus,
    val endpointHost: String? = null,
    val endpointPort: Int = 51820
)

object ServerRepository {
    val countries: List<ServerCountry> = listOf(
        ServerCountry(
            name = "United Kingdom",
            city = "London",
            flagEmoji = "🇬🇧",
            status = ServerStatus.FREE_FIRST,
            endpointHost = null // Set after Oracle UK London server is live.
        ),
        ServerCountry("United States", "Coming after UK test", "🇺🇸", ServerStatus.COMING),
        ServerCountry("Germany", "Frankfurt", "🇩🇪", ServerStatus.PLANNED),
        ServerCountry("Netherlands", "Amsterdam", "🇳🇱", ServerStatus.PLANNED),
        ServerCountry("Canada", "Toronto", "🇨🇦", ServerStatus.PLANNED),
        ServerCountry("Japan", "Tokyo", "🇯🇵", ServerStatus.PLANNED),
        ServerCountry("Australia", "Sydney", "🇦🇺", ServerStatus.PLANNED)
    )
}

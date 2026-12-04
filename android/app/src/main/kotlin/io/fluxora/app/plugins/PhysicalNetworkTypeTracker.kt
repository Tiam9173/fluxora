package io.fluxora.app.plugins

internal enum class PhysicalNetworkType {
    NONE,
    ETHERNET,
    WIFI,
    CELLULAR,
    OTHER,
}

internal data class PhysicalNetworkCandidate(
    val type: PhysicalNetworkType,
    val hasInternet: Boolean,
    val validated: Boolean,
    val isVpn: Boolean = false,
)

internal data class PhysicalNetworkTypeChange(
    val from: PhysicalNetworkType,
    val to: PhysicalNetworkType,
)

internal const val QUICK_RESPONSE_STARTUP_GRACE_MS = 3_000L
internal const val QUICK_RESPONSE_STABILIZATION_MS = 400L

internal fun selectPhysicalNetworkType(
    candidates: Collection<PhysicalNetworkCandidate>,
): PhysicalNetworkType = candidates
    .asSequence()
    .filter { it.hasInternet && !it.isVpn }
    .maxWithOrNull(
        compareBy<PhysicalNetworkCandidate> { if (it.validated) 1 else 0 }
            .thenBy {
                when (it.type) {
                    PhysicalNetworkType.ETHERNET -> 4
                    PhysicalNetworkType.WIFI -> 3
                    PhysicalNetworkType.CELLULAR -> 2
                    PhysicalNetworkType.OTHER -> 1
                    PhysicalNetworkType.NONE -> 0
                }
            },
    )
    ?.type
    ?: PhysicalNetworkType.NONE

internal class PhysicalNetworkTypeTracker {
    private var lastType: PhysicalNetworkType? = null

    @Synchronized
    fun update(candidates: Collection<PhysicalNetworkCandidate>): PhysicalNetworkTypeChange? {
        val current = selectPhysicalNetworkType(candidates)
        val previous = lastType
        lastType = current
        if (previous == null || previous == current) return null
        return PhysicalNetworkTypeChange(previous, current)
    }

    @Synchronized
    fun current(): PhysicalNetworkType = lastType ?: PhysicalNetworkType.NONE

    @Synchronized
    fun reset() {
        lastType = null
    }
}

internal fun shouldDispatchQuickResponse(
    enabled: Boolean,
    serviceRunning: Boolean,
    runningForMillis: Long,
    observedType: PhysicalNetworkType,
    expectedType: PhysicalNetworkType,
): Boolean = enabled && serviceRunning &&
    runningForMillis >= QUICK_RESPONSE_STARTUP_GRACE_MS &&
    observedType == expectedType

package io.fluxora.app.plugins

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class PhysicalNetworkTypeTrackerTest {
    @Test
    fun prefersWifiWhenWifiAndCellularAreBothValidated() {
        assertEquals(
            PhysicalNetworkType.WIFI,
            selectPhysicalNetworkType(
                listOf(
                    PhysicalNetworkCandidate(PhysicalNetworkType.WIFI, true, true),
                    PhysicalNetworkCandidate(PhysicalNetworkType.CELLULAR, true, true),
                ),
            ),
        )
    }

    @Test
    fun validatedCellularWinsOverUnvalidatedWifi() {
        assertEquals(
            PhysicalNetworkType.CELLULAR,
            selectPhysicalNetworkType(
                listOf(
                    PhysicalNetworkCandidate(PhysicalNetworkType.WIFI, true, false),
                    PhysicalNetworkCandidate(PhysicalNetworkType.CELLULAR, true, true),
                ),
            ),
        )
    }

    @Test
    fun ignoresVpnAndReportsNoPhysicalNetworkWhenOnlyVpnIsPresent() {
        assertEquals(
            PhysicalNetworkType.NONE,
            selectPhysicalNetworkType(
                listOf(
                    PhysicalNetworkCandidate(
                        PhysicalNetworkType.OTHER,
                        hasInternet = true,
                        validated = true,
                        isVpn = true,
                    ),
                ),
            ),
        )
    }

    @Test
    fun firstObservationIsABaselineAndOnlyRealTransportChangesAreReported() {
        val tracker = PhysicalNetworkTypeTracker()
        assertNull(tracker.update(listOf(PhysicalNetworkCandidate(PhysicalNetworkType.WIFI, true, true))))
        assertNull(
            tracker.update(
                listOf(
                    PhysicalNetworkCandidate(PhysicalNetworkType.WIFI, true, true),
                    PhysicalNetworkCandidate(
                        PhysicalNetworkType.OTHER,
                        hasInternet = true,
                        validated = true,
                        isVpn = true,
                    ),
                ),
            ),
        )
        assertEquals(
            PhysicalNetworkTypeChange(PhysicalNetworkType.WIFI, PhysicalNetworkType.CELLULAR),
            tracker.update(listOf(PhysicalNetworkCandidate(PhysicalNetworkType.CELLULAR, true, true))),
        )
    }

    @Test
    fun noNetworkIsAStableBaselineUntilPhysicalConnectivityAppears() {
        val tracker = PhysicalNetworkTypeTracker()
        assertNull(tracker.update(emptyList()))
        assertEquals(
            PhysicalNetworkTypeChange(PhysicalNetworkType.NONE, PhysicalNetworkType.WIFI),
            tracker.update(listOf(PhysicalNetworkCandidate(PhysicalNetworkType.WIFI, true, true))),
        )
    }

    @Test
    fun quickResponseRequiresAnEnabledRunningAndSettledSession() {
        assertEquals(
            true,
            shouldDispatchQuickResponse(
                enabled = true,
                serviceRunning = true,
                runningForMillis = QUICK_RESPONSE_STARTUP_GRACE_MS,
                observedType = PhysicalNetworkType.CELLULAR,
                expectedType = PhysicalNetworkType.CELLULAR,
            ),
        )
        assertEquals(
            false,
            shouldDispatchQuickResponse(
                enabled = true,
                serviceRunning = true,
                runningForMillis = QUICK_RESPONSE_STARTUP_GRACE_MS - 1,
                observedType = PhysicalNetworkType.CELLULAR,
                expectedType = PhysicalNetworkType.CELLULAR,
            ),
        )
        assertEquals(
            false,
            shouldDispatchQuickResponse(
                enabled = false,
                serviceRunning = true,
                runningForMillis = QUICK_RESPONSE_STARTUP_GRACE_MS,
                observedType = PhysicalNetworkType.CELLULAR,
                expectedType = PhysicalNetworkType.CELLULAR,
            ),
        )
        assertEquals(
            false,
            shouldDispatchQuickResponse(
                enabled = true,
                serviceRunning = false,
                runningForMillis = QUICK_RESPONSE_STARTUP_GRACE_MS,
                observedType = PhysicalNetworkType.CELLULAR,
                expectedType = PhysicalNetworkType.CELLULAR,
            ),
        )
        assertEquals(
            false,
            shouldDispatchQuickResponse(
                enabled = true,
                serviceRunning = true,
                runningForMillis = QUICK_RESPONSE_STARTUP_GRACE_MS,
                observedType = PhysicalNetworkType.WIFI,
                expectedType = PhysicalNetworkType.CELLULAR,
            ),
        )
    }
}

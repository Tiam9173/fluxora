package io.fluxora.app

import android.app.Application
import org.junit.Assert.*
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34], manifest = Config.NONE, application = Application::class)
class SwitchCardSnapshotTest {
    @Test
    fun consumesConfigurationOrderInsteadOfObjectKeyOrder() {
        val snapshot = SwitchCardSnapshot("""{
          "mode":"rule", "groupNames":["Z main","A auto"],
          "proxies":{
            "A auto":{"all":["node"]}, "GLOBAL":{"all":["Z main","A auto"]},
            "Z main":{"all":["node"]}, "node":{"type":"VLESS"}
          }
        }""")
        assertEquals(listOf("Z main", "A auto"), snapshot.groupNames)
        assertEquals("node", snapshot.proxies.getJSONObject("Z main").getJSONArray("all").getString(0))
    }

    @Test
    fun directSnapshotHasNoSwitchableGroupsButKeepsProxyMetadata() {
        val snapshot = SwitchCardSnapshot("""{
          "mode":"direct", "groupNames":[], "proxies":{"GLOBAL":{"all":["node"]}}
        }""")
        assertEquals("direct", snapshot.mode)
        assertTrue(snapshot.groupNames.isEmpty())
        assertTrue(snapshot.proxies.has("GLOBAL"))
    }

    @Test(expected = IllegalArgumentException::class)
    fun unknownModeDoesNotOfferIneffectiveNodeSelections() {
        SwitchCardSnapshot("""{"mode":"", "groupNames":["GLOBAL"], "proxies":{}}""")
    }
}

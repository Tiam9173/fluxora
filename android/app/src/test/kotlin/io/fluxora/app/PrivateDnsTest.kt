package io.fluxora.app

import android.app.Application
import android.content.Context
import android.net.ConnectivityManager
import android.net.LinkProperties
import android.net.Network
import android.net.NetworkCapabilities
import android.net.VpnService
import android.os.ParcelFileDescriptor
import io.fluxora.app.models.AccessControl
import io.fluxora.app.models.AccessControlMode
import io.fluxora.app.models.VpnOptions
import io.fluxora.app.plugins.VpnPlugin
import io.fluxora.app.services.FluxoraVpnService
import kotlinx.coroutines.runBlocking
import org.junit.Assert.*
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Robolectric
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config
import org.robolectric.annotation.Implementation
import org.robolectric.annotation.Implements
import org.robolectric.annotation.RealObject
import org.robolectric.util.ReflectionHelpers
import java.net.InetAddress

/** Public Android network APIs only; no Core JNI or real VPN is started. */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34], manifest = Config.NONE, application = Application::class,
    shadows = [DnsBuilderShadow::class])
class PrivateDnsTest {
    private lateinit var cm: ConnectivityManager

    @Before
    fun setUp() {
        val app = FluxoraApplication()
        ReflectionHelpers.callInstanceMethod<Unit>(app, "attachBaseContext",
            ReflectionHelpers.ClassParameter.from(Context::class.java, RuntimeEnvironment.getApplication()))
        ReflectionHelpers.setStaticField(FluxoraApplication::class.java, "instance", app)
        cm = RuntimeEnvironment.getApplication().getSystemService(ConnectivityManager::class.java)
        shadowOf(cm).clearAllNetworks()
        shadowOf(cm).setActiveNetworkInfo(null)
        VpnPlugin.networks.clear()
        ReflectionHelpers.getStaticField<MutableMap<Network, List<String>>>(VpnPlugin::class.java, "networkDnsMap").clear()
        ReflectionHelpers.getStaticField<MutableMap<Network, String>>(VpnPlugin::class.java, "networkPrivateDnsMap").clear()
    }

    private fun addNetwork(id: Int, transport: Int, dns: String, host: String? = null, validated: Boolean = true): Network {
        val network = ReflectionHelpers.callConstructor(Network::class.java,
            ReflectionHelpers.ClassParameter.from(Int::class.javaPrimitiveType!!, id))
        val capabilities = NetworkCapabilities().apply {
            fun change(method: String, value: Int) {
                ReflectionHelpers.callInstanceMethod<NetworkCapabilities>(this, method,
                    ReflectionHelpers.ClassParameter.from(Int::class.javaPrimitiveType!!, value))
            }
            change("addTransportType", transport)
            change("addCapability", NetworkCapabilities.NET_CAPABILITY_INTERNET)
            change(if (transport != NetworkCapabilities.TRANSPORT_VPN) "addCapability" else "removeCapability",
                NetworkCapabilities.NET_CAPABILITY_NOT_VPN)
            if (validated) change("addCapability", NetworkCapabilities.NET_CAPABILITY_VALIDATED)
        }
        val properties = LinkProperties().apply {
            ReflectionHelpers.callInstanceMethod<Unit>(this, "setDnsServers",
                ReflectionHelpers.ClassParameter.from(Collection::class.java, listOf(InetAddress.getByName(dns))))
            // Test setup writes Android's field through the SDK shadow; production
            // reads only the public getters and never modifies system settings.
            ReflectionHelpers.callInstanceMethod<Unit>(this, "setPrivateDnsServerName",
                ReflectionHelpers.ClassParameter.from(String::class.java, host))
        }
        shadowOf(cm).setNetworkCapabilities(network, capabilities)
        shadowOf(cm).setLinkProperties(network, properties)
        VpnPlugin.networks.add(network)
        return network
    }

    @Test
    fun bootstrapUsesOnePhysicalNetworkRatherThanRacingAllNetworks() {
        val wifi = addNetwork(101, NetworkCapabilities.TRANSPORT_WIFI, "192.0.2.53")
        val cellular = addNetwork(102, NetworkCapabilities.TRANSPORT_CELLULAR, "198.51.100.53")
        val map = ReflectionHelpers.getStaticField<MutableMap<Network, List<String>>>(VpnPlugin::class.java, "networkDnsMap")
        map[wifi] = listOf("192.0.2.53:53")
        map[cellular] = listOf("198.51.100.53:53")
        assertEquals("192.0.2.53:53", VpnPlugin.getCurrentDns())
    }

    @Test
    fun validationFailureDoesNotTurnStrictPrivateDnsOff() {
        addNetwork(101, NetworkCapabilities.TRANSPORT_WIFI, "192.0.2.53", "private.example", validated = false)
        assertEquals("private.example", VpnPlugin.getPrivateDnsServerName())
    }

    @Test
    fun vpnStubIsNeverAProviderOrBootstrapSource() {
        val network = addNetwork(201, NetworkCapabilities.TRANSPORT_VPN, "172.19.100.2", "wrong.example")
        assertNull(VpnPlugin.getPrivateDnsServerName())
        assertEquals("", VpnPlugin.getCurrentDns())
        VpnPlugin.networks.remove(network)
    }

    @Test
    fun providerChangeAndAutomaticModeAreReadWithoutAnOldCache() {
        addNetwork(101, NetworkCapabilities.TRANSPORT_WIFI, "192.0.2.53", "first.example")
        assertEquals("first.example", VpnPlugin.getPrivateDnsServerName())
        addNetwork(101, NetworkCapabilities.TRANSPORT_WIFI, "192.0.2.53", "next.example")
        assertEquals("next.example", VpnPlugin.getPrivateDnsServerName())
        addNetwork(101, NetworkCapabilities.TRANSPORT_WIFI, "192.0.2.53")
        assertEquals("", VpnPlugin.getPrivateDnsServerName())
    }

    @Test
    fun bothCallbacksAreRegisteredOnceAndReleased() {
        repeat(2) { ReflectionHelpers.callInstanceMethod<Unit>(VpnPlugin, "registerNetworkCallback") }
        assertEquals(2, shadowOf(cm).networkCallbacks.size)
        ReflectionHelpers.callInstanceMethod<Unit>(VpnPlugin, "unRegisterNetworkCallback")
        assertTrue(shadowOf(cm).networkCallbacks.isEmpty())
    }

    @Test
    fun rejectedDnsNeverEstablishesVpnWithInheritedDns() = runBlocking {
        val vpn = Robolectric.buildService(FluxoraVpnService::class.java).get()
        val options = VpnOptions(true, 7890,
            AccessControl(false, AccessControlMode.rejectSelected, emptyList(), emptyList()),
            false, false, emptyList(), emptyList(), "config", "172.19.0.1/30", "", "")
        DnsBuilderShadow.establishes = 0
        assertEquals(-1, vpn.start(options))
        assertEquals(-1, vpn.start(options.copy(dnsServerAddress = "0.0.0.0")))
        assertEquals(0, DnsBuilderShadow.establishes)
    }
}

@Implements(VpnService.Builder::class)
class DnsBuilderShadow {
    @RealObject private lateinit var builder: VpnService.Builder
    companion object { var establishes = 0 }
    // The JVM lacks Android's InetAddress.parseNumericAddress. Use the public
    // InetAddress overloads so Android's real route/DNS validation still runs.
    @Implementation fun addRoute(address: String, prefixLength: Int): VpnService.Builder =
        builder.addRoute(InetAddress.getByName(address), prefixLength)
    @Implementation fun addDnsServer(address: String): VpnService.Builder =
        builder.addDnsServer(InetAddress.getByName(address))
    @Implementation fun establish(): ParcelFileDescriptor? { establishes++; return null }
}

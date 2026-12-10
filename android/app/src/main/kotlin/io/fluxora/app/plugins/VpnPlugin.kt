package io.fluxora.app.plugins

import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.ServiceConnection
import android.net.ConnectivityManager
import android.net.LinkProperties
import android.net.Network
import android.net.NetworkCapabilities
import android.net.NetworkRequest
import android.os.Build
import android.os.IBinder
import android.os.ParcelFileDescriptor
import android.os.SystemClock
import android.widget.Toast
import androidx.core.content.getSystemService
import io.fluxora.app.FluxoraApplication
import io.fluxora.app.AppLocale
import io.fluxora.app.R
import io.fluxora.app.GlobalState
import io.fluxora.app.QuickControlActivity
import io.fluxora.app.QuickControlEntryActivity
import io.fluxora.app.extensions.getApplicationIntent
import io.fluxora.app.SessionLifecycle
import io.fluxora.app.NotificationDetails
import io.fluxora.app.RunState
import io.fluxora.core.Core
import io.fluxora.app.extensions.awaitResult
import io.fluxora.app.extensions.asSocketAddressText
import io.fluxora.app.extensions.resolveUnderlyingDns
import java.net.Inet4Address
import io.fluxora.app.models.StartForegroundParams
import io.fluxora.app.models.VpnOptions
import io.fluxora.app.modules.SuspendModule
import io.fluxora.app.services.BaseServiceInterface
import io.fluxora.app.services.FluxoraService
import io.fluxora.app.services.FluxoraVpnService
import com.google.gson.Gson
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.Deferred
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.async
import java.util.Collections
import kotlinx.coroutines.delay
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeoutOrNull
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import java.util.concurrent.atomic.AtomicLong
import java.net.InetSocketAddress
import java.util.concurrent.CopyOnWriteArrayList
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.atomic.AtomicBoolean
import kotlin.concurrent.withLock

data object VpnPlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    @Volatile
    private var fluxoraService: BaseServiceInterface? = null
    @Volatile
    private var options: VpnOptions? = null

    @Volatile
    private var isBind = false
    private val isBinding = AtomicBoolean(false)
    private var startRequested = false
    private var startInProgress = false

    private var job = SupervisorJob()
    private var scope = CoroutineScope(Dispatchers.Default + job as kotlin.coroutines.CoroutineContext)
    private var lastStartForegroundParams: StartForegroundParams? = null
    private val uidPageNameMap = ConcurrentHashMap<Int, String>()
    private var suspendModule: SuspendModule? = null

    @Volatile
    private var quickResponseEnabled = false
    private var quickResponseJob: Job? = null
    @Volatile
    private var tunnelStartedAtElapsedRealtime = 0L
    private val physicalNetworkTypeTracker = PhysicalNetworkTypeTracker()
    private val notificationRefreshMutex = Mutex()
    private val tunnelLifecycleMutex = Mutex()
    private var stopTask: Deferred<Unit>? = null
    private val notificationGeneration = AtomicLong()
    private var lastDns = ""

    val networks: MutableSet<Network> = Collections.newSetFromMap(ConcurrentHashMap())

    private val connectivity by lazy {
        FluxoraApplication.getAppContext().getSystemService<ConnectivityManager>()
    }

    private var bindTimeoutJob: Job? = null
    private val attachedMessengers = Collections.newSetFromMap(ConcurrentHashMap<BinaryMessenger, Boolean>())
    private val channelMap = ConcurrentHashMap<BinaryMessenger, MethodChannel>()
    private val activeChannels = CopyOnWriteArrayList<MethodChannel>()
    private val networkCallbackRegistered = AtomicBoolean(false)

    private val connection = object : ServiceConnection {
        override fun onServiceConnected(className: ComponentName, service: IBinder) {
            bindTimeoutJob?.cancel()
            bindTimeoutJob = null
            isBind = true
            isBinding.set(false)
            fluxoraService = when (service) {
                is FluxoraVpnService.LocalBinder -> service.getService()
                is FluxoraService.LocalBinder -> service.getService()
                else -> throw Exception("invalid binder")
            }
            if (options == null) {
                handleStop(force = true)
                return
            }
            handleStartService()
        }

        override fun onServiceDisconnected(arg: ComponentName) {
            // Android still owns the binding registration until unbindService.
            isBinding.set(false)
            fluxoraService = null
            if (options != null) {
                android.util.Log.w("VpnPlugin", "Service unexpectedly disconnected, stopping session")
                reportStartFailure()
            }
        }
    }

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        val isFirstAttach = attachedMessengers.isEmpty()
        attachedMessengers.add(flutterPluginBinding.binaryMessenger)

        if (job.isCancelled) {
            job = SupervisorJob()
            scope = CoroutineScope(Dispatchers.Default + job as kotlin.coroutines.CoroutineContext)
        }

        val channel = MethodChannel(flutterPluginBinding.binaryMessenger, "vpn")
        channel.setMethodCallHandler(this)
        channelMap[flutterPluginBinding.binaryMessenger] = channel
        activeChannels.add(channel)

        if (isFirstAttach) {
            scope.launch { registerNetworkCallback() }
        }

        scope.launch {
            var dns = when {
                lastDns.isNotBlank() -> lastDns
                else -> getCurrentDns()
            }
            if (dns.isBlank()) {
                delay(1000)
                dns = getCurrentDns()
                if (dns.isNotBlank()) lastDns = dns
            }
            withContext(Dispatchers.Main) {
                runCatching {
                    channel.invokeMethod("dnsChanged", dns)
                }
            }
        }

        if (GlobalState.currentRunState == RunState.START && fluxoraService == null) {
            android.util.Log.d("VpnPlugin", "VPN is running but service connection lost, rebinding...")
            options?.let { bindService() }
        }
    }

    override fun onDetachedFromEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        attachedMessengers.remove(flutterPluginBinding.binaryMessenger)
        channelMap.remove(flutterPluginBinding.binaryMessenger)?.let { channel ->
            channel.setMethodCallHandler(null)
            activeChannels.remove(channel)
        }

        if (attachedMessengers.isEmpty()) {
            unRegisterNetworkCallback()
            job.cancel()
        }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "setTileLongPressQuickControl" -> {
                val enabled = call.arguments as? Boolean
                    ?: return result.error("invalid-argument", "Expected a boolean", null)
                runCatching {
                    val prefs = (GlobalState.currentActivity?.applicationContext
                        ?: FluxoraApplication.getAppContext())
                        .getSharedPreferences(
                            QuickControlEntryActivity.PREFERENCES,
                            Context.MODE_PRIVATE,
                        )
                    val key = QuickControlEntryActivity.OPEN_CONTROL_ON_LONG_PRESS
                    val previous = prefs.getBoolean(key, true)
                    if (previous == enabled) true else {
                        val saved = prefs.edit().putBoolean(key, enabled).commit()
                        // SharedPreferences publishes in memory even if disk I/O
                        // fails. Keep that failed value from directing the tile.
                        if (!saved) prefs.edit().putBoolean(key, previous).commit()
                        saved
                    }
                }.fold(
                    onSuccess = result::success,
                    onFailure = { result.error("preference-write-failed", it.message, null) },
                )
            }

            "openApplication" -> {
                val activity = GlobalState.currentActivity as? QuickControlActivity
                if (activity == null || activity.isFinishing || activity.isDestroyed) {
                    result.success(false)
                    return
                }
                runCatching {
                    activity.startActivity(activity.getApplicationIntent())
                }.fold(
                    onSuccess = { result.success(true) },
                    onFailure = {
                        result.error("activity-launch-failed", it.message, null)
                    },
                )
            }

            "start" -> {
                try {
                    val data = call.argument<String>("data")
                    if (data == null) {
                        result.error("INVALID_ARGUMENT", "data parameter is required", null)
                        return
                    }
                    val vpnOptions = Gson().fromJson(data, VpnOptions::class.java)
                    result.success(handleStart(vpnOptions))
                } catch (e: Exception) {
                    android.util.Log.e("VpnPlugin", "Failed to start VPN: ${e.message}")
                    result.error("PARSE_ERROR", "Failed to parse VpnOptions: ${e.message}", null)
                }
            }

            "stop" -> {
                SessionLifecycle.explicitStop("dart_disconnect")
                completeStop(handleStop(), result)
            }

            "getLocalIpAddresses" -> {
                result.success(getLocalIpAddresses())
            }

            "getLocalGateways" -> {
                result.success(getLocalGateways())
            }

            "getCurrentDns" -> {
                result.success(getCurrentDns())
            }

            "setSmartStopped" -> {
                val value = call.argument<Boolean>("value") ?: false
                GlobalState.isSmartStopped = value
                io.fluxora.app.services.FluxoraTileService.refreshActive()
                result.success(true)
            }

            "isSmartStopped" -> {
                result.success(GlobalState.isSmartStopped)
            }

            "smartStop" -> {
                completeStop(handleSmartStop(), result)
            }

            "smartResume" -> {
                val data = call.argument<String>("data")
                result.success(handleSmartResume(Gson().fromJson(data, VpnOptions::class.java)))
            }
            
            "setQuickResponse" -> {
                setQuickResponse(call.argument<Boolean>("enabled") ?: false)
                result.success(true)
            }

            "updateNotificationSpeed" -> {
                updateNotificationSpeed(call.argument<String>("speedInfo").orEmpty())
                result.success(null)
            }

            "setNotificationDetails" -> {
                val details = NotificationDetails(
                    call.argument<String>("profileName").orEmpty(),
                    call.argument<String>("nodeName").orEmpty(),
                    call.argument<Boolean>("showProfile") ?: true,
                    call.argument<Boolean>("showNode") ?: false,
                    call.argument<Boolean>("showSpeed") ?: true
                )
                val previous = GlobalState.notificationDetails
                val initial = call.argument<Boolean>("initial") == true
                if ((!initial || previous == null) && details != previous) {
                    GlobalState.notificationDetails = details
                    refreshForegroundNotification()
                }
                result.success(null)
            }

            "getNotificationSpeedEnabled" -> {
                result.success(GlobalState.isSpeedNotificationEnabled && !GlobalState.isSmartStopped)
            }

            "flashNotification" -> {
                val service = fluxoraService as? FluxoraVpnService
                scope.launch { service?.flashNotification() }
                result.success(true)
            }

            "closeCardActivity" -> {
                val activity = GlobalState.currentActivity as? QuickControlActivity
                activity?.finish()
                result.success(activity != null)
            }

            "isCardOnlyLaunch" -> {
                // This is host state, not a one-shot intent. Cold initialization
                // and resume may both read it; neither may consume the mode.
                result.success(GlobalState.currentActivity is QuickControlActivity)
            }

            "consumePendingNotificationAction" -> {
                val pending = GlobalState.pendingNotificationAction
                GlobalState.pendingNotificationAction = null
                result.success(pending)
            }

            "setNotificationLabels" -> {
                // Compatibility with older Dart callers. Native resources use
                // the persisted selection, including during a cold service start.
                result.success(true)
            }
        "status" -> {
                result.success(getStatus())
            }

            else -> {
                result.notImplemented()
            }
        }
    }
    
    /// Notification action forwarders.
    ///
    /// The notification's switch/reset/speed-test buttons land in the service's
    /// onStartCommand, which forwards them here; they operate on config and
    /// connection state, which only exists on the Dart side.
    fun requestNotificationStop() = invokeDart("notificationStop")

    fun requestNotificationSwitch() = invokeDart("notificationSwitch")

    fun requestNotificationReset() = invokeDart("notificationReset")

    fun requestNotificationSpeedTest() = invokeDart("notificationSpeedTest")

    /// Returns false when there is no Dart side to hand the action to, so the
    /// caller can fall back to doing it natively instead of dropping it.
    private fun invokeDart(method: String): Boolean {
        val channel = activeChannels.firstOrNull() ?: return false
        scope.launch(Dispatchers.Main) {
            runCatching { channel.invokeMethod(method, null) }
                .onFailure { android.util.Log.e("VpnPlugin", "$method: invoke failed: ${it.message}") }
        }
        return true
    }

    fun setQuickResponse(enabled: Boolean) {
        quickResponseEnabled = enabled
        if (!enabled) {
            quickResponseJob?.cancel()
            quickResponseJob = null
        }
    }

    private fun getActivePhysicalNetworks(): Set<Network> {
        val current = networks
        if (current.isNotEmpty()) return current

        val cm = connectivity ?: return emptySet()
        val isPhysical: (Network) -> Boolean = { net ->
            cm.getNetworkCapabilities(net)?.hasTransport(NetworkCapabilities.TRANSPORT_VPN) == false
        }

        val available = cm.allNetworks.filter(isPhysical).toSet()
        if (available.isNotEmpty()) return available

        return cm.activeNetwork?.takeIf(isPhysical)?.let { setOf(it) } ?: emptySet()
    }

    fun getLocalIpAddresses(): List<String> = runCatching {
        getActivePhysicalNetworks().flatMap { network ->
            connectivity?.getLinkProperties(network)
                ?.linkAddresses
                ?.mapNotNull { it.address }
                ?.filter { !it.isLoopbackAddress && it.hostAddress?.contains(":") == false }
                ?.mapNotNull { it.hostAddress }
                ?: emptyList()
        }
    }.getOrElse {
        android.util.Log.e("VpnPlugin", "getLocalIpAddresses error: ${it.message}")
        emptyList()
    }

    fun getLocalGateways(): List<String> = runCatching {
        getActivePhysicalNetworks().flatMap { network ->
            connectivity?.getLinkProperties(network)
                ?.routes
                ?.filter { it.isDefaultRoute() }
                ?.mapNotNull { it.gateway }
                ?.filter {
                    !it.isLoopbackAddress && !it.isAnyLocalAddress &&
                        it.hostAddress?.contains(":") == false
                }
                ?.mapNotNull { it.hostAddress }
                ?: emptyList()
        }
    }.getOrElse {
        android.util.Log.e("VpnPlugin", "getLocalGateways error: ${it.message}")
        emptyList()
    }

    private val physicalTransports = listOf(
        NetworkCapabilities.TRANSPORT_ETHERNET to "Ethernet",
        NetworkCapabilities.TRANSPORT_WIFI to "Wi-Fi",
        NetworkCapabilities.TRANSPORT_CELLULAR to "Cellular",
    )

    /// The network the LAN detail reports on: the active one when it is physical,
    /// otherwise the best-scoring physical network. Mirrors the desktop path,
    /// which picks the first non-virtual default route.
    private fun getDefaultPhysicalNetwork(): Network? {
        val cm = connectivity ?: return null
        val active = cm.activeNetwork
        val activeCaps = active?.let { cm.getNetworkCapabilities(it) }
        if (active != null && activeCaps?.hasCapability(NetworkCapabilities.NET_CAPABILITY_NOT_VPN) == true &&
            activeCaps.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
        ) {
            return active
        }
        return getActivePhysicalNetworks().filter { network ->
            val caps = cm.getNetworkCapabilities(network)
            caps?.hasCapability(NetworkCapabilities.NET_CAPABILITY_NOT_VPN) == true &&
                caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
        }.maxByOrNull { network ->
            val caps = cm.getNetworkCapabilities(network) ?: return@maxByOrNull -1
            val index = physicalTransports.indexOfFirst { caps.hasTransport(it.first) }
            var score = if (index < 0) 0 else physicalTransports.size - index
            if (caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED)) score += 4
            if (index >= 0 && activeCaps?.hasTransport(physicalTransports[index].first) == true) score += 8
            score
        }
    }

    /// item 6 — the LAN detail behind the "intranet IP" card. `NetworkInterface.list`
    /// and `connectivity_plus` expose neither a gateway nor the resolvers on
    /// Android, so this goes through `LinkProperties` instead.
    ///
    /// Every field defaults to empty, so a failure yields an empty report rather
    /// than throwing — the UI renders "-" and never invents a value.
    fun getNetworkInfo(): Map<String, Any> = runCatching {
        val cm = connectivity
        val network = getDefaultPhysicalNetwork()
        val caps = network?.let { cm?.getNetworkCapabilities(it) }
        val link = network?.let { cm?.getLinkProperties(it) }
        val addresses = link?.linkAddresses
            ?.map { it.address }
            ?.filter { !it.isLoopbackAddress && !it.isLinkLocalAddress }
            .orEmpty()
        val gateway = link?.routes
            ?.filter { it.isDefaultRoute() }
            ?.mapNotNull { it.gateway }
            ?.firstOrNull { it is Inet4Address && !it.isAnyLocalAddress }
        mapOf(
            "type" to (physicalTransports.firstOrNull { caps?.hasTransport(it.first) == true }?.second ?: ""),
            "interfaceName" to (link?.interfaceName ?: ""),
            "ip" to ((addresses.firstOrNull { it is Inet4Address } ?: addresses.firstOrNull())?.hostAddress ?: ""),
            "gateway" to (gateway?.hostAddress ?: ""),
            "dns" to link?.dnsServers?.mapNotNull { it.hostAddress }.orEmpty(),
        )
    }.getOrElse {
        android.util.Log.e("VpnPlugin", "getNetworkInfo error: ${it.message}")
        emptyMap()
    }

    fun getPrivateDnsServerName(): String? = runCatching {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.P) return@runCatching ""
        val cm = connectivity ?: return@runCatching null
        val network = getDefaultPhysicalNetwork() ?: return@runCatching null
        val link = cm.getLinkProperties(network) ?: return@runCatching null
        // Strict-mode hostname remains configured while DoT validation retries.
        // Treating that transient failure as "off" causes config reload loops.
        link.privateDnsServerName?.trim().orEmpty()
    }.getOrNull()

    fun handleStart(options: VpnOptions): Boolean {
        GlobalState.runLock.withLock {
            if (GlobalState.isCurrentlyStopping()) return false
            if (getStatus() || startRequested || startInProgress || isBinding.get()) return true
            SessionLifecycle.explicitStart()
            GlobalState.isSmartStopped = false
            quickResponseJob?.cancel()
            quickResponseJob = null
            tunnelStartedAtElapsedRealtime = 0L
            startRequested = true
            if (options.enable != this.options?.enable) fluxoraService = null
            this.options = options
            GlobalState.updateRunState(RunState.PENDING)
        }
        onUpdateNetwork()
        when (options.enable) {
            true -> handleStartVpn(options)
            false -> handleStartService()
        }
        return true
    }

    private fun handleStartVpn(requestedOptions: VpnOptions) {
        val appPlugin = GlobalState.getCurrentAppPlugin()
        if (appPlugin == null) {
            val granted = runCatching {
                android.net.VpnService.prepare(FluxoraApplication.getAppContext()) == null
            }.getOrDefault(false)
            if (granted) handleStartService() else reportStartFailure()
            return
        }
        appPlugin.requestVpnPermission { granted ->
            if (options !== requestedOptions) return@requestVpnPermission
            if (granted) handleStartService() else reportStartFailure()
        }
    }

    private fun reportStartFailure() {
        handleStop(force = true)
        ServicePlugin.notifyVpnStartFailed()
    }

    fun requestGc() {
        invokeDart("gc")
    }

    fun onUpdateNetwork() {
        val dns = getCurrentDns()
        if (dns == lastDns) return
        lastDns = dns
        invokeDart("dnsChanged", dns)
    }

    fun notifyScreenStateChanged(isOn: Boolean) {
        invokeDart("screenStateChanged", isOn)
    }

    fun getCurrentDns(): String {
        // Use the same physical network as Private DNS detection. Racing DNS
        // from every available Wi-Fi/cellular network mixes split-DNS domains
        // and may bootstrap the provider through an unrelated network.
        return runCatching {
            val network = getDefaultPhysicalNetwork() ?: return@runCatching ""
            val servers = networkDnsMap[network]
                ?: connectivity?.resolveUnderlyingDns(network).orEmpty()
            servers.filter { it.isNotBlank() }.distinct().joinToString(",")
        }.getOrElse { "" }
    }

    private val networkDnsMap = ConcurrentHashMap<Network, List<String>>()
    private val networkPrivateDnsMap = ConcurrentHashMap<Network, String>()

    private val callback = object : ConnectivityManager.NetworkCallback() {
        override fun onAvailable(network: Network) {
            networks.add(network)
            onUpdateNetwork()
            handleNetworkChange()
            ServicePlugin.notifyNetworkChanged()
            invokeDart("networkChanged")
        }

        override fun onLost(network: Network) {
            networks.remove(network)
            networkDnsMap.remove(network)
            networkPrivateDnsMap.remove(network)
            onUpdateNetwork()
            handleNetworkChange()
            ServicePlugin.notifyNetworkChanged()
            invokeDart("networkChanged")
        }

        override fun onCapabilitiesChanged(network: Network, capabilities: NetworkCapabilities) {
            if (!capabilities.hasCapability(NetworkCapabilities.NET_CAPABILITY_NOT_VPN) ||
                !capabilities.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
            ) {
                return
            }
            networks.add(network)
            onUpdateNetwork()
            handleNetworkChange()
        }

        override fun onLinkPropertiesChanged(network: Network, linkProperties: LinkProperties) {
            val dnsList = linkProperties.dnsServers.map { it.asSocketAddressText(53) }
            networkDnsMap[network] = dnsList
            onUpdateNetwork()
            val privateDnsServerName = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P)
                linkProperties.privateDnsServerName?.trim().orEmpty() else ""
            val previous = networkPrivateDnsMap.put(network, privateDnsServerName)
            // The first readable link also resolves a previous unknown state,
            // including automatic/off after a failed onAvailable read.
            if (previous != privateDnsServerName) {
                ServicePlugin.notifyNetworkChanged()
                invokeDart("networkChanged")
            }
        }
    }

    private val request = NetworkRequest.Builder().apply {
        addCapability(NetworkCapabilities.NET_CAPABILITY_NOT_VPN)
        addCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
        addCapability(NetworkCapabilities.NET_CAPABILITY_NOT_RESTRICTED)
    }.build()

    // Switching the default does not necessarily change either link's DNS or
    // transport type. Read only physical links when Android reports our VPN.
    private val defaultNetworkCallback = object : ConnectivityManager.NetworkCallback() {
        override fun onAvailable(network: Network) = refreshDefaultNetwork()
        override fun onLost(network: Network) = refreshDefaultNetwork()
        override fun onCapabilitiesChanged(network: Network, capabilities: NetworkCapabilities) = refreshDefaultNetwork()
    }

    private fun refreshDefaultNetwork() {
        onUpdateNetwork()
        ServicePlugin.notifyNetworkChanged()
        invokeDart("networkChanged")
    }

    private fun registerNetworkCallback() {
        if (!networkCallbackRegistered.compareAndSet(false, true)) return
        runCatching {
            networks.clear()
            physicalNetworkTypeTracker.reset()
            physicalNetworkTypeTracker.update(readPhysicalNetworkCandidates())
            connectivity?.registerNetworkCallback(request, callback)
            connectivity?.registerDefaultNetworkCallback(defaultNetworkCallback)
        }.onFailure {
            runCatching { connectivity?.unregisterNetworkCallback(callback) }
            runCatching { connectivity?.unregisterNetworkCallback(defaultNetworkCallback) }
            networkCallbackRegistered.set(false)
            physicalNetworkTypeTracker.reset()
            android.util.Log.e("VpnPlugin", "Failed to register network callback: ${it.message}")
        }
    }

    private fun unRegisterNetworkCallback() {
        if (!networkCallbackRegistered.compareAndSet(true, false)) return
        runCatching {
            connectivity?.unregisterNetworkCallback(callback)
        }.onFailure {
            android.util.Log.e("VpnPlugin", "Failed to unregister network callback: ${it.message}")
        }.also {
            runCatching { connectivity?.unregisterNetworkCallback(defaultNetworkCallback) }
            networks.clear()
            networkDnsMap.clear()
            networkPrivateDnsMap.clear()
            physicalNetworkTypeTracker.reset()
            onUpdateNetwork()
        }
    }
    
    private fun handleNetworkChange() {
        val change = physicalNetworkTypeTracker.update(readPhysicalNetworkCandidates()) ?: return

        ServicePlugin.notifyNetworkChanged()
        invokeDart("networkChanged")
        scheduleQuickResponse(change.to)
    }

    private fun invokeDart(method: String, arguments: Any? = null) {
        if (activeChannels.isEmpty()) return
        scope.launch {
            withContext(Dispatchers.Main) {
                activeChannels.forEach { channel ->
                    runCatching { channel.invokeMethod(method, arguments) }
                        .onFailure {
                            android.util.Log.w("VpnPlugin", "invokeDart($method) failed: ${it.message}")
                        }
                }
            }
        }
    }
    
    private fun readPhysicalNetworkCandidates(): List<PhysicalNetworkCandidate> {
        val cm = connectivity ?: return emptyList()
        return cm.allNetworks.mapNotNull { network ->
            val capabilities = cm.getNetworkCapabilities(network) ?: return@mapNotNull null
            val type = when {
                capabilities.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET) ->
                    PhysicalNetworkType.ETHERNET
                capabilities.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) ->
                    PhysicalNetworkType.WIFI
                capabilities.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) ->
                    PhysicalNetworkType.CELLULAR
                else -> PhysicalNetworkType.OTHER
            }
            PhysicalNetworkCandidate(
                type = type,
                hasInternet = capabilities.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET),
                validated = capabilities.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED),
                isVpn = capabilities.hasTransport(NetworkCapabilities.TRANSPORT_VPN),
            )
        }
    }

    private fun getCurrentPhysicalNetworkType(): PhysicalNetworkType =
        selectPhysicalNetworkType(readPhysicalNetworkCandidates())

    private fun scheduleQuickResponse(expectedType: PhysicalNetworkType) {
        quickResponseJob?.cancel()
        if (!quickResponseEnabled) return

        quickResponseJob = scope.launch {
            delay(QUICK_RESPONSE_STABILIZATION_MS)
            val startedAt = tunnelStartedAtElapsedRealtime
            val runningFor = if (startedAt > 0L) {
                SystemClock.elapsedRealtime() - startedAt
            } else {
                -1L
            }
            val observedType = getCurrentPhysicalNetworkType()
            val serviceRunning = getStatus()
            if (!shouldDispatchQuickResponse(
                    enabled = quickResponseEnabled,
                    serviceRunning = serviceRunning,
                    runningForMillis = runningFor,
                    observedType = observedType,
                    expectedType = expectedType,
                )
            ) {
                android.util.Log.d(
                    "VpnPlugin",
                    "Quick Response skipped: enabled=$quickResponseEnabled running=$serviceRunning " +
                        "network=$observedType expected=$expectedType runningFor=${runningFor}ms",
                )
                return@launch
            }

            android.util.Log.d(
                "VpnPlugin",
                "Quick Response: physical network changed and stabilized at $expectedType",
            )
            ServicePlugin.notifyQuickResponse()
        }
    }

    private suspend fun startForeground() {
        val shouldUpdate = GlobalState.runLock.withLock {
            GlobalState.currentRunState == RunState.START || GlobalState.isSmartStopped
        }
        if (!shouldUpdate) return

        try {
            fluxoraService?.startForeground()
        } catch (e: Exception) {
            android.util.Log.e("VpnPlugin", "startForeground error: ${e.message}")
        }
    }

    fun refreshForegroundNotification() {
        val generation = notificationGeneration.incrementAndGet()
        scope.launch {
            notificationRefreshMutex.withLock {
                if (generation != notificationGeneration.get()) return@withLock
                startForeground()
            }
        }
    }

    private fun updateNotificationSpeed(speedInfo: String) {
        if (!GlobalState.isSpeedNotificationEnabled) return
        scope.launch(Dispatchers.Main.immediate) {
            runCatching {
                fluxoraService?.updateNotificationSpeed(speedInfo)
            }.onFailure {
                android.util.Log.e("VpnPlugin", "updateNotificationSpeed error: ${it.message}")
            }
        }
    }

    fun setHighPriorityNotification(enabled: Boolean) {
        GlobalState.isNotificationHighPriority = enabled
        if (GlobalState.currentRunState == RunState.START) {
            scope.launch {
                startForeground()
            }
        }
    }

    fun getStatus(): Boolean {
        return GlobalState.runLock.withLock {
            GlobalState.currentRunState == RunState.START && fluxoraService != null
        }
    }

    /// True while the bound VPN/plain service exists, even if the run state is
    /// still PENDING. Used to avoid resetting a slow start to STOP.
    fun isServiceConnected(): Boolean = fluxoraService != null

    fun onServiceDestroyed(service: BaseServiceInterface) {
        GlobalState.runLock.withLock {
            if (fluxoraService !== service || GlobalState.isCurrentlyStopping()) return
            SessionLifecycle.event("service_destroyed", "state=${GlobalState.currentRunState.name}")
            handleStop(force = true)
        }
    }

    private fun handleStartService() {
        if (GlobalState.isCurrentlyStopping()) {
            android.util.Log.w("VpnPlugin", "VPN is in stopping state, ignore start request")
            return
        }
        if (fluxoraService == null) {
            bindService()
            return
        }
        
        scope.launch {
            try {
                val currentOptions = options
                val startAllowed = GlobalState.runLock.withLock {
                    if (startInProgress || GlobalState.isCurrentlyStopping()) return@withLock false
                    if (GlobalState.currentRunState == RunState.START) {
                        android.util.Log.d("VpnPlugin", "Service already running, refreshing notification")
                        scope.launch { startForeground() }
                        return@withLock false
                    }
                    if (currentOptions == null) {
                        android.util.Log.e("VpnPlugin", "Start failed: options is null")
                        GlobalState.updateRunState(RunState.STOP)
                        return@withLock false
                    }
                    startInProgress = true
                    GlobalState.updateRunState(RunState.PENDING)
                    lastStartForegroundParams = null
                    true
                }

                if (!startAllowed || currentOptions == null) return@launch

                performStartCore(currentOptions, retry = true)
            } catch (e: Exception) {
                android.util.Log.e("VpnPlugin", "Fatal error in start flow: ${e.message}")
                reportStartFailure()
            }
        }
    }

    private suspend fun performStartCore(
        currentOptions: VpnOptions,
        retry: Boolean
    ): Boolean = tunnelLifecycleMutex.withLock tunnel@ {
        if (options !== currentOptions || GlobalState.isCurrentlyStopping()) return@tunnel false
        val service = fluxoraService ?: run {
            reportStartFailure()
            return@tunnel false
        }
        try {
            // Acquire the required foreground lifetime before establishing TUN.
            // A rejected FGS is a startup failure, never an invisible VPN.
            service.startForeground()
        } catch (error: Exception) {
            SessionLifecycle.event("foreground_rejected", error.javaClass.simpleName)
            reportStartFailure()
            return@tunnel false
        }
        if (options !== currentOptions || GlobalState.isCurrentlyStopping()) return@tunnel false
        SessionLifecycle.event("foreground_ready")
        var fd: Int? = null
        try {
            fd = service.start(currentOptions)
        } catch (e: Exception) {
            android.util.Log.e("VpnPlugin", "First start attempt failed: ${e.message}")
        }

        if (fd == null || (currentOptions.enable && fd <= 0)) {
            if (retry) {
                android.util.Log.w("VpnPlugin", "VPN establish failed, retrying...")
                delay(300)
                try {
                    if (options !== currentOptions) return@tunnel false
                    fd = service.start(currentOptions)
                } catch (e: Exception) {
                    android.util.Log.e("VpnPlugin", "Retry start failed: ${e.message}")
                }
            }
        }

        if (options !== currentOptions || GlobalState.currentRunState != RunState.PENDING) {
            fd?.takeIf { it > 0 }?.let { ParcelFileDescriptor.adoptFd(it).close() }
            return@tunnel false
        }
        val tunnelFd = fd
        // JNI can wait for native callbacks. Never hold the lock used by
        // Android's main-thread status/stop handlers while entering the core.
        val tunnelStarted = tunnelFd != null &&
            (!currentOptions.enable || tunnelFd > 0) && Core.startTun(
                fd = tunnelFd,
                protect = this@VpnPlugin::protect,
                resolverProcess = this@VpnPlugin::resolverProcess,
            )
        val started = GlobalState.runLock.withLock {
            if (!tunnelStarted || options !== currentOptions ||
                GlobalState.currentRunState != RunState.PENDING) return@withLock false

            startRequested = false
            startInProgress = false
            tunnelStartedAtElapsedRealtime = SystemClock.elapsedRealtime()
            GlobalState.updateRunState(RunState.START)
            ServicePlugin.notifyRunStateChanged(RunState.START)
            scope.launch { startForeground() }
            if (currentOptions.dozeSuspend) {
                suspendModule?.uninstall()
                suspendModule = SuspendModule(FluxoraApplication.getAppContext())
                suspendModule?.install()
            }
            true
        }
        if (!started) {
            if (tunnelStarted) Core.stopTun()
            if (options === currentOptions) reportStartFailure()
            return@tunnel false
        }
        onUpdateNetwork()
        true
    }

    private fun protect(fd: Int): Boolean {
        var retries = 0
        while (retries < 5) {
            val success = runCatching {
                (fluxoraService as? FluxoraVpnService)?.protect(fd) == true
            }.getOrDefault(false)
            
            if (success) return true
            
            retries++
            if (retries < 5) {
                Thread.sleep(60)
            }
        }
        android.util.Log.e("VpnPlugin", "protect failed for fd $fd after retries")
        return false
    }

    private fun resolverProcess(
        protocol: Int,
        source: InetSocketAddress,
        target: InetSocketAddress,
        uid: Int,
    ): String = runCatching {
        val includeTrafficIdentity = protocol < 0
        val socketProtocol = if (includeTrafficIdentity) -protocol else protocol
        val nextUid = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            connectivity?.getConnectionOwnerUid(socketProtocol, source, target) ?: -1
        } else {
            uid
        }
        if (nextUid == -1) {
            return@runCatching ""
        }
        val processName = uidPageNameMap.getOrPut(nextUid) {
            FluxoraApplication.getAppContext().packageManager?.getPackagesForUid(nextUid)
                ?.firstOrNull() ?: ""
        }
        if (!includeTrafficIdentity || Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            return@runCatching processName
        }
        // Reuse the owner lookup above. Fresh package + install metadata avoids
        // assigning a shared/reused UID to the first cached routing package.
        val identity = runCatching {
            val pm = FluxoraApplication.getAppContext().packageManager
            val names = pm.getPackagesForUid(nextUid)?.toList().orEmpty()
            if (names.size > 16) return@runCatching null
            io.fluxora.app.TrafficAppIdentity.resolve(nextUid, names.map { name ->
                @Suppress("DEPRECATION")
                val info = pm.getPackageInfo(name, 0)
                io.fluxora.app.TrafficAppIdentity.Package(name, info.firstInstallTime)
            })
        }.getOrNull()
        org.json.JSONObject().put("process", processName).apply {
            if (identity != null) {
                put("key", identity.key)
                put("name", identity.name)
                put("status", identity.status)
            }
        }.toString()
    }.getOrElse {
        android.util.Log.e("VpnPlugin", "resolverProcess error: ${it.message}")
        ""
    }

    fun handleStop(force: Boolean = false): Deferred<Unit> = GlobalState.runLock.withLock {
        GlobalState.cancelPendingStart()
        stopTask?.takeIf { !it.isCompleted }?.let { return@withLock it }
        quickResponseJob?.cancel()
        quickResponseJob = null
        tunnelStartedAtElapsedRealtime = 0L
        options = null
        startRequested = false
        startInProgress = false
        bindTimeoutJob?.cancel()
        bindTimeoutJob = null
        val wasBinding = isBinding.getAndSet(false)
        GlobalState.updateIsStopping(true)
        GlobalState.updateRunState(RunState.STOP)
        ServicePlugin.notifyRunStateChanged(RunState.STOP)
        val serviceRef = fluxoraService
        val wasBound = isBind || wasBinding
        val shouldForceStop = force || serviceRef == null
        scope.async<Unit>(Dispatchers.IO, start = CoroutineStart.LAZY) {
            try {
                tunnelLifecycleMutex.withLock {
                    suspendModule?.uninstall()
                    suspendModule = null
                    val tunnelFailure = runCatching { Core.stopTun() }.exceptionOrNull()
                    serviceRef?.stop()

                    val context = FluxoraApplication.getAppContext()
                    runCatching {
                        if (wasBound) context.unbindService(connection)
                    }.onFailure {
                        android.util.Log.e("VpnPlugin", "unbindService error: ${it.message}")
                    }
                    isBind = false
                    fluxoraService = null
                    if (shouldForceStop) {
                        context.stopService(Intent(context, FluxoraVpnService::class.java))
                        context.stopService(Intent(context, FluxoraService::class.java))
                    }
                    runCatching {
                        context.getSystemService<android.app.NotificationManager>()
                            ?.cancel(GlobalState.NOTIFICATION_ID)
                    }.onFailure {
                        android.util.Log.e("VpnPlugin", "cancel notification error: ${it.message}")
                    }
                    tunnelFailure?.let { throw it }
                }
            } finally {
                GlobalState.runLock.withLock { GlobalState.updateIsStopping(false) }
                scope.launch {
                    delay(200)
                    withContext(Dispatchers.Main) {
                        GlobalState.handleTryDestroy()
                    }
                }
            }
        }.also {
            stopTask = it
            it.start()
        }
    }

    fun completeStop(task: Deferred<Unit>, result: MethodChannel.Result) {
        scope.launch(Dispatchers.Main) {
            try {
                task.await()
                result.success(true)
            } catch (error: Exception) {
                result.error("VPN_STOP_FAILED", error.message, null)
            }
        }
    }

    fun handleSmartStop(): Deferred<Unit> = scope.async(Dispatchers.IO) {
        tunnelLifecycleMutex.withLock {
            GlobalState.runLock.withLock {
                if (GlobalState.currentRunState != RunState.START || options == null ||
                    GlobalState.isCurrentlyStopping()) return@async
                quickResponseJob?.cancel()
                quickResponseJob = null
                tunnelStartedAtElapsedRealtime = 0L
                GlobalState.updateRunState(RunState.STOP)
                GlobalState.isSmartStopped = true
            }
            suspendModule?.uninstall()
            suspendModule = null
            Core.stopTun()
            Core.suspended(true)
            scope.launch { startForeground() }
            scope.launch(Dispatchers.Main) {
                val context = FluxoraApplication.getAppContext()
                Toast.makeText(context, AppLocale.text(context, R.string.toast_suspended), Toast.LENGTH_SHORT).show()
            }
            ServicePlugin.notifyNetworkChanged()
        }
    }

    fun handleSmartResume(options: VpnOptions): Boolean {
        GlobalState.runLock.withLock {
            if (this.options == null || GlobalState.currentRunState == RunState.START ||
                startRequested || startInProgress || isBinding.get() ||
                GlobalState.isCurrentlyStopping()) return false
            GlobalState.isSmartStopped = false
            this.options = options
            GlobalState.updateRunState(RunState.PENDING)
            lastStartForegroundParams = null
            if (fluxoraService == null) {
                bindService()
                return true
            }
            startInProgress = true
        }
        scope.launch {
            try {
                Core.suspended(false)
                if (!performStartCore(options, retry = false)) return@launch
                withContext(Dispatchers.Main) {
                    val context = FluxoraApplication.getAppContext()
                    Toast.makeText(context, AppLocale.text(context, R.string.toast_connected), Toast.LENGTH_SHORT).show()
                }
                ServicePlugin.notifyNetworkChanged()
            } catch (error: Exception) {
                SessionLifecycle.event("smart_resume_failed", error.javaClass.simpleName)
                reportStartFailure()
            }
        }
        return true
    }

    private fun bindService() {
        if (!isBinding.compareAndSet(false, true)) return

        bindTimeoutJob?.cancel()
        bindTimeoutJob = scope.launch {
            delay(10_000L)
            if (isBinding.compareAndSet(true, false)) {
                android.util.Log.w("VpnPlugin", "bindService timeout (10s), resetting bind state")
                reportStartFailure()
            }
        }

        try {
            if (isBind) {
                FluxoraApplication.getAppContext().unbindService(connection)
                isBind = false
            }
            val intent = Intent(
                FluxoraApplication.getAppContext(),
                if (options?.enable == true) FluxoraVpnService::class.java else FluxoraService::class.java
            )
            val res = FluxoraApplication.getAppContext().bindService(intent, connection, Context.BIND_AUTO_CREATE)
            if (res) {
                isBind = true
            } else {
                isBinding.set(false)
                bindTimeoutJob?.cancel()
                bindTimeoutJob = null
                android.util.Log.e("VpnPlugin", "bindService returned false (rejected by system)")
                reportStartFailure()
            }
        } catch (e: Exception) {
            isBinding.set(false)
            bindTimeoutJob?.cancel()
            bindTimeoutJob = null
            android.util.Log.e("VpnPlugin", "bindService error: ${e.message}")
            reportStartFailure()
        }
    }
}

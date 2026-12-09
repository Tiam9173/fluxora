package io.fluxora.app.services

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.net.ProxyInfo
import android.net.VpnService
import android.os.Binder
import android.os.Build
import android.os.IBinder
import android.os.Parcel
import android.util.Log
import io.fluxora.app.GlobalState
import io.fluxora.app.SessionLifecycle
import io.fluxora.app.RunState
import io.fluxora.app.extensions.getIpv4RouteAddress
import io.fluxora.app.extensions.getIpv6RouteAddress
import io.fluxora.app.extensions.toCIDR
import io.fluxora.app.models.AccessControlMode
import io.fluxora.app.models.VpnOptions
import io.fluxora.app.plugins.VpnPlugin
import io.fluxora.app.R
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch

class FluxoraVpnService : VpnService(), BaseServiceInterface {
    companion object {
        private const val TAG = "FluxoraVpnService"
    }

    @Volatile
    private var isStopped = false

    private val foregroundNotification = ForegroundNotification(this) { isStopped }
    private var unlockReceiver: BroadcastReceiver? = null
    private val fairMemoryHelper = FairMemoryHelper(TAG)

    private var notificationActionReceiver: BroadcastReceiver? = null

    override fun onCreate() {
        super.onCreate()
        SessionLifecycle.event("service_created", "type=vpn")
        // Registered here rather than in the manifest: implicit broadcasts do
        // not reach manifest receivers since Android 8, so the notification
        // buttons would silently do nothing.
        notificationActionReceiver = registerNotificationActionReceiver()

        unlockReceiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context?, intent: Intent?) {
                when (intent?.action) {
                    Intent.ACTION_SCREEN_OFF -> {
                        GlobalState.getCurrentVPNPlugin()?.notifyScreenStateChanged(false)
                        return
                    }
                    Intent.ACTION_SCREEN_ON -> {
                        GlobalState.getCurrentVPNPlugin()?.notifyScreenStateChanged(true)
                    }
                }
                VpnPlugin.refreshForegroundNotification()
            }
        }
        val filter = IntentFilter().apply {
            addAction(Intent.ACTION_USER_PRESENT)
            addAction(Intent.ACTION_SCREEN_ON)
            addAction(Intent.ACTION_SCREEN_OFF)
        }
        registerReceiver(unlockReceiver, filter, if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) Context.RECEIVER_NOT_EXPORTED else 0)

        fairMemoryHelper.register(
            context = this,
            onTrim = { GlobalState.getCurrentVPNPlugin()?.requestGc() },
            onKill = { /* system will kill process; service has no extra state to save */ }
        )
    }

    override suspend fun start(options: VpnOptions): Int = with(Builder()) {
        options.ipv4Address.takeIf { it.isNotEmpty() }?.let { ipv4 ->
            val cidr = ipv4.toCIDR()
            addAddress(cidr.address, cidr.prefixLength)
            Log.d("addAddress", "address: ${cidr.address} prefixLength:${cidr.prefixLength}")
            val routes = options.getIpv4RouteAddress()
            if (routes.isNotEmpty()) {
                runCatching { routes.forEach { addRoute(it.address, it.prefixLength) } }
                    .onFailure { addRoute("0.0.0.0", 0) }
            } else {
                addRoute("0.0.0.0", 0)
            }
        } ?: addRoute("0.0.0.0", 0)

        if (options.ipv6Address.isNotEmpty()) {
            runCatching {
                val cidr = options.ipv6Address.toCIDR()
                Log.d("addAddress6", "address: ${cidr.address} prefixLength:${cidr.prefixLength}")
                addAddress(cidr.address, cidr.prefixLength)
                val routes = options.getIpv6RouteAddress()
                if (routes.isNotEmpty()) {
                    runCatching { routes.forEach { addRoute(it.address, it.prefixLength) } }
                        .onFailure { addRoute("::", 0) }
                } else {
                    addRoute("::", 0)
                }
            }.onFailure { Log.d("addAddress6", "IPv6 is not supported.") }
        }

        try {
            require(options.dnsServerAddress.isNotBlank()) { "VPN DNS is missing" }
            addDnsServer(options.dnsServerAddress)
        } catch (error: IllegalArgumentException) {
            // Establishing without the requested DNS makes Android inherit
            // another resolver while the app reports a successful DNS setup.
            Log.e(TAG, "VPN DNS configuration rejected", error)
            return -1
        }

        setMtu(options.mtu.coerceIn(1280..65535).takeIf { it > 0 } ?: 1480)

        val accessControl = options.accessControl
        if (accessControl.enable) {
            when (accessControl.mode) {
                AccessControlMode.acceptSelected -> {
                    (accessControl.acceptList + packageName).filter { it.isNotBlank() }.distinct().forEach { appPkg ->
                        runCatching { addAllowedApplication(appPkg) }
                            .onFailure { Log.e(TAG, "Failed to allow package $appPkg: ${it.message}", it) }
                    }
                }
                AccessControlMode.rejectSelected -> (accessControl.rejectList - packageName).filter { it.isNotBlank() }.distinct().forEach { appPkg ->
                    runCatching { addDisallowedApplication(appPkg) }
                        .onFailure { Log.e(TAG, "Failed to disallow package $appPkg: ${it.message}", it) }
                }
            }
        }

        setSession(getString(R.string.fluxora))
        setBlocking(false)
        if (Build.VERSION.SDK_INT >= 29) setMetered(false)
        if (options.allowBypass) allowBypass()

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q && options.systemProxy) {
            setHttpProxy(ProxyInfo.buildDirectProxy("127.0.0.1", options.port, options.bypassDomain))
        }

        val fd = runCatching { establish()?.detachFd() }.getOrElse { e ->
            Log.e(TAG, "Establish VPN exception: ${e.message}")
            null
        }
        if (fd != null && fd > 0) {
            return fd
        }
        Log.e(TAG, "Establish VPN rejected by system")
        -1
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == FluxoraService.ACTION_KEEP_ALIVE &&
            (isStopped || GlobalState.isCurrentlyStopping() ||
                (GlobalState.currentRunState == RunState.STOP && !GlobalState.isSmartStopped))) {
            stopSelf(startId)
            return START_NOT_STICKY
        }
        // Notification action buttons (stop / switch / reset / speed test).
        if (handleNotificationAction(intent)) {
            return if (intent?.action == FluxoraService.ACTION_STOP) START_NOT_STICKY else START_STICKY
        }
        if (intent == null) {
            if (!GlobalState.wasRunningBeforeRestart() || prepare(this) != null) {
                stopSelf(startId)
                return START_NOT_STICKY
            }
            GlobalState.handleStart(skipDebounce = true)
        } else if (intent.action == SERVICE_INTERFACE) {
            if (!SessionLifecycle.automaticStartAllowed() || prepare(this) != null) {
                stopSelf(startId)
                return START_NOT_STICKY
            }
            GlobalState.handleStart(skipDebounce = true)
        }
        return START_STICKY
    }
    override fun stop() {
        if (isStopped) return
        isStopped = true

        runCatching {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                stopForeground(STOP_FOREGROUND_REMOVE)
            } else {
                stopForeground(true)
            }
        }.onFailure { Log.e(TAG, "Failed to stop foreground: ${it.message}") }

        runCatching {
            getSystemService(android.app.NotificationManager::class.java)
                ?.cancel(GlobalState.NOTIFICATION_ID)
        }.onFailure { Log.e(TAG, "Failed to cancel notification: ${it.message}") }

        stopSelf()
    }

    suspend fun flashNotification() {
        runCatching { foregroundNotification.flash() }
            .onFailure { SessionLifecycle.event("notification_refresh_failed", it.javaClass.simpleName) }
    }

    override suspend fun startForeground() = foregroundNotification.update(force = true)

    override suspend fun updateNotificationSpeed(speedInfo: String) =
        foregroundNotification.update(speedInfo = speedInfo)

    override fun onTrimMemory(level: Int) {
        super.onTrimMemory(level)
        if (level == 10 || level == 15 || level >= 40) {
            GlobalState.getCurrentVPNPlugin()?.requestGc()
        }
    }

    override fun onTaskRemoved(rootIntent: Intent?) {
        SessionLifecycle.event("task_removed", "type=vpn state=${GlobalState.currentRunState.name}")
        super.onTaskRemoved(rootIntent)
    }

    private val binder = LocalBinder()

    inner class LocalBinder : Binder() {
        fun getService(): FluxoraVpnService = this@FluxoraVpnService

        override fun onTransact(code: Int, data: Parcel, reply: Parcel?, flags: Int): Boolean =
            runCatching {
                // An unsupported Binder transaction is not a disconnect request.
                // Only explicit stop/revoke lifecycle events may stop the VPN.
                super.onTransact(code, data, reply, flags)
            }.getOrElse { Log.e(TAG, "onTransact failed: ${it.message}"); false }
    }

    override fun onBind(intent: Intent?): IBinder? {
        if (intent?.action == VpnService.SERVICE_INTERFACE) {
            return super.onBind(intent)
        }
        GlobalState.initServiceEngine()
        return binder
    }

    override fun onUnbind(intent: Intent?): Boolean {
        super.onUnbind(intent)
        return true
    }

    override fun onRevoke() {
        runCatching {
            SessionLifecycle.explicitStop("vpn_revoked")
            VpnPlugin.handleStop()
            getSystemService(android.app.NotificationManager::class.java)
                ?.cancel(GlobalState.NOTIFICATION_ID)
        }.onFailure { Log.e(TAG, "onRevoke error: ${it.message}") }
        super.onRevoke()
    }

    override fun onDestroy() {
        VpnPlugin.onServiceDestroyed(this)
        notificationActionReceiver?.let {
            runCatching { unregisterReceiver(it) }
            notificationActionReceiver = null
        }
        stop()
        unlockReceiver?.let {
            unregisterReceiver(it)
            unlockReceiver = null
        }
        fairMemoryHelper.unregister(this)
        super.onDestroy()
    }
}

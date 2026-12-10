package io.fluxora.app.services

import android.content.Context
import android.annotation.SuppressLint
import android.content.BroadcastReceiver
import android.content.IntentFilter
import android.app.Notification
import android.app.Notification.FOREGROUND_SERVICE_IMMEDIATE
import android.app.NotificationChannel
import android.app.NotificationManager
import android.widget.RemoteViews
import android.app.PendingIntent
import android.app.Service
import android.content.pm.PackageManager
import android.os.Build
import android.os.PowerManager
import androidx.core.app.NotificationCompat
import io.fluxora.app.GlobalState
import io.fluxora.app.AppLocale
import io.fluxora.app.R
import io.fluxora.app.RunState
import io.fluxora.app.extensions.getActionIntent
import io.fluxora.app.extensions.getApplicationIntent
import io.fluxora.app.models.VpnOptions
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Deferred
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.async
import kotlinx.coroutines.withContext
import android.content.Intent

import kotlinx.coroutines.launch
import kotlinx.coroutines.delay
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlin.concurrent.withLock

interface BaseServiceInterface {
    suspend fun start(options: VpnOptions): Int
    fun stop()
    suspend fun startForeground()
    suspend fun updateNotificationSpeed(speedInfo: String)
}

/// Builds the expanded (big) notification view with all four action buttons.
///
/// The stock layout renders at most three actions, so a fourth added through
/// `addAction` is dropped without a word. A custom big content view is the only
/// way to show four. The collapsed state is left to the system, which keeps the
/// notification collapsed until the user expands it.
fun Service.buildCollapsedNotificationViews(
    title: String,
    content: String
): RemoteViews {
    val views = RemoteViews(packageName, R.layout.notification_collapsed)
    views.setTextViewText(R.id.nf_title, title)
    views.setTextViewText(R.id.nf_speed, content)
    return views
}

fun Service.buildExpandedNotificationViews(
    title: String,
    content: String
): RemoteViews {
    val views = RemoteViews(packageName, R.layout.notification_expanded)
    views.setTextViewText(R.id.nf_title, title)
    views.setTextViewText(R.id.nf_speed, content)
    val context = AppLocale.context(this)
    views.setTextViewText(R.id.nf_stop, context.getString(R.string.action_stop))
    views.setTextViewText(R.id.nf_switch, context.getString(R.string.action_switch))
    views.setTextViewText(R.id.nf_reset, context.getString(R.string.action_reset))
    views.setTextViewText(R.id.nf_speed_test, context.getString(R.string.action_speed_test))

    val flags = if (Build.VERSION.SDK_INT >= 31) {
        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
    } else {
        PendingIntent.FLAG_UPDATE_CURRENT
    }
    val serviceClass = this::class.java
    fun action(action: String, requestCode: Int): PendingIntent =
        PendingIntent.getService(
            this,
            requestCode,
            Intent(this, serviceClass).setAction(action).setPackage(packageName),
            flags
        )

    views.setOnClickPendingIntent(
        R.id.nf_stop, action(FluxoraService.ACTION_STOP, 101)
    )
    // Switch opens the app: the card needs a UI to draw in, and asking the
    // service to forward it only worked while the Flutter UI was still alive.
    views.setOnClickPendingIntent(R.id.nf_switch, buildSwitchCardIntent(flags))
    views.setOnClickPendingIntent(
        R.id.nf_reset, buildControllerActionIntent("reset", 103, flags)
    )
    views.setOnClickPendingIntent(
        R.id.nf_speed_test, buildControllerActionIntent("speedTest", 104, flags)
    )
    return views
}

/// Notification and launcher shortcuts share the transparent Flutter host.
fun Service.buildSwitchCardIntent(flags: Int): PendingIntent {
    return PendingIntent.getActivity(this, 102, getActionIntent("CHANGE"), flags or PendingIntent.FLAG_IMMUTABLE)
}

const val EXTRA_SHOW_SWITCH_CARD = "io.fluxora.app.extra.SHOW_SWITCH_CARD"
const val EXTRA_NOTIFICATION_ACTION = "io.fluxora.app.extra.NOTIFICATION_ACTION"
const val NOTIFICATION_ACTION_ACTIVITY = "io.fluxora.app.NotificationActionActivity"

fun Service.buildOpenApplicationIntent(requestCode: Int, flags: Int): PendingIntent {
    return PendingIntent.getActivity(
        this,
        requestCode,
        getApplicationIntent(),
        flags or PendingIntent.FLAG_IMMUTABLE,
    )
}

internal fun Intent.notificationControllerAction(): String? {
    if (component?.className != NOTIFICATION_ACTION_ACTIVITY) return null
    return getStringExtra(EXTRA_NOTIFICATION_ACTION)?.takeIf {
        it == "reset" || it == "speedTest" || it == "quickControl"
    }
}

// These actions need the UI's config/controller. A direct activity PendingIntent
// also avoids Android 12's notification-trampoline restriction.
fun Service.buildControllerActionIntent(action: String, requestCode: Int, flags: Int): PendingIntent {
    val intent = if (action == "quickControl") getActionIntent("CHANGE") else getApplicationIntent().apply {
        putExtra(EXTRA_NOTIFICATION_ACTION, action)
    }
    // The app's minSdk is 26, so even callers using pre-31 flags can and must
    // keep the internal controller action immutable.
    return PendingIntent.getActivity(this, requestCode, intent, flags or PendingIntent.FLAG_IMMUTABLE)
}

/// Shared notification-action dispatch.
///
/// Two different services can own the notification: [FluxoraVpnService] while
/// the tunnel is up and [FluxoraService] otherwise. They share no superclass,
/// so the handling lives here and each of them calls it from onStartCommand.
/// Returns true when the intent was an action button.
fun BaseServiceInterface.handleNotificationAction(intent: Intent?): Boolean {
    val action = intent?.action ?: return false
    if (!action.startsWith("io.fluxora.app.action.")) return false
    // Every branch logs: a silent button is indistinguishable from a broken
    // one, and the notification is the only place a user can press these.
    android.util.Log.i(TAG, "action=$action service=${this::class.java.simpleName}")
    return when (action) {
        FluxoraService.ACTION_STOP -> {
            GlobalState.handleStop(skipDebounce = true)
            true
        }
        FluxoraService.ACTION_SWITCH -> {
            forwardToApp("switch") {
                GlobalState.getCurrentVPNPlugin()?.requestNotificationSwitch()
            }
            true
        }
        FluxoraService.ACTION_RESET -> {
            forwardToApp("reset") {
                GlobalState.getCurrentVPNPlugin()?.requestNotificationReset()
            }
            true
        }
        FluxoraService.ACTION_FLASH -> {
            val vpnService = this as? FluxoraVpnService
            if (vpnService == null) {
                android.util.Log.w(TAG, "flash: not a VPN service")
            } else {
                kotlinx.coroutines.CoroutineScope(kotlinx.coroutines.Dispatchers.Main)
                    .launch { vpnService.flashNotification() }
            }
            true
        }
        FluxoraService.ACTION_SPEED_TEST -> {
            forwardToApp("speedTest") {
                GlobalState.getCurrentVPNPlugin()?.requestNotificationSpeedTest()
            }
            true
        }
        else -> false
    }
}

private const val TAG = "NotificationAction"

/// Forwards an action to Dart, logging the failure mode instead of dropping it.
private inline fun forwardToApp(name: String, block: () -> Unit) {
    val plugin = GlobalState.getCurrentVPNPlugin()
    if (plugin == null) {
        android.util.Log.w(TAG, "$name: no VpnPlugin attached (app not running?)")
        return
    }
    runCatching { block() }.onFailure {
        android.util.Log.e(TAG, "$name: forward failed: ${it.message}")
    }
}

internal class ForegroundNotification(
    private val service: Service,
    private val isStopped: () -> Boolean
) {
    private val lock = Mutex()
    private var builder: NotificationCompat.Builder? = null
    private var channel: Pair<Boolean, Boolean>? = null
    private var speed: String? = null
    private var previous: Content? = null
    private var flashing = false

    private data class Content(val title: String, val lines: List<String>, val icon: Int)

    suspend fun update(speedInfo: String? = null, force: Boolean = false) {
        lock.withLock {
            if (isStopped() || flashing) return
            if (speedInfo != null) {
                if (builder == null || GlobalState.isSmartStopped ||
                    !GlobalState.isSpeedNotificationEnabled
                ) return
                val power = service.getSystemService(PowerManager::class.java)
                if (power?.isInteractive == false) return
                speed = speedInfo
            }

            val suspended = GlobalState.isSmartStopped
            val pending = GlobalState.currentRunState == RunState.PENDING
            val highPriority = GlobalState.isNotificationHighPriority
            val channelKey = suspended to highPriority
            val channelChanged = channel != channelKey
            val notificationBuilder = if (force || channelChanged) {
                service.ensureNotificationChannel(suspended, highPriority)
                service.createFluxoraNotificationBuilder(suspended, highPriority)
            } else {
                builder ?: return
            }
            if (isStopped()) return

            val details = GlobalState.notificationDetails
            if (suspended || details?.showSpeed != true) speed = null
            val profile = details?.profileName?.takeIf { details.showProfile && it.isNotBlank() }
            val node = details?.nodeName?.takeIf { details.showNode && it.isNotBlank() }
            val localized = AppLocale.context(service)
            val status = localized.getString(
                if (pending) R.string.core_connecting
                else if (suspended) R.string.core_suspended else R.string.core_connected
            )
            val lines = buildList {
                if (profile != null && (suspended || pending)) add(status)
                if (node != null && !suspended) add(localized.getString(
                    R.string.notification_selected_node, AppLocale.displayName(service, node)))
                speed?.takeIf { it.isNotBlank() }?.let(::add)
                if (isEmpty()) {
                    add(localized.getString(
                        if (suspended) R.string.smart_auto_stop_service_running else R.string.service_running
                    ))
                }
            }
            val content = Content(profile?.let { AppLocale.displayName(service, it) } ?: status,
                lines, NotificationIconTheme.smallIcon(service))
            if (!force && !channelChanged && content == previous) return

            val notification = notificationBuilder
                .setSmallIcon(content.icon)
                .setContentTitle(content.title)
                .setContentText(if (node != null && !suspended) lines.asReversed().joinToString("  ·  ") else lines.joinToString("  ·  "))
                .setStyle(
                    if (node != null && !suspended) {
                        NotificationCompat.BigTextStyle().bigText(lines.joinToString("\n"))
                    } else null
                )
                .build()

            val published = GlobalState.runLock.withLock publish@ {
                if (isStopped() || GlobalState.isCurrentlyStopping() ||
                    (GlobalState.currentRunState == RunState.STOP && !GlobalState.isSmartStopped)) return@publish false
                if (builder == null || channel?.first != suspended) {
                    service.startForeground(notification, useSpecialType = !suspended)
                } else {
                    service.getSystemService(NotificationManager::class.java)
                        ?.notify(GlobalState.NOTIFICATION_ID, notification)
                    true
                }
            }
            if (!published) {
                if (!isStopped() && !GlobalState.isCurrentlyStopping() &&
                    GlobalState.currentRunState != RunState.STOP) {
                    throw IllegalStateException("Foreground service was not started")
                }
                return
            }
            builder = notificationBuilder
            channel = channelKey
            previous = content
        }
    }

    suspend fun flash() {
        lock.withLock {
            if (isStopped() || flashing) return
            flashing = true
            runCatching {
                service.getSystemService(NotificationManager::class.java)?.cancel(GlobalState.NOTIFICATION_ID)
            }
            builder = null
        }
        try {
            delay(700)
        } finally {
            lock.withLock { flashing = false }
        }
        update(force = true)
    }
}

suspend fun Service.createFluxoraNotificationBuilder(
    isSuspended: Boolean = GlobalState.isSmartStopped,
    isHighPriority: Boolean = GlobalState.isNotificationHighPriority
): NotificationCompat.Builder =
    withContext(Dispatchers.IO) {
        val localized = AppLocale.context(this@createFluxoraNotificationBuilder)
        val flags = if (Build.VERSION.SDK_INT >= 31) {
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        } else {
            PendingIntent.FLAG_UPDATE_CURRENT
        }
        val channelId = when {
            isSuspended -> GlobalState.NOTIFICATION_CHANNEL_SUSPENDED
            isHighPriority -> GlobalState.NOTIFICATION_CHANNEL_HIGH
            else -> GlobalState.NOTIFICATION_CHANNEL
        }
        val priority = if (isSuspended || isHighPriority) NotificationCompat.PRIORITY_HIGH else NotificationCompat.PRIORITY_LOW

        NotificationCompat.Builder(this@createFluxoraNotificationBuilder, channelId).apply {
            setVisibility(NotificationCompat.VISIBILITY_PRIVATE)
            setContentTitle(localized.getString(R.string.fluxora))
            // The body opens the regular app. Only the explicit Switch button
            // starts the transparent quick-control host.
            setContentIntent(buildOpenApplicationIntent(105, flags))
            setCategory(NotificationCompat.CATEGORY_SERVICE)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                foregroundServiceBehavior = FOREGROUND_SERVICE_IMMEDIATE
            }
            setOngoing(true)
            setShowWhen(false)
            setColor(android.graphics.Color.rgb(101, 115, 245))
            setOnlyAlertOnce(true)
            setPriority(priority)

            // Action buttons. Android renders its own expand chevron in the
            // collapsed state as soon as a notification carries actions, so
            // there is no custom expanded layout to maintain.
            //
            // The intents target *this* service class, so the buttons reach the
            // instance that built the notification (VpnService or plain
            // service) and land in its onStartCommand.
            // Broadcasts, not getService: service intents from a notification
            // never reached onStartCommand here, while the getActivity one
            // (switch) did. ownbox uses broadcasts for these same buttons.
            fun actionIntent(action: String, requestCode: Int): PendingIntent =
                PendingIntent.getBroadcast(
                    this@createFluxoraNotificationBuilder,
                    requestCode,
                    Intent(action).setPackage(packageName),
                    flags
                )

            addAction(
                android.R.drawable.ic_menu_close_clear_cancel,
                localized.getString(R.string.action_stop),
                actionIntent(FluxoraService.ACTION_STOP, 101)
            )
            addAction(
                android.R.drawable.ic_menu_compass,
                localized.getString(R.string.action_switch),
                buildSwitchCardIntent(flags)
            )
            addAction(
                android.R.drawable.ic_menu_rotate,
                localized.getString(R.string.action_reset),
                buildControllerActionIntent("reset", 103, flags)
            )

            // Four buttons do not fit the stock layout, so the expanded state is
            // ours. The collapsed state stays the system one, which is what
            // keeps the notification closed until the user taps it.
            // Standard actions only. A custom RemoteViews layout rendered fine
            // but its buttons never dispatched: taps on a custom content view
            // are not turned into notification actions the way the stock row
            // is. ownbox (SagerNet) uses the stock row for the same reason.
            // The platform shows three, so speed test lives in the switch card
            // instead of being a fourth button that would never appear.
        }
    }

fun Service.ensureNotificationChannel(
    isSuspended: Boolean = GlobalState.isSmartStopped,
    isHighPriority: Boolean = GlobalState.isNotificationHighPriority
) {
    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
    val manager = getSystemService(NotificationManager::class.java) ?: return
    val channelId = when {
        isSuspended -> GlobalState.NOTIFICATION_CHANNEL_SUSPENDED
        isHighPriority -> GlobalState.NOTIFICATION_CHANNEL_HIGH
        else -> GlobalState.NOTIFICATION_CHANNEL
    }
    val channel = manager.getNotificationChannel(channelId)
    val name = AppLocale.text(this, when {
        isSuspended -> R.string.notification_channel_suspended
        isHighPriority -> R.string.notification_channel_high
        else -> R.string.notification_channel_service
    })
    if (channel == null) {
        val importance = when {
            isSuspended -> NotificationManager.IMPORTANCE_DEFAULT
            isHighPriority -> NotificationManager.IMPORTANCE_HIGH
            else -> NotificationManager.IMPORTANCE_LOW
        }
        val newChannel = NotificationChannel(channelId, name, importance).apply {
            setShowBadge(false)
            if (isSuspended || isHighPriority) {
                setSound(null, null)
                enableVibration(false)
            }
        }
        manager.createNotificationChannel(newChannel)
    } else if (channel.name.toString() != name) {
        channel.name = name
        manager.createNotificationChannel(channel)
    }
}

internal fun Context.refreshNotificationChannelNames() {
    val manager = getSystemService(NotificationManager::class.java) ?: return
    for ((id, resource) in listOf(
        GlobalState.NOTIFICATION_CHANNEL to R.string.notification_channel_service,
        GlobalState.NOTIFICATION_CHANNEL_HIGH to R.string.notification_channel_high,
        GlobalState.NOTIFICATION_CHANNEL_SUSPENDED to R.string.notification_channel_suspended,
    )) {
        val channel = manager.getNotificationChannel(id) ?: continue
        channel.name = AppLocale.text(this, resource)
        manager.createNotificationChannel(channel)
    }
}

@SuppressLint("ForegroundServiceType")
fun Service.startForeground(notification: Notification, useSpecialType: Boolean = true): Boolean {
    ensureNotificationChannel(GlobalState.isSmartStopped, GlobalState.isNotificationHighPriority)

    val type = if (Build.VERSION.SDK_INT >= 34 && useSpecialType && !GlobalState.isSmartStopped) {
        android.content.pm.ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE
    } else {
        0
    }

    return runCatching {
        if (type != 0) {
            startForeground(GlobalState.NOTIFICATION_ID, notification, type)
        } else {
            startForeground(GlobalState.NOTIFICATION_ID, notification)
        }
    }.recoverCatching { error ->
        android.util.Log.e("BaseServiceInterface", "startForeground failed: ${error.message}")
        startForeground(GlobalState.NOTIFICATION_ID, notification)
    }.onFailure { error ->
        android.util.Log.e("BaseServiceInterface", "startForeground fallback failed: ${error.message}")
    }.isSuccess.also { foreground ->
        if (foreground) {
            // 前台服务还必须登记为 started，才能独立于界面的绑定继续运行。
            runCatching {
                startService(Intent(this, javaClass).setAction(FluxoraService.ACTION_KEEP_ALIVE))
            }.onFailure {
                android.util.Log.e("BaseServiceInterface", "Could not retain started service: ${it.message}")
            }
        }
    }
}

/// Registers the notification action receiver at runtime.
///
/// A manifest-declared receiver would be simpler, but implicit broadcasts no
/// longer reach manifest receivers since Android 8, and `setPackage` does not
/// exempt them — the taps then arrive nowhere and the buttons look dead. This
/// is why ownbox registers its receiver from the service as well.
fun Service.registerNotificationActionReceiver(): BroadcastReceiver {
    val receiver = NotificationActionReceiver()
    val filter = IntentFilter().apply {
        addAction(FluxoraService.ACTION_STOP)
        addAction(FluxoraService.ACTION_RESET)
        addAction(FluxoraService.ACTION_SPEED_TEST)
    }
    if (Build.VERSION.SDK_INT >= 33) {
        registerReceiver(receiver, filter, Context.RECEIVER_NOT_EXPORTED)
    } else {
        registerReceiver(receiver, filter)
    }
    return receiver
}

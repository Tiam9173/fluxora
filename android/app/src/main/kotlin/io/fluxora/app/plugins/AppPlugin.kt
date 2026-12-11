package io.fluxora.app.plugins

import android.Manifest
import android.app.Activity
import android.app.ActivityManager
import android.app.PendingIntent
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.ComponentInfo
import android.content.pm.PackageManager
import android.content.pm.PackageInstaller
import android.content.pm.ShortcutInfo
import android.content.pm.ShortcutManager
import android.net.VpnService
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.util.Base64
import android.widget.Toast
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.core.content.getSystemService
import androidx.core.content.pm.ShortcutInfoCompat
import androidx.core.content.pm.ShortcutManagerCompat
import androidx.core.graphics.drawable.IconCompat
import io.fluxora.app.FluxoraApplication
import io.fluxora.app.AppLocale
import io.fluxora.app.GlobalState
import io.fluxora.app.QuickControlActivity
import io.fluxora.app.LauncherIcons
import io.fluxora.app.R
import io.fluxora.app.SessionLifecycle
import io.fluxora.app.extensions.awaitResult
import io.fluxora.app.extensions.getActionIntent
import io.fluxora.app.models.Package
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.Result
import io.flutter.plugin.common.PluginRegistry
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.io.File
import java.lang.ref.WeakReference
import java.security.cert.CertificateFactory
import java.security.cert.X509Certificate
import java.util.concurrent.ConcurrentHashMap
import android.content.res.Configuration
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.drawable.Drawable
import android.graphics.drawable.Icon

class AppPlugin : FlutterPlugin, MethodChannel.MethodCallHandler, ActivityAware {

    private var activityRef: WeakReference<Activity>? = null
    private var activityBinding: ActivityPluginBinding? = null
    private val activityResultListener = PluginRegistry.ActivityResultListener(::onActivityResult)
    private val permissionResultListener = PluginRegistry.RequestPermissionsResultListener(::onRequestPermissionsResultListener)
    private var cachedTaskId: Int? = null
    private var excludeFromRecentsRequest = 0
    private val taskPreferences by lazy {
        FluxoraApplication.getAppContext().getSharedPreferences("recent_task", Context.MODE_PRIVATE)
    }
    private lateinit var channel: MethodChannel
    private lateinit var scope: CoroutineScope
    private var vpnCallBack: ((Boolean) -> Unit)? = null
    private val packages = mutableListOf<Package>()
    private val chinaPackageCache = ConcurrentHashMap<String, Boolean>()

    private val iconCacheDir by lazy {
        File(FluxoraApplication.getAppContext().cacheDir, "app_icons").apply {
            if (!exists()) mkdirs()
        }
    }

    companion object {
        private const val ICON_SIZE_DP = 48
        private const val VPN_PERMISSION_REQUEST_CODE = 1001
        private const val NOTIFICATION_PERMISSION_REQUEST_CODE = 1002
        private const val CACHE_MAX_FILES = 500
        private const val PNG_MAGIC_SIZE = 8

        private val SKIP_PREFIX_LIST = listOf(
            "com.google", "com.android.chrome", "com.android.vending", "com.facebook",
            "com.instagram", "com.whatsapp", "com.twitter", "com.linkedin", "com.snapchat",
            "com.amazon", "com.microsoft", "com.apple", "com.dropbox", "com.mozilla",
            "com.brave", "com.duckduckgo", "com.vivaldi", "com.kiwibrowser",
            "org.torproject.torbrowser", "com.opera.browser", "com.lemon.browser",
            "net.waterfox", "ch.protonmail", "org.thoughtcrime.securesms", "org.telegram",
            "com.surfshark", "com.netflix", "com.spotify", "tv.twitch", "com.hulu",
            "com.disney", "com.hbo", "com.primevideo", "com.zhiliaoapp.musically",
            "com.nytimes", "bbc.mobile", "com.wsj", "com.bloomberg", "com.medium",
            "com.quora", "com.github", "io.github", "com.slack", "com.notion", "us.zoom",
            "com.discord", "com.reddit", "com.pinterest", "com.tumblr", "jp.naver.line",
            "com.skype", "com.box", "org.wikipedia", "com.gitlab", "com.openai",
            "com.valvesoftware", "com.roblox", "com.ea.gp", "com.ubisoft",
            "com.sogou.activity.src", "com.qihoo.browser", "com.qihoo.haosou",
            "com.liebao", "com.mx.browser", "com.browser2345", "com.ijinshan.browser",
            "com.quark.browser", "com.ylmf.androidclient", "mark.via", "com.xbrowser.play",
            "com.mycompany.app.soulbrowser", "com.hshentong.alook", "info.bmmk.mbrowser",
            "com.rainsee.browser", "com.liuzh.browser", "com.yuzhe.browser",
            "org.easyweb.browser", "any.browser", "us.spotco.fennec_dos",
            "app.grapheneos.vanadium", "org.ironfoxoss", "com.samsung.android.app.sbrowser",
            "com.mi.global.browser", "com.android.browser", "com.huawei.browser",
            "com.hihonor.browser", "com.heytap.browser", "com.coloros.browser",
            "com.oppo.browser", "com.vivo.browser", "com.bbk.browser", "com.meizu.browser",
            "com.meizu.mbrowser", "com.lenovo.browser", "com.zte.browser", "com.gionee.browser"
        )

        private val CHINA_APP_PREFIX_LIST = listOf(
            "com.tencent", "com.alibaba", "com.ali", "com.alipay", "com.taobao", "com.baidu",
            "com.iqiyi", "com.bytedance", "com.ss.android", "com.kuaishou", "com.smile.gifmaker",
            "com.xunmeng", "com.pinduoduo", "com.sankuai", "com.meituan", "com.jingdong",
            "com.jd", "tv.danmaku", "com.sina", "com.weibo", "com.sohu", "com.netease",
            "com.zhihu", "com.xingin", "com.huawei", "com.xiaomi", "com.miui", "com.oppo",
            "com.coloros", "com.oplus", "andes.oplus", "com.vivo", "com.bbk", "com.iqoo",
            "com.meizu", "com.flyme", "com.gionee", "cn.nubia", "com.zte", "com.lenovo",
            "com.oneplus", "com.qihoo", "com.360", "com.ijiami", "com.bangcle", "com.secneo",
            "com.kiwisec", "com.stub", "com.wrapper", "cn.securitystack", "com.mogosec",
            "com.secoen", "com.secshell", "com.umeng", "com.igexin", "cn.jpush", "cn.jiguang",
            "com.bugly", "com.mob", "cn.wps", "com.kingsoft", "com.xunlei", "com.unionpay",
            "com.cainiao", "com.sf", "com.sdu", "com.xiaojukeji", "com.autonavi", "com.amap",
            "com.chinamobile", "com.chinaunicom", "com.chinatelecom", "com.icbc", "com.ccb",
            "com.cmbchina", "com.mx", "com.qq", "app.eleven.com.fastfiletransfer",
            "org.localsend.localsend_app"
        )

        private val CHINA_APP_REGEX by lazy {
            ("(" + CHINA_APP_PREFIX_LIST.joinToString("|").replace(".", "\\.") + ").*").toRegex()
        }
    }

    private var isBlockNotification = false
    private var isActivityAttached = false

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "app")
        channel.setMethodCallHandler(this)
        scope.launch(Dispatchers.IO) { cleanIconCache() }
    }

    private fun createBitmapIcon(context: Context, resId: Int): IconCompat {
        val drawable = androidx.core.content.ContextCompat.getDrawable(context, resId)
            ?: return IconCompat.createWithResource(context, resId)
        val bitmap = android.graphics.Bitmap.createBitmap(
            if (drawable.intrinsicWidth <= 0) 108 else drawable.intrinsicWidth,
            if (drawable.intrinsicHeight <= 0) 108 else drawable.intrinsicHeight,
            android.graphics.Bitmap.Config.ARGB_8888
        )
        val canvas = android.graphics.Canvas(bitmap)
        drawable.setBounds(0, 0, canvas.width, canvas.height)
        drawable.draw(canvas)
        return IconCompat.createWithBitmap(bitmap)
    }

    fun refreshLocalizedShortcuts() {
        val context = AppLocale.context(FluxoraApplication.getAppContext())
        // Keep the ID so upgrades update existing launcher/pinned shortcuts.
        val switchShortcut = ShortcutInfoCompat.Builder(FluxoraApplication.getAppContext(), "toggle")
            .setShortLabel(context.getString(R.string.action_switch))
            .setIcon(createBitmapIcon(FluxoraApplication.getAppContext(), R.drawable.ic_shortcut_toggle))
            .setIntent(FluxoraApplication.getAppContext().getActionIntent("CHANGE"))
            .build()

        val startShortcut = ShortcutInfoCompat.Builder(FluxoraApplication.getAppContext(), "start")
            .setShortLabel(context.getString(R.string.action_start))
            .setIcon(createBitmapIcon(FluxoraApplication.getAppContext(), R.drawable.ic_shortcut_start))
            .setIntent(FluxoraApplication.getAppContext().getActionIntent("START"))
            .build()

        val stopShortcut = ShortcutInfoCompat.Builder(FluxoraApplication.getAppContext(), "stop")
            .setShortLabel(context.getString(R.string.action_stop))
            .setIcon(createBitmapIcon(FluxoraApplication.getAppContext(), R.drawable.ic_shortcut_stop))
            .setIntent(FluxoraApplication.getAppContext().getActionIntent("STOP"))
            .build()

        ShortcutManagerCompat.setDynamicShortcuts(
            FluxoraApplication.getAppContext(),
            listOf(startShortcut, stopShortcut, switchShortcut)
        )
    }

    private fun isSystemInDarkMode(): Boolean {
        val nightModeFlags = FluxoraApplication.getAppContext().resources.configuration.uiMode and
            Configuration.UI_MODE_NIGHT_MASK
        return nightModeFlags == Configuration.UI_MODE_NIGHT_YES
    }

    private fun syncCustomShortcut(bytes: ByteArray?, pin: Boolean): Boolean {
        val context = FluxoraApplication.getAppContext()
        val manager = context.getSystemService<ShortcutManager>() ?: return false
        val id = "custom-app-icon"
        val pinned = manager.pinnedShortcuts.any { it.id == id }
        if (!pinned && !pin) return true
        if (!pinned && !manager.isRequestPinShortcutSupported) return false
        val icon = if (bytes == null) {
            Icon.createWithResource(context, R.mipmap.brand_official_light)
        } else {
            require(bytes.size <= 165000) { "Invalid shortcut icon size" }
            val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
            BitmapFactory.decodeByteArray(bytes, 0, bytes.size, bounds)
            require(bounds.outWidth in 1..192 && bounds.outHeight in 1..192) {
                "Invalid shortcut icon dimensions"
            }
            val bitmap = requireNotNull(BitmapFactory.decodeByteArray(bytes, 0, bytes.size))
            Icon.createWithBitmap(bitmap)
        }
        val shortcut = ShortcutInfo.Builder(context, id)
            .setShortLabel(context.getString(R.string.fluxora))
            .setIcon(icon)
            .setIntent(Intent(Intent.ACTION_MAIN)
                .addCategory(Intent.CATEGORY_LAUNCHER)
                .setPackage(context.packageName)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED))
            .build()
        return if (pinned) manager.updateShortcuts(listOf(shortcut))
            else manager.requestPinShortcut(shortcut, null)
    }

    private fun isAndroidTV(): Boolean {
        val uiMode = FluxoraApplication.getAppContext().resources.configuration.uiMode
        return (uiMode and Configuration.UI_MODE_TYPE_MASK) == Configuration.UI_MODE_TYPE_TELEVISION
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        detachActivityBinding()
        vpnCallBack?.invoke(false)
        vpnCallBack = null
        channel.setMethodCallHandler(null)
        scope.cancel()
    }

    private fun tip(message: String?) {
        if (GlobalState.flutterEngine == null) {
            Toast.makeText(FluxoraApplication.getAppContext(), message, Toast.LENGTH_LONG).show()
        }
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "getAppLocale" -> result.success(
                AppLocale.context(FluxoraApplication.getAppContext())
                    .resources.configuration.locales[0].toLanguageTag()
            )
            "setAppLocale" -> {
                val locale = call.argument<String>("locale")
                if (locale == null || AppLocale.normalize(locale) == null) {
                    result.error("INVALID_LOCALE", "Unsupported app locale", null)
                    return
                }
                runCatching {
                    AppLocale.set(FluxoraApplication.getAppContext(), locale)
                    true
                }.onSuccess { result.success(it) }
                    .onFailure { result.error("LOCALE_SYNC_FAILED", it.message, null) }
            }
            "moveTaskToBack" -> {
                activityRef?.get()?.moveTaskToBack(true)
                result.success(true)
            }
            "updateExcludeFromRecents" -> {
                val value = call.argument<Boolean>("value") ?: false
                val request = ++excludeFromRecentsRequest
                val previousValue = taskPreferences.getBoolean("hidden", false)
                taskPreferences.edit().putBoolean("hidden", value).apply()
                if (updateExcludeFromRecents(value)) {
                    result.success(true)
                    return
                }
                scope.launch {
                    repeat(4) { attempt ->
                        if (request != excludeFromRecentsRequest) {
                            result.success(false)
                            return@launch
                        }
                        if (updateExcludeFromRecents(value)) {
                            result.success(true)
                            return@launch
                        }
                        if (attempt < 3) delay(150L)
                    }
                    if (request == excludeFromRecentsRequest) {
                        taskPreferences.edit().putBoolean("hidden", previousValue).apply()
                        updateExcludeFromRecents(previousValue)
                        android.util.Log.w(
                            "AppPlugin",
                            "Could not apply the recent-task visibility setting",
                        )
                    }
                    result.success(false)
                }
            }
            "initShortcuts" -> {
                refreshLocalizedShortcuts()
                result.success(true)
            }
            "getPackages" -> scope.launch {
                val forceRefresh = call.argument<Boolean>("forceRefresh") ?: false
                runCatching { result.success(getPackagesToList(forceRefresh)) }
                    .onFailure { result.error("GET_PACKAGES_FAILED", it.message, null) }
            }
            "getChinaPackageNames" -> scope.launch {
                runCatching { result.success(getChinaPackageNamesList()) }
                    .onFailure { result.error("GET_CHINA_PACKAGES_FAILED", it.message, null) }
            }
            "getPackageIcon" -> scope.launch {
                val packageName = call.argument<String>("packageName")
                val forceRefresh = call.argument<Boolean>("forceRefresh") ?: false
                val defaultIfMissing = call.argument<Boolean>("defaultIfMissing") ?: true
                val icon = runCatching {
                    packageName?.let { 
                        getPackageIconBytes(it, forceRefresh) 
                    }
                }.getOrNull() ?: if (defaultIfMissing) getDefaultIconBytes() else null
                result.success(icon)
            }
            "tip" -> {
                tip(call.argument<String>("message"))
                result.success(true)
            }
            "getSelfLastUpdateTime" -> {
                result.success(getSelfLastUpdateTime())
            }
            "installApk" -> scope.launch {
                val context = FluxoraApplication.getAppContext()
                try {
                    val file = File(call.argument<String>("path") ?: "")
                    require(file.isFile && file.length() > 0L && file.extension == "apk")
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
                        !context.packageManager.canRequestPackageInstalls()
                    ) {
                        context.startActivity(
                            Intent(
                                Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                                Uri.parse("package:${context.packageName}"),
                            ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                        )
                        result.success("permission-required")
                        return@launch
                    }
                    val sessionId = withContext(Dispatchers.IO) {
                        createApkInstallSession(file)
                    }
                    result.success(if (sessionId >= 0) "started" else "failed")
                } catch (error: Exception) {
                    result.error("APK_INSTALL_FAILED", error.message, null)
                }
            }
            "isIgnoringBatteryOptimizations" -> {
                result.success(isIgnoringBatteryOptimizations())
            }
            "requestIgnoreBatteryOptimizations" -> {
                requestIgnoreBatteryOptimizations()
                result.success(true)
            }
            "setLauncherIcon" -> {
                runCatching {
                    LauncherIcons.set(FluxoraApplication.getAppContext(),
                        call.argument<String>("style") ?: "official",
                        call.argument<Boolean>("useDarkIcon") ?: false)
                    io.fluxora.app.services.NotificationComponentCache.invalidate()
                    VpnPlugin.refreshForegroundNotification()
                    true
                }.onSuccess { result.success(it) }
                    .onFailure { result.error("ICON_CHANGE_FAILED", it.message, null) }
            }
            "syncCustomShortcut" -> {
                runCatching {
                    syncCustomShortcut(
                        call.argument<ByteArray>("bytes"),
                        call.argument<Boolean>("pin") == true
                    )
                }.onSuccess { result.success(it) }
                    .onFailure { result.error("SHORTCUT_ICON_FAILED", it.message, null) }
            }
            "setNotificationIconStyle" -> {
                runCatching {
                    val context = FluxoraApplication.getAppContext()
                    val changed = io.fluxora.app.services.NotificationIconTheme.setStyle(
                        context, call.argument<String>("style") ?: "flow"
                    )
                    if (changed || io.fluxora.app.services.NotificationIconTheme.postedIconDiffers(context)) {
                        VpnPlugin.refreshForegroundNotification()
                    }
                    true
                }.onSuccess { result.success(it) }
                    .onFailure { result.error("NOTIFICATION_ICON_FAILED", it.message, null) }
            }
            "getLauncherIcon" -> {
                runCatching { LauncherIcons.current(FluxoraApplication.getAppContext()) }
                    .onSuccess { result.success(it) }
                    .onFailure { result.error("ICON_QUERY_FAILED", it.message, null) }
            }
            "setNotificationDarkIcon" -> {
                io.fluxora.app.services.NotificationIconTheme.isDark =
                    call.argument<Boolean>("isDark") ?: false
                VpnPlugin.refreshForegroundNotification()
                result.success(true)
            }
            "hasPackageListPermission" -> {
                result.success(hasPackageListPermission())
            }
            "requestPackageListPermission" -> {
                requestPackageListPermission()
                result.success(true)
            }
            "hasCameraPermission" -> {
                result.success(hasCameraPermission())
            }
            "openAppSettings" -> {
                openAppSettings()
                result.success(true)
            }
            "isAndroidTV" -> {
                result.success(isAndroidTV())
            }
            "openFcmDiagnostics" -> {
                result.success(openFcmDiagnostics())
            }
            else -> result.notImplemented()
        }
    }

    private fun openFcmDiagnostics(): Boolean {
        val context = FluxoraApplication.getAppContext()
        val intent = Intent().apply {
            component = ComponentName("com.google.android.gms", "com.google.android.gms.gcm.GcmDiagnostics")
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        return runCatching {
            context.startActivity(intent)
            true
        }.getOrElse { false }
    }

    private fun createApkInstallSession(file: File): Int {
        val context = FluxoraApplication.getAppContext()
        val installer = context.packageManager.packageInstaller
        val params = PackageInstaller.SessionParams(
            PackageInstaller.SessionParams.MODE_FULL_INSTALL,
        ).apply {
            setAppPackageName(context.packageName)
            setSize(file.length())
        }
        val sessionId = installer.createSession(params)
        try {
            installer.openSession(sessionId).use { session ->
                file.inputStream().use { input ->
                    session.openWrite("base.apk", 0, file.length()).use { output ->
                        input.copyTo(output)
                        session.fsync(output)
                    }
                }
                val statusIntent = Intent(
                    context,
                    io.fluxora.app.receivers.ApkInstallStatusReceiver::class.java,
                ).setAction("io.fluxora.app.action.INSTALL_STATUS")
                    .putExtra(PackageInstaller.EXTRA_SESSION_ID, sessionId)
                val flags = PendingIntent.FLAG_UPDATE_CURRENT or
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                        PendingIntent.FLAG_MUTABLE
                    } else {
                        0
                    }
                val callback = PendingIntent.getBroadcast(
                    context,
                    sessionId,
                    statusIntent,
                    flags,
                )
                session.commit(callback.intentSender)
            }
            return sessionId
        } catch (error: Exception) {
            installer.abandonSession(sessionId)
            throw error
        }
    }

    private fun updateExcludeFromRecents(value: Boolean): Boolean = runCatching {
        // The transient control task never represents the normal app in Recents.
        if (activityRef?.get() is QuickControlActivity) return@runCatching true
        activityRef?.get()?.intent?.let { intent ->
            intent.flags = if (value) intent.flags or Intent.FLAG_ACTIVITY_EXCLUDE_FROM_RECENTS
                else intent.flags and Intent.FLAG_ACTIVITY_EXCLUDE_FROM_RECENTS.inv()
        }
        val taskId = activityRef?.get()?.taskId ?: cachedTaskId ?: return@runCatching false
        cachedTaskId = taskId
        val am = FluxoraApplication.getAppContext().getSystemService(Context.ACTIVITY_SERVICE) as? ActivityManager
        val task = am?.appTasks?.firstOrNull { task ->
            val taskInfo = task.taskInfo ?: return@firstOrNull false
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                taskInfo.taskId == taskId
            } else {
                @Suppress("DEPRECATION")
                taskInfo.id == taskId
            }
        } ?: return@runCatching false
        task.setExcludeFromRecents(value)
        SessionLifecycle.event("recents_visibility", "hidden=$value")
        true
    }.getOrElse {
        SessionLifecycle.event("recents_visibility_failed", it.javaClass.simpleName)
        false
    }

    fun restoreRecentTaskVisibility() {
        if (taskPreferences.contains("hidden")) {
            updateExcludeFromRecents(taskPreferences.getBoolean("hidden", false))
        }
    }

    private fun getIconSizePx(): Int {
        val density = FluxoraApplication.getAppContext().resources.displayMetrics.density
        return (ICON_SIZE_DP * density).toInt().coerceAtLeast(1)
    }

    private fun drawableToPngBytes(drawable: Drawable, sizePx: Int): ByteArray {
        val bitmap = Bitmap.createBitmap(sizePx, sizePx, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        drawable.setBounds(0, 0, sizePx, sizePx)
        drawable.draw(canvas)
        return java.io.ByteArrayOutputStream().use { outputStream ->
            bitmap.compress(Bitmap.CompressFormat.PNG, 80, outputStream)
            bitmap.recycle()
            outputStream.toByteArray()
        }
    }

    private fun getDefaultIconBytes(): ByteArray? = runCatching {
        drawableToPngBytes(FluxoraApplication.getAppContext().packageManager.defaultActivityIcon, getIconSizePx())
    }.getOrNull()

    private fun isPngBytes(bytes: ByteArray): Boolean {
        if (bytes.size < PNG_MAGIC_SIZE) return false
        val magic = byteArrayOf(0x89.toByte(), 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A)
        return bytes.take(PNG_MAGIC_SIZE).toByteArray().contentEquals(magic)
    }

    private suspend fun getPackageIconBytes(packageName: String, forceRefresh: Boolean = false): ByteArray? =
        withContext(Dispatchers.IO) {
            val pm = FluxoraApplication.getAppContext().packageManager ?: return@withContext null
            runCatching {
                val packageInfo = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    pm.getPackageInfo(packageName, PackageManager.PackageInfoFlags.of(0))
                } else {
                    pm.getPackageInfo(packageName, 0)
                }
                val lastUpdateTime = packageInfo?.lastUpdateTime ?: 0L
                val cacheKey = "${packageName}_${lastUpdateTime}"
                val cacheFile = File(iconCacheDir, cacheKey)

                if (forceRefresh && cacheFile.exists() && (System.currentTimeMillis() - lastUpdateTime) < 24 * 60 * 60 * 1000) {
                    cacheFile.delete()
                }

                if (cacheFile.exists() && cacheFile.length() > 0) {
                    val cachedBytes = cacheFile.readBytes()
                    if (isPngBytes(cachedBytes)) return@withContext cachedBytes
                    cacheFile.delete()
                }

                iconCacheDir.listFiles()?.forEach { if (it.name.startsWith("${packageName}_") && it.name != cacheKey) it.delete() }

                pm.getApplicationIcon(packageName)?.let { drawable ->
                    val bytes = drawableToPngBytes(drawable, getIconSizePx())
                    runCatching { cacheFile.writeBytes(bytes) }
                    return@withContext bytes
                }
            }
            null
        }

    private suspend fun getPackages(forceRefresh: Boolean = false): List<Package> = withContext(Dispatchers.IO) {
        if (forceRefresh) packages.clear()
        if (packages.isNotEmpty()) return@withContext packages
        val pm = FluxoraApplication.getAppContext().packageManager ?: return@withContext emptyList()
        val selfPackageName = FluxoraApplication.getAppContext().packageName

        packages.addAll(pm.getInstalledPackages(0).mapNotNull { packageInfo ->
            val packageName = packageInfo.packageName ?: return@mapNotNull null
            if (packageName == selfPackageName) return@mapNotNull null
            val appInfo = packageInfo.applicationInfo ?: return@mapNotNull null

            val label = runCatching { appInfo.loadLabel(pm).toString() }.getOrDefault(packageName)
            val system = (appInfo.flags and ApplicationInfo.FLAG_SYSTEM) != 0
            val internet = runCatching {
                pm.checkPermission(Manifest.permission.INTERNET, packageName) == PackageManager.PERMISSION_GRANTED
            }.getOrDefault(false)
            val firstInstallTime = packageInfo.firstInstallTime
            val lastUpdateTime = packageInfo.lastUpdateTime.takeIf { it > 0 } ?: firstInstallTime

            Package(packageName, label, system, internet, firstInstallTime, lastUpdateTime)
        })
        packages
    }

    private suspend fun getPackagesToList(forceRefresh: Boolean = false): List<Map<String, Any>> =
        getPackages(forceRefresh).map {
            mapOf(
                "packageName" to it.packageName,
                "label" to it.label,
                "system" to it.system,
                "internet" to it.internet,
                "firstInstallTime" to it.firstInstallTime,
                "lastUpdateTime" to it.lastUpdateTime
            )
        }

    private suspend fun getChinaPackageNamesList(): List<String> =
        getPackages().map { it.packageName }.filter { isChinaPackage(it) }

    private fun cleanIconCache() {
        runCatching {
            iconCacheDir.listFiles()?.takeIf { it.size > CACHE_MAX_FILES }?.let { files ->
                files.sortedBy { it.lastModified() }.take(files.size - CACHE_MAX_FILES).forEach { it.delete() }
            }
        }
    }

    fun requestVpnPermission(callBack: (Boolean) -> Unit) {
        val intent = try {
            VpnService.prepare(FluxoraApplication.getAppContext())
        } catch (e: Exception) {
            callBack(false)
            return
        }
        if (intent == null) {
            callBack(true)
            return
        }
        val activity = activityRef?.get()
        if (activity == null) {
            callBack(false)
            return
        }
        vpnCallBack = callBack
        runCatching {
            activity.startActivityForResult(intent, VPN_PERMISSION_REQUEST_CODE)
        }.onFailure {
            vpnCallBack = null
            callBack(false)
        }
    }

    fun requestNotificationsPermission() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return
        if (isBlockNotification || activityRef?.get() == null) return
        if (ContextCompat.checkSelfPermission(FluxoraApplication.getAppContext(), Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED) return
        activityRef?.get()?.let {
            ActivityCompat.requestPermissions(it, arrayOf(Manifest.permission.POST_NOTIFICATIONS), NOTIFICATION_PERMISSION_REQUEST_CODE)
        }
    }

    suspend fun getText(text: String): String? = withContext(Dispatchers.Default) {
        channel.awaitResult<String>("getText", text)
    }

    private fun isChinaPackage(packageName: String): Boolean =
        chinaPackageCache.getOrPut(packageName) { isChinaPackageInternal(packageName) }

    private fun isChinaPackageInternal(packageName: String): Boolean {
        val context = FluxoraApplication.getAppContext()
        val pm = context.packageManager ?: return false
        if (SKIP_PREFIX_LIST.any { packageName == it || packageName.startsWith("$it.") }) return false
        if (packageName.matches(CHINA_APP_REGEX)) return true
        if (isChinaCertificate(packageName, pm)) return true

        val flags = PackageManager.GET_ACTIVITIES or PackageManager.GET_SERVICES or PackageManager.GET_RECEIVERS or PackageManager.GET_PROVIDERS
        runCatching {
            val packageInfo = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                pm.getPackageInfo(packageName, PackageManager.PackageInfoFlags.of(flags.toLong()))
            } else {
                pm.getPackageInfo(packageName, flags)
            }
            val components = mutableListOf<ComponentInfo>().apply {
                packageInfo.services?.let { addAll(it) }
                packageInfo.activities?.let { addAll(it) }
                packageInfo.receivers?.let { addAll(it) }
                packageInfo.providers?.let { addAll(it) }
            }
            if (components.any { it.name.matches(CHINA_APP_REGEX) }) return true
        }
        return false
    }

    private fun isChinaCertificate(packageName: String, pm: PackageManager): Boolean = runCatching {
        val packageInfo = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            pm.getPackageInfo(packageName, PackageManager.GET_SIGNING_CERTIFICATES)
        } else {
            @Suppress("DEPRECATION")
            pm.getPackageInfo(packageName, PackageManager.GET_SIGNATURES)
        }
        val signatures = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            packageInfo.signingInfo?.apkContentsSigners
        } else {
            @Suppress("DEPRECATION")
            packageInfo.signatures
        }
        signatures?.any { signature ->
            val cert = CertificateFactory.getInstance("X.509")
                .generateCertificate(java.io.ByteArrayInputStream(signature.toByteArray()))
            cert is X509Certificate && (cert.subjectDN.name.contains("C=CN", ignoreCase = true) ||
                cert.subjectDN.name.contains("C=86", ignoreCase = true))
        } == true
    }.getOrDefault(false)

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        detachActivityBinding()
        activityBinding = binding
        activityRef = WeakReference(binding.activity)
        cachedTaskId = binding.activity.taskId
        isActivityAttached = true
        binding.addActivityResultListener(activityResultListener)
        binding.addRequestPermissionsResultListener(permissionResultListener)
        restoreRecentTaskVisibility()
    }

    private fun detachActivityBinding() {
        activityBinding?.removeActivityResultListener(activityResultListener)
        activityBinding?.removeRequestPermissionsResultListener(permissionResultListener)
        activityBinding = null
        isActivityAttached = false
        activityRef = null
        cachedTaskId = null
    }

    override fun onDetachedFromActivityForConfigChanges() {
        // Keep the pending VPN permission result across Activity recreation.
        detachActivityBinding()
    }
    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        onAttachedToActivity(binding)
    }
    override fun onDetachedFromActivity() {
        channel.invokeMethod("exit", activityRef?.get()?.isFinishing == true)
        detachActivityBinding()
        val callback = vpnCallBack
        vpnCallBack = null
        callback?.invoke(false)
    }

    private fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (!isActivityAttached) return false
        if (requestCode != VPN_PERMISSION_REQUEST_CODE) return false
        val granted = resultCode == FlutterActivity.RESULT_OK
        val callback = vpnCallBack
        vpnCallBack = null
        if (granted) GlobalState.initServiceEngine()
        callback?.invoke(granted)
        return true
    }

    private fun onRequestPermissionsResultListener(requestCode: Int, permissions: Array<String>, grantResults: IntArray): Boolean {
        if (!isActivityAttached) return false
        if (requestCode == NOTIFICATION_PERMISSION_REQUEST_CODE) isBlockNotification = true
        return true
    }

    private fun isIgnoringBatteryOptimizations(): Boolean =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val powerManager = FluxoraApplication.getAppContext().getSystemService(android.content.Context.POWER_SERVICE) as? android.os.PowerManager
            powerManager?.isIgnoringBatteryOptimizations(FluxoraApplication.getAppContext().packageName) ?: false
        } else true

    private fun requestIgnoreBatteryOptimizations() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return
        val intent = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
            data = Uri.parse("package:${FluxoraApplication.getAppContext().packageName}")
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        runCatching { FluxoraApplication.getAppContext().startActivity(intent) }
            .onFailure {
                runCatching {
                    FluxoraApplication.getAppContext().startActivity(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS).apply {
                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    })
                }
            }
    }

    private fun hasPackageListPermission(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) return true
        val context = FluxoraApplication.getAppContext()
        val pm = context.packageManager
        return arrayOf("com.android.settings", "com.android.systemui").any { pkg ->
            runCatching {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    pm.getPackageInfo(pkg, PackageManager.PackageInfoFlags.of(0))
                } else {
                    pm.getPackageInfo(pkg, 0)
                }
                true
            }.getOrDefault(false)
        }
    }

    private fun requestPackageListPermission() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) openAppSettings()
    }

    private fun hasCameraPermission(): Boolean =
        ContextCompat.checkSelfPermission(FluxoraApplication.getAppContext(), Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED

    private fun openAppSettings() {
        val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
            data = Uri.parse("package:${FluxoraApplication.getAppContext().packageName}")
        }
        activityRef?.get()?.startActivity(intent) ?: run {
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            FluxoraApplication.getAppContext().startActivity(intent)
        }
    }

    private fun getSelfLastUpdateTime(): Long {
        val context = FluxoraApplication.getAppContext()
        val pm = context.packageManager
        return runCatching {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                pm?.getPackageInfo(context.packageName, PackageManager.PackageInfoFlags.of(0))
            } else {
                pm?.getPackageInfo(context.packageName, 0)
            }?.lastUpdateTime
        }.getOrDefault(0L) ?: 0L
    }
}

package io.fluxora.app

import android.app.UiModeManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.res.Configuration
import android.os.Build
import android.os.Bundle
import android.util.Log
import android.view.HapticFeedbackConstants
import android.view.MotionEvent
import androidx.core.splashscreen.SplashScreen.Companion.installSplashScreen
import io.fluxora.app.plugins.AppPlugin
import io.fluxora.app.plugins.ServicePlugin
import io.fluxora.app.plugins.TilePlugin
import io.fluxora.app.plugins.VpnPlugin
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineGroup
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugins.GeneratedPluginRegistrant
import io.fluxora.app.services.EXTRA_SHOW_SWITCH_CARD
import io.fluxora.app.services.EXTRA_NOTIFICATION_ACTION
import io.fluxora.app.services.notificationControllerAction

class MainActivity : FlutterActivity() {
    companion object {
        private const val MAIN_ENGINE_ID = "fluxora_main_engine"
    }

    private fun isTvDevice(context: Context): Boolean {
        val uiModeManager = context.getSystemService(Context.UI_MODE_SERVICE) as? UiModeManager
        if (uiModeManager?.currentModeType == Configuration.UI_MODE_TYPE_TELEVISION) {
            return true
        }
        val packageManager = context.packageManager
        return packageManager.hasSystemFeature(PackageManager.FEATURE_LEANBACK)
                || packageManager.hasSystemFeature(PackageManager.FEATURE_TELEVISION)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        // 窗口始终透明：正常模式下 Flutter 根节点自己画不透明背景，看起来
        // 和以前完全一样；卡片模式下根节点画透明，桌面就透出来了。
        //
        // 之所以不能只在卡片启动时设：窗口属性只能在窗口创建前定，而"App 已
        // 在后台、点通知切节点"走的是 onNewIntent，那时窗口早就存在了。
        window.setFormat(android.graphics.PixelFormat.TRANSLUCENT)
        window.setBackgroundDrawable(
            android.graphics.drawable.ColorDrawable(android.graphics.Color.TRANSPARENT)
        )
        val isEngineCached = FlutterEngineCache.getInstance().contains(MAIN_ENGINE_ID)
        if (isTvDevice(this) || isEngineCached) {
            setTheme(R.style.NormalTheme)
        } else {
            installSplashScreen()
        }
        super.onCreate(savedInstanceState)
        GlobalState.currentActivity = this
        SessionLifecycle.event("activity_created")
        handleSwitchCardIntent(intent)
    }

    override fun onStop() {
        super.onStop()
        GlobalState.appInBackground = true
        SessionLifecycle.event("activity_stopped", "finishing=$isFinishing")
    }

    override fun onResume() {
        super.onResume()
        GlobalState.appInBackground = false
        GlobalState.currentActivity = this
        GlobalState.getCurrentAppPlugin()?.restoreRecentTaskVisibility()
        SessionLifecycle.event("activity_resumed")
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleSwitchCardIntent(intent)
    }

    /// The notification's switch button launches this activity with an extra.
    /// It is consumed here rather than forwarded from the service, because the
    /// card needs a live UI — and the service has no way to know whether one
    /// exists.
    private fun handleSwitchCardIntent(intent: Intent?) {
        val notificationAction = intent?.notificationControllerAction()
        if (notificationAction != null) {
            intent.removeExtra(EXTRA_NOTIFICATION_ACTION)
            GlobalState.pendingNotificationAction = notificationAction
            GlobalState.flutterEngine?.dartExecutor?.binaryMessenger?.let {
                MethodChannel(it, "vpn").invokeMethod("notificationActionPending", null)
            }
            return
        }
        if (intent?.getBooleanExtra("open_profiles", false) == true) {
            intent.removeExtra("open_profiles")
            GlobalState.pendingNotificationAction = "profiles"
            GlobalState.flutterEngine?.dartExecutor?.binaryMessenger?.let {
                MethodChannel(it, "vpn").invokeMethod("notificationProfiles", null)
            }
            return
        }
        if (intent?.getBooleanExtra(EXTRA_SHOW_SWITCH_CARD, false) != true) return

        // Keep the current activity/engine attached; Dart opens an in-app sheet.
        intent.removeExtra(EXTRA_SHOW_SWITCH_CARD)
        // Recorded rather than posted on a timer: on a cold start the engine is
        // still booting and a fixed delay either fires too early (no handler
        // yet) or too late (user already navigated). Dart pulls it when ready.
        GlobalState.pendingNotificationAction = "switch"
        // 卡片一律浮出，不再判断前后台。
        //
        // 之前用 onStop 判断"是否在后台"，但下拉通知栏只会 pause 不会 stop，
        // 所以 App 明明在后台、通知栏一拉，判断仍然是 false —— 结果卡片被塞进
        // App 界面里显示，关掉还留在 App 里。
        //
        // 通知动作只能从通知栏触发，而通知栏出现时 Activity 必然已 pause，
        // 因此"收到这个 intent"本身就等价于"用户不在 App 界面里"。
        // 卡片模式依赖透明窗口，而透明窗口在复用主引擎时并不成立；这里先
        // 回到"应用内弹卡片"的行为，至少不会黑屏、也不会挡住点击。
        GlobalState.cardOnlyLaunch = false
        // When the app is already in the foreground there is no lifecycle
        // change, so nothing would ever pull the pending action. Push it now;
        // Dart ignores it if it has no navigator yet and pulls it on resume.
        GlobalState.flutterEngine?.dartExecutor?.binaryMessenger?.let { messenger ->
            io.flutter.plugin.common.MethodChannel(messenger, "vpn")
                .invokeMethod("notificationSwitch", null)
        }
    }

    override fun provideFlutterEngine(context: Context): FlutterEngine {
        val engineCache = FlutterEngineCache.getInstance()
        return engineCache.get(MAIN_ENGINE_ID) ?: createAndCacheEngine(context, engineCache)
    }

    private fun createAndCacheEngine(context: Context, cache: FlutterEngineCache): FlutterEngine {
        val app = context.applicationContext as FluxoraApplication
        val options = FlutterEngineGroup.Options(app).apply {
            dartEntrypoint = DartExecutor.DartEntrypoint.createDefault()
        }
        return app.engineGroup.createAndRunEngine(options).apply {
            GeneratedPluginRegistrant.registerWith(this)
            cache.put(MAIN_ENGINE_ID, this)
            GlobalState.flutterEngine = this
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        listOf(VpnPlugin, AppPlugin(), ServicePlugin(), TilePlugin()).forEach { plugin ->
            if (flutterEngine.plugins.get(plugin.javaClass) == null) {
                flutterEngine.plugins.add(plugin)
            }
        }

        setupHapticsChannel(flutterEngine)

        GlobalState.flutterEngine = flutterEngine
    }

    private fun setupHapticsChannel(flutterEngine: FlutterEngine) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "code_forge/haptics")
            .setMethodCallHandler { call, result ->
                // The engine is cached after Activity destruction. Do not
                // capture an Activity in its long-lived method handler.
                val decorView = GlobalState.currentActivity?.window?.decorView
                if (decorView == null) {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                when (call.method) {
                    "handleMove" -> {
                        decorView.performHapticFeedback(
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                                HapticFeedbackConstants.TEXT_HANDLE_MOVE
                            } else {
                                HapticFeedbackConstants.LONG_PRESS
                            }
                        )
                        result.success(null)
                    }
                    "longPress" -> {
                        decorView.performHapticFeedback(HapticFeedbackConstants.LONG_PRESS)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun shouldDestroyEngineWithHost(): Boolean = false

    @Deprecated("Deprecated in Java")
    override fun onBackPressed() {
        val engine = flutterEngine
        if (engine != null) {
            engine.navigationChannel.popRoute()
        } else {
            super.onBackPressed()
        }
    }

    override fun dispatchTouchEvent(ev: MotionEvent?): Boolean {
        return try {
            super.dispatchTouchEvent(ev)
        } catch (e: RuntimeException) {
            if (e.message?.contains("FlutterJNI is not attached to native") == true) {
                Log.w("MainActivity", "Ignore touch event while FlutterJNI is not attached")
                false
            } else {
                throw e
            }
        }
    }

    override fun onDestroy() {
        // `GlobalState.flutterEngine` was only ever assigned (here and in
        // `createAndCacheEngine`), never cleared — so `handleTryDestroy()`'s
        // `flutterEngine == null` gate could never be true after the first
        // launch. The `serviceEngine` therefore outlived the task: its core
        // isolate kept the proxy port and the TUN fd, another proxy app failed
        // to start, and getting a clean exit needed a second kill.
        //
        // Clearing it here is what finally lets a stopped session let go. The
        // engine itself is cached and stays alive on purpose (fast relaunch);
        // only the service engine is torn down, and only when no session is
        // starting or running (see `handleTryDestroy`).
        if (GlobalState.currentActivity == null || GlobalState.currentActivity === this) {
            GlobalState.currentActivity = null
            if (GlobalState.flutterEngine === flutterEngine) GlobalState.flutterEngine = null
        }
        SessionLifecycle.event("activity_destroyed", "finishing=$isFinishing config=$isChangingConfigurations")
        GlobalState.handleTryDestroy()
        super.onDestroy()
    }
}

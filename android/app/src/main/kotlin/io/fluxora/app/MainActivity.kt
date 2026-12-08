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
import io.fluxora.app.extensions.getActionIntent

open class MainActivity : FlutterActivity() {
    protected open val quickControlHost: Boolean = false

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
        // A transparent quick-control host and the normal opaque Activity share
        // one cached engine, Controller and navigation tree.
        GlobalState.currentActivity = this
        val isEngineCached = FlutterEngineCache.getInstance().contains(MAIN_ENGINE_ID)
        if (quickControlHost) {
            setTheme(R.style.TranslucentTheme)
        } else if (isTvDevice(this) || isEngineCached) {
            setTheme(R.style.NormalTheme)
        } else {
            installSplashScreen()
        }
        super.onCreate(savedInstanceState)
        GlobalState.currentActivity = this
        SessionLifecycle.event("activity_created")
        syncQuickControlHost()
        handleSwitchCardIntent(intent)
    }

    override fun onStop() {
        super.onStop()
        if (GlobalState.currentActivity === this) GlobalState.appInBackground = true
        SessionLifecycle.event("activity_stopped", "finishing=$isFinishing")
    }

    override fun onResume() {
        super.onResume()
        GlobalState.appInBackground = false
        GlobalState.currentActivity = this
        syncQuickControlHost()
        GlobalState.getCurrentAppPlugin()?.restoreRecentTaskVisibility()
        SessionLifecycle.event("activity_resumed")
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleSwitchCardIntent(intent)
    }

    private fun syncQuickControlHost() {
        GlobalState.flutterEngine?.dartExecutor?.binaryMessenger?.let {
            MethodChannel(it, "vpn").invokeMethod("quickControlModeChanged", quickControlHost)
        }
    }

    private fun handleSwitchCardIntent(intent: Intent?) {
        if (quickControlHost) return
        val notificationAction = intent?.notificationControllerAction()
        // Compatibility with old notifications and launcher aliases. New
        // notification/shortcut intents target QuickControlActivity directly.
        val tileOpensCard = intent?.action == "android.service.quicksettings.action.QS_TILE_PREFERENCES" &&
            QuickControlEntryActivity.opensQuickControl(this)
        if (tileOpensCard ||
            intent?.getBooleanExtra(EXTRA_SHOW_SWITCH_CARD, false) == true ||
            notificationAction == "quickControl") {
            intent?.removeExtra(EXTRA_SHOW_SWITCH_CARD)
            intent?.removeExtra(EXTRA_NOTIFICATION_ACTION)
            startActivity(getActionIntent("CHANGE"))
            return
        }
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
        }
    }

    override fun detachFromFlutterEngine() {
        super.detachFromFlutterEngine()
        // Flutter does not reattach an evicted Activity on resume. Retiring the
        // old UI host lets the next launcher request attach a fresh Activity to
        // the cached engine instead of revealing an empty, unresponsive view.
        // Activity destruction does not own VPN/Service teardown.
        finish()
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
        val wasCurrentHost = GlobalState.currentActivity === this
        val retainedEngine = GlobalState.flutterEngine
        if (GlobalState.currentActivity == null || wasCurrentHost) {
            GlobalState.currentActivity = null
            if (GlobalState.flutterEngine === flutterEngine) GlobalState.flutterEngine = null
        }
        SessionLifecycle.event("activity_destroyed", "finishing=$isFinishing config=$isChangingConfigurations")
        GlobalState.handleTryDestroy()
        super.onDestroy()
        if (wasCurrentHost && quickControlHost) {
            retainedEngine?.dartExecutor?.binaryMessenger?.let {
                MethodChannel(it, "vpn").invokeMethod("quickControlModeChanged", false)
            }
        }
    }
}

package io.fluxora.app

import android.app.Application
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.ActivityInfo
import android.content.pm.PackageManager
import io.fluxora.app.plugins.VpnPlugin
import io.fluxora.app.services.NOTIFICATION_ACTION_ACTIVITY
import io.fluxora.app.services.notificationControllerAction
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.android.FlutterActivityLaunchConfigs.BackgroundMode
import io.flutter.embedding.android.RenderMode
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.junit.After
import org.junit.Assert.*
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config
import org.robolectric.annotation.Implementation
import org.robolectric.annotation.Implements

/** Host contracts only: no JNI, real Core, VPN or Flutter engine is started. */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34], application = Application::class)
class QuickControlHostTest {
    private val context get() = RuntimeEnvironment.getApplication()

    @After fun clearHost() { GlobalState.currentActivity = null }

    @Test fun tileLongPressUsesOneRouterForEveryLauncherIcon() {
        val pm = context.packageManager
        val intent = Intent("android.service.quicksettings.action.QS_TILE_PREFERENCES")
            .setPackage(context.packageName)
        for (style in LauncherIcons.styles) for (dark in listOf(false, true)) {
            LauncherIcons.set(context, style, dark)
            val targets = pm.queryIntentActivities(intent, PackageManager.MATCH_DEFAULT_ONLY)
            assertEquals(1, targets.size)
            val info = targets.single().activityInfo
            assertEquals(QuickControlEntryActivity::class.java.name, info.name)
            assertTrue(info.exported)
            assertTrue(info.flags and ActivityInfo.FLAG_EXCLUDE_FROM_RECENTS != 0)
            assertEquals(R.style.TranslucentTheme, info.theme)
        }
    }

    @Test fun tileLongPressDefaultsToCardAndCanSwitchToTheMainApp() {
        context.getSharedPreferences(
            QuickControlEntryActivity.PREFERENCES,
            Context.MODE_PRIVATE,
        ).edit().clear().commit()
        val card = Robolectric.buildActivity(QuickControlEntryActivity::class.java)
            .create().get()
        assertEquals(QuickControlActivity::class.java.name,
            shadowOf(card).nextStartedActivity.component?.className)
        assertTrue(card.isFinishing)

        GlobalState.currentActivity = Robolectric.buildActivity(MainActivity::class.java).get()
        assertEquals(true, call("setTileLongPressQuickControl", false))
        GlobalState.currentActivity = null
        val app = Robolectric.buildActivity(QuickControlEntryActivity::class.java)
            .create().get()
        val intent = shadowOf(app).nextStartedActivity
        assertEquals(NOTIFICATION_ACTION_ACTIVITY, intent.component?.className)
        assertEquals(MainActivity::class.java.name,
            context.packageManager.getActivityInfo(intent.component!!, 0).targetActivity)
        assertTrue(app.isFinishing)
        GlobalState.currentActivity = Robolectric.buildActivity(MainActivity::class.java).get()
        assertEquals(true, call("setTileLongPressQuickControl", true))
        assertTrue(QuickControlEntryActivity.opensQuickControl(context))
        assertEquals(RunState.STOP, GlobalState.currentRunState)
        assertNull(shadowOf(context).nextStartedService)
    }

    @Test fun quickControlKeepsItsTransientTransparentHost() {
        val pm = context.packageManager
        val info = pm.getActivityInfo(ComponentName(context, QuickControlActivity::class.java), 0)
        assertTrue(info.flags and ActivityInfo.FLAG_EXCLUDE_FROM_RECENTS != 0)
        assertEquals(ActivityInfo.LAUNCH_SINGLE_INSTANCE, info.launchMode)
        assertEquals(R.style.TranslucentTheme, info.theme)
        val host = Robolectric.buildActivity(QuickControlActivity::class.java).get()
        assertEquals(BackgroundMode.transparent, host.backgroundMode)
        assertEquals(RenderMode.texture, host.renderMode)
        assertFalse(host.shouldDestroyEngineWithHost())
    }

    @Test fun openApplicationLeavesTheCardForAnEnabledMainEntryWithoutChangingVpn() {
        LauncherIcons.set(context, "aqua", true)
        val quick = Robolectric.buildActivity(QuickControlActivity::class.java).get()
        GlobalState.currentActivity = quick
        assertEquals(true, call("openApplication"))
        val intent = shadowOf(quick).nextStartedActivity
        assertEquals(NOTIFICATION_ACTION_ACTIVITY, intent.component?.className)
        assertEquals(MainActivity::class.java.name,
            context.packageManager.getActivityInfo(intent.component!!, 0).targetActivity)
        assertTrue(intent.flags and Intent.FLAG_ACTIVITY_NEW_TASK != 0)
        assertTrue(intent.flags and Intent.FLAG_ACTIVITY_SINGLE_TOP != 0)
        assertNull(intent.notificationControllerAction())
        // Keep the card until the new host attaches; do not flash the opaque UI
        // into the transparent host or destroy the cached Flutter engine.
        assertFalse(quick.shouldDestroyEngineWithHost())
        assertEquals(RunState.STOP, GlobalState.currentRunState)
        assertNull(shadowOf(context).nextStartedService)
        GlobalState.currentActivity = null
        assertEquals(false, call("openApplication"))
    }

    @Test fun repeatedHostReadsAreStableAndCannotCloseTheMainApp() {
        val quick = Robolectric.buildActivity(QuickControlActivity::class.java).get()
        val main = Robolectric.buildActivity(MainActivity::class.java).get()
        GlobalState.currentActivity = quick
        repeat(5) { assertEquals(true, call("isCardOnlyLaunch")) }
        assertEquals(true, call("closeCardActivity"))
        assertTrue(quick.isFinishing)
        GlobalState.currentActivity = main
        assertEquals(false, call("isCardOnlyLaunch"))
        assertEquals(false, call("closeCardActivity"))
        assertFalse(main.isFinishing)
        assertEquals(RunState.STOP, GlobalState.currentRunState)
        assertNull(shadowOf(context).nextStartedService)
    }

    @Test
    @Config(shadows = [DetachedFlutterHostShadow::class])
    fun engineEvictionRetiresTheOldHostWithoutDestroyingTheCachedEngine() {
        // The superclass detach is isolated from JNI. Exercise the app's
        // response to eviction, which otherwise leaves an empty resumed host.
        val main = Robolectric.buildActivity(MainActivity::class.java).get()
        val quick = Robolectric.buildActivity(QuickControlActivity::class.java).get()
        for (host in listOf(main, quick)) {
            assertFalse(host.isFinishing)
            host.detachFromFlutterEngine()
            assertTrue(host.isFinishing)
            assertFalse(host.shouldDestroyEngineWithHost())
        }
        assertNull(shadowOf(context).nextStartedService)
    }

    private fun call(method: String): Any? {
        return call(method, null)
    }

    private fun call(method: String, arguments: Any?): Any? {
        var value: Any? = null
        VpnPlugin.onMethodCall(MethodCall(method, arguments), object : MethodChannel.Result {
            override fun success(result: Any?) { value = result }
            override fun error(code: String, message: String?, details: Any?) { fail("$code: $message") }
            override fun notImplemented() { fail("Method not implemented: $method") }
        })
        return value
    }
}

@Implements(FlutterActivity::class, isInAndroidSdk = false)
class DetachedFlutterHostShadow : org.robolectric.shadows.ShadowActivity() {
    @Implementation fun detachFromFlutterEngine() = Unit
}

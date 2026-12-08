package io.fluxora.app

import android.app.Application
import android.app.Activity
import android.app.ActivityManager
import android.content.Context
import android.content.Intent
import android.app.PendingIntent
import io.fluxora.app.services.FluxoraService
import io.fluxora.app.services.FluxoraVpnService
import io.fluxora.app.services.EXTRA_NOTIFICATION_ACTION
import io.fluxora.app.services.buildControllerActionIntent
import io.fluxora.app.services.NOTIFICATION_ACTION_ACTIVITY
import io.fluxora.app.services.notificationControllerAction
import io.fluxora.app.plugins.AppPlugin
import io.fluxora.app.plugins.VpnPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.PluginRegistry
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.Deferred
import org.junit.Assert.*
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Robolectric
import org.robolectric.Shadows.shadowOf
import org.robolectric.shadows.ShadowAppTask
import org.robolectric.annotation.Config
import org.robolectric.annotation.Implementation
import org.robolectric.annotation.Implements
import org.robolectric.util.ReflectionHelpers
import java.lang.reflect.Proxy

/** Executes GlobalState with Android shadows; never loads JNI or starts a VPN. */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34], manifest = Config.NONE, application = Application::class,
    shadows = [StoppedVpnShadow::class])
class RecentsLifecycleTest {
    @Before
    fun setUp() {
        val app = FluxoraApplication()
        ReflectionHelpers.callInstanceMethod<Unit>(app, "attachBaseContext",
            ReflectionHelpers.ClassParameter.from(Context::class.java, RuntimeEnvironment.getApplication()))
        ReflectionHelpers.setStaticField(FluxoraApplication::class.java, "instance", app)
        app.getSharedPreferences("vpn_state", Context.MODE_PRIVATE).edit().clear().commit()
        GlobalState.flutterEngine = null
        GlobalState.isSmartStopped = false
        GlobalState.updateIsStopping(false)
        ReflectionHelpers.setStaticField(GlobalState::class.java, "currentRunState", RunState.STOP)
        ReflectionHelpers.setStaticField(GlobalState::class.java, "requestedRunning", false)
        ReflectionHelpers.setStaticField(GlobalState::class.java, "hasDeferredIntent", false)
        StoppedVpnShadow.calls = 0
    }

    @Test
    fun recentsRemovalDoesNotStopEitherService() {
        ReflectionHelpers.setStaticField(GlobalState::class.java, "currentRunState", RunState.START)
        Robolectric.buildService(FluxoraService::class.java).get().onTaskRemoved(null)
        Robolectric.buildService(FluxoraVpnService::class.java).get().onTaskRemoved(null)
        assertEquals(RunState.START, GlobalState.currentRunState)
        assertEquals(0, StoppedVpnShadow.calls)
    }

    @Test
    fun notificationControllerActionsOpenUiDirectly() {
        val service = Robolectric.buildService(FluxoraService::class.java).get()
        val pending = service.buildControllerActionIntent("reset", 103,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        assertTrue(shadowOf(pending).isActivity)
        val intent = shadowOf(pending).savedIntent
        assertEquals(NOTIFICATION_ACTION_ACTIVITY, intent.component?.className)
        assertEquals("reset", intent.getStringExtra(EXTRA_NOTIFICATION_ACTION))
        assertEquals("reset", intent.notificationControllerAction())
        val external = Intent(service, MainActivity::class.java)
            .putExtra(EXTRA_NOTIFICATION_ACTION, "reset")
        assertNull(external.notificationControllerAction())
        assertEquals(0, StoppedVpnShadow.calls)
    }

    @Test
    fun explicitStopCancelsPendingStartImmediately() {
        ReflectionHelpers.setStaticField(GlobalState::class.java, "currentRunState", RunState.PENDING)
        ReflectionHelpers.setStaticField(GlobalState::class.java, "requestedRunning", true)
        ReflectionHelpers.setStaticField(GlobalState::class.java, "hasDeferredIntent", true)
        GlobalState.handleStop(skipDebounce = true)
        assertEquals(1, StoppedVpnShadow.calls)
        assertFalse(ReflectionHelpers.getStaticField<Boolean>(GlobalState::class.java, "requestedRunning"))
        assertFalse(ReflectionHelpers.getStaticField<Boolean>(GlobalState::class.java, "hasDeferredIntent"))
    }

    @Test
    fun explicitStopIsNotDroppedByToggleDebounce() {
        ReflectionHelpers.setStaticField(GlobalState::class.java, "currentRunState", RunState.PENDING)
        ReflectionHelpers.setStaticField(GlobalState::class.java, "lastToggleAt", android.os.SystemClock.elapsedRealtime())
        GlobalState.handleStop()
        assertEquals(1, StoppedVpnShadow.calls)
    }

    @Test
    fun explicitStopClearsSmartResumeAndPersistedRunningEvenIfAlreadyStopped() {
        GlobalState.isSmartStopped = true
        FluxoraApplication.getAppContext().getSharedPreferences("vpn_state", Context.MODE_PRIVATE)
            .edit().putBoolean("was_running", true).commit()
        GlobalState.handleStop(skipDebounce = true)
        assertEquals(1, StoppedVpnShadow.calls)
        assertFalse(GlobalState.isSmartStopped)
        assertFalse(GlobalState.wasRunningBeforeRestart())
    }

    @Test
    fun activityOwnerCanDisappearWhileEstablishedSessionKeepsEngineOwnership() {
        ReflectionHelpers.setStaticField(GlobalState::class.java, "currentRunState", RunState.START)
        GlobalState.handleTryDestroy()
        assertEquals(RunState.START, GlobalState.currentRunState)
        assertEquals(0, StoppedVpnShadow.calls)
    }

    @Test
    @Config(shadows = [DestroyEngineShadow::class])
    fun smartPausedSessionRetainsEngineWhenItsActivityDisappears() {
        DestroyEngineShadow.calls = 0
        GlobalState.isSmartStopped = true
        GlobalState.handleTryDestroy()
        assertEquals(0, DestroyEngineShadow.calls)
        GlobalState.isSmartStopped = false
        GlobalState.handleTryDestroy()
        assertEquals(1, DestroyEngineShadow.calls)
    }

    @Test
    fun configurationReattachMovesPermissionListenerToNewActivity() {
        val plugin = AppPlugin()
        val first = BindingProbe(Robolectric.buildActivity(Activity::class.java).get())
        val second = BindingProbe(Robolectric.buildActivity(Activity::class.java).get())
        plugin.onAttachedToActivity(first.binding)
        assertEquals(1, first.results.size)
        plugin.onDetachedFromActivityForConfigChanges()
        plugin.onReattachedToActivityForConfigChanges(second.binding)
        assertEquals(0, first.results.size)
        assertEquals(1, second.results.size)
        assertEquals(0, first.permissions.size)
        assertEquals(1, second.permissions.size)
        var granted: Boolean? = null
        ReflectionHelpers.setField(plugin, "vpnCallBack", { value: Boolean -> granted = value })
        assertTrue(second.results.single().onActivityResult(1001, Activity.RESULT_CANCELED, null))
        assertEquals(false, granted)
    }

    @Test
    fun hidingAndRestoringOnlyChangesTheOwnedTaskAndNeverStopsVpn() {
        val activity = Robolectric.buildActivity(Activity::class.java).get()
        val owned = ShadowAppTask.newInstance()
        val other = ShadowAppTask.newInstance()
        shadowOf(owned).setTaskInfo(ActivityManager.RecentTaskInfo().apply { taskId = activity.taskId })
        shadowOf(other).setTaskInfo(ActivityManager.RecentTaskInfo().apply { taskId = activity.taskId + 1 })
        shadowOf(activity.getSystemService(ActivityManager::class.java)).setAppTasks(listOf(other, owned))
        val plugin = AppPlugin()
        plugin.onAttachedToActivity(BindingProbe(activity).binding)
        val prefs = FluxoraApplication.getAppContext().getSharedPreferences("recent_task", Context.MODE_PRIVATE)
        for (running in listOf(RunState.STOP, RunState.START, RunState.PENDING)) {
            ReflectionHelpers.setStaticField(GlobalState::class.java, "currentRunState", running)
            for (hidden in listOf(true, false, true, false)) {
                prefs.edit().putBoolean("hidden", hidden).commit()
                plugin.restoreRecentTaskVisibility()
                assertEquals(hidden, shadowOf(owned).isExcludedFromRecents)
                assertFalse(shadowOf(other).isExcludedFromRecents)
                assertFalse(shadowOf(owned).isFinishedAndRemoved)
                assertEquals(running, GlobalState.currentRunState)
            }
        }
        assertEquals(0, StoppedVpnShadow.calls)
    }

    @Test
    fun mainAppRecentsPreferenceDoesNotExposeTheTransientControlTask() {
        val activity = Robolectric.buildActivity(QuickControlActivity::class.java).get()
        val owned = ShadowAppTask.newInstance()
        shadowOf(owned).setTaskInfo(ActivityManager.RecentTaskInfo().apply { taskId = activity.taskId })
        owned.setExcludeFromRecents(true)
        shadowOf(activity.getSystemService(ActivityManager::class.java)).setAppTasks(listOf(owned))
        val prefs = FluxoraApplication.getAppContext().getSharedPreferences("recent_task", Context.MODE_PRIVATE)
        prefs.edit().putBoolean("hidden", false).commit()
        val plugin = AppPlugin()
        plugin.onAttachedToActivity(BindingProbe(activity).binding)
        plugin.restoreRecentTaskVisibility()
        assertTrue(shadowOf(owned).isExcludedFromRecents)
        assertFalse(prefs.getBoolean("hidden", true))
        assertEquals(0, StoppedVpnShadow.calls)
    }

    @Test
    @Config(shadows = [DeniedTaskManager::class])
    fun rejectedTaskQueryReturnsFailureWithoutCrashingOrStoppingVpn() {
        val plugin = AppPlugin()
        plugin.onAttachedToActivity(BindingProbe(Robolectric.buildActivity(Activity::class.java).get()).binding)
        val applied = ReflectionHelpers.callInstanceMethod<Boolean>(plugin, "updateExcludeFromRecents",
            ReflectionHelpers.ClassParameter.from(Boolean::class.javaPrimitiveType!!, true))
        assertFalse(applied)
        assertEquals(0, StoppedVpnShadow.calls)
    }
}

@Implements(ActivityManager::class)
class DeniedTaskManager {
    @Implementation fun getAppTasks(): List<ActivityManager.AppTask> = throw SecurityException("fixture task unavailable")
}

@Implements(GlobalState::class, isInAndroidSdk = false)
class DestroyEngineShadow {
    companion object { var calls = 0 }
    @Implementation fun destroyServiceEngine() { calls++ }
}

private class BindingProbe(private val activity: Activity) {
    val results = mutableListOf<PluginRegistry.ActivityResultListener>()
    val permissions = mutableListOf<PluginRegistry.RequestPermissionsResultListener>()
    val binding = Proxy.newProxyInstance(
        ActivityPluginBinding::class.java.classLoader,
        arrayOf(ActivityPluginBinding::class.java),
    ) { _, method, args ->
        when (method.name) {
            "getActivity" -> activity
            "getLifecycle" -> Any()
            "addActivityResultListener" -> { results.add(args!![0] as PluginRegistry.ActivityResultListener); null }
            "removeActivityResultListener" -> { results.remove(args!![0]); null }
            "addRequestPermissionsResultListener" -> { permissions.add(args!![0] as PluginRegistry.RequestPermissionsResultListener); null }
            "removeRequestPermissionsResultListener" -> { permissions.remove(args!![0]); null }
            else -> null
        }
    } as ActivityPluginBinding
}

@Implements(VpnPlugin::class, isInAndroidSdk = false)
class StoppedVpnShadow {
    companion object { var calls = 0 }

    @Implementation
    fun handleStop(force: Boolean): Deferred<Unit> {
        calls++
        return CompletableDeferred(Unit)
    }
}

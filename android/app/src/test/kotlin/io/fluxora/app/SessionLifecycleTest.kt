package io.fluxora.app

import android.app.ActivityManager
import android.app.Application
import android.app.ApplicationExitInfo
import android.content.Context
import io.fluxora.app.plugins.ServicePlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.junit.Assert.*
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config
import org.robolectric.util.ReflectionHelpers

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34], manifest = Config.NONE, application = Application::class)
class SessionLifecycleTest {
    private val context get() = FluxoraApplication.getAppContext()
    private val prefs get() = context.getSharedPreferences("vpn_state", Context.MODE_PRIVATE)

    @Before
    fun setUp() {
        val app = FluxoraApplication()
        ReflectionHelpers.callInstanceMethod<Unit>(app, "attachBaseContext",
            ReflectionHelpers.ClassParameter.from(Context::class.java, RuntimeEnvironment.getApplication()))
        ReflectionHelpers.setStaticField(FluxoraApplication::class.java, "instance", app)
        ReflectionHelpers.setStaticField(SessionLifecycle::class.java, "initialized", false)
        prefs.edit().clear().commit()
    }

    private fun previousExit(reason: Int, timestamp: Long, process: String = context.packageName) {
        val info = ReflectionHelpers.callConstructor(ApplicationExitInfo::class.java)
        ReflectionHelpers.callInstanceMethod<Unit>(info, "setProcessName",
            ReflectionHelpers.ClassParameter.from(String::class.java, process))
        ReflectionHelpers.callInstanceMethod<Unit>(info, "setReason",
            ReflectionHelpers.ClassParameter.from(Int::class.javaPrimitiveType!!, reason))
        ReflectionHelpers.callInstanceMethod<Unit>(info, "setTimestamp",
            ReflectionHelpers.ClassParameter.from(Long::class.javaPrimitiveType!!, timestamp))
        shadowOf(context.getSystemService(ActivityManager::class.java)).addApplicationExitInfo(info)
    }

    @Test
    fun systemUserStopOverridesStaleRunningFlagAcrossProcessRecreation() {
        prefs.edit().putBoolean("was_running", true).commit()
        previousExit(ApplicationExitInfo.REASON_USER_REQUESTED, 1000L)
        assertFalse(SessionLifecycle.automaticStartAllowed())
        assertFalse(GlobalState.wasRunningBeforeRestart())
        ReflectionHelpers.setStaticField(SessionLifecycle::class.java, "initialized", false)
        assertFalse(SessionLifecycle.automaticStartAllowed())
        SessionLifecycle.explicitStart()
        assertTrue(SessionLifecycle.automaticStartAllowed())
        ReflectionHelpers.setStaticField(SessionLifecycle::class.java, "initialized", false)
        assertTrue(SessionLifecycle.automaticStartAllowed()) // old history cannot undo new intent
    }

    @Test
    fun crashOrLowMemoryDoesNotPretendToBeAUserStop() {
        previousExit(ApplicationExitInfo.REASON_LOW_MEMORY, 1000L)
        prefs.edit().putBoolean("was_running", true).commit()
        assertTrue(SessionLifecycle.automaticStartAllowed())
        assertTrue(GlobalState.wasRunningBeforeRestart())
    }

    @Test
    fun providerProcessExitDoesNotOverrideMainProcessEvidence() {
        previousExit(ApplicationExitInfo.REASON_USER_REQUESTED, 2000L, context.packageName + ":background")
        previousExit(ApplicationExitInfo.REASON_CRASH, 1000L)
        assertTrue(SessionLifecycle.automaticStartAllowed())
    }

    @Test
    fun explicitRevokeBlocksRecoveryUntilAnExplicitStart() {
        SessionLifecycle.explicitStop("vpn_revoked")
        ReflectionHelpers.setStaticField(SessionLifecycle::class.java, "initialized", false)
        assertFalse(SessionLifecycle.automaticStartAllowed())
        SessionLifecycle.explicitStart()
        assertTrue(SessionLifecycle.automaticStartAllowed())
    }

    @Test
    fun serviceChannelReturnsTheNativeRecoveryDecision() {
        SessionLifecycle.explicitStop("disconnect")
        var value: Any? = null
        ServicePlugin().onMethodCall(MethodCall("automaticStartAllowed", null), object : MethodChannel.Result {
            override fun success(result: Any?) { value = result }
            override fun error(code: String, message: String?, details: Any?) { fail(code) }
            override fun notImplemented() { fail("Channel not implemented") }
        })
        assertEquals(false, value)
    }
}

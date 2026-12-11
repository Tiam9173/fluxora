package io.fluxora.app

import android.app.Application
import android.app.LocaleManager
import android.content.Context
import android.os.Build
import android.os.LocaleList
import android.app.NotificationChannel
import android.app.NotificationManager
import android.view.LayoutInflater
import android.view.View
import android.widget.TextView
import android.util.AtomicFile
import java.io.File
import java.nio.file.Files
import java.nio.file.StandardCopyOption
import io.fluxora.app.plugins.AppPlugin
import io.fluxora.app.services.FluxoraService
import io.fluxora.app.services.createFluxoraNotificationBuilder
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.runBlocking
import org.junit.Assert.*
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config
import org.robolectric.annotation.Implementation
import org.robolectric.annotation.Implements
import org.robolectric.util.ReflectionHelpers

/** Locale changes exercise native UI only; no Flutter engine or VPN is started. */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [28, 34], manifest = Config.NONE, application = Application::class,
    shadows = [AndroidAtomicRenameShadow::class])
class AppLocaleTest {
    private val context get() = RuntimeEnvironment.getApplication()

    @Before
    fun setUp() {
        AtomicFile(File(context.filesDir, "app_locale")).delete()
        context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE).edit().clear().commit()
        RuntimeEnvironment.setQualifiers("en")
        val app = FluxoraApplication()
        ReflectionHelpers.callInstanceMethod<Unit>(app, "attachBaseContext",
            ReflectionHelpers.ClassParameter.from(Context::class.java, context))
        ReflectionHelpers.setStaticField(FluxoraApplication::class.java, "instance", app)
        GlobalState.notificationLabels = null
    }

    private fun select(locale: String): Any? {
        var result: Any? = null
        AppPlugin().onMethodCall(MethodCall("setAppLocale", mapOf("locale" to locale)),
            object : MethodChannel.Result {
                override fun success(value: Any?) { result = value }
                override fun error(code: String, message: String?, details: Any?) { result = code }
                override fun notImplemented() { result = "NOT_IMPLEMENTED" }
            })
        return result
    }

    @Test
    fun backgroundEngineReadsTheCurrentResolvedLocale() {
        for ((saved, expected) in listOf(
            "en" to "en", "zh_CN" to "zh-CN", "zh_TC" to "zh-TW",
            "ja" to "ja", "ko" to "ko", "ru" to "ru", "fa" to "fa"
        )) {
            assertEquals(true, select(saved))
            var current: Any? = null
            AppPlugin().onMethodCall(MethodCall("getAppLocale", null),
                object : MethodChannel.Result {
                    override fun success(value: Any?) { current = value }
                    override fun error(code: String, message: String?, details: Any?) { fail(code) }
                    override fun notImplemented() { fail("getAppLocale not implemented") }
                })
            assertEquals(expected, current)
        }
        assertNull(shadowOf(context).nextStartedService)
    }

    @Test
    fun selectedLanguageReachesNotificationEvenBeforeFlutterPushesLabels() = runBlocking {
        assertEquals(true, select("ja"))
        val service = Robolectric.buildService(FluxoraService::class.java).get()
        val notification = service.createFluxoraNotificationBuilder().build()
        assertEquals("停止", notification.actions[0].title.toString())
        assertEquals("切り替え", notification.actions[1].title.toString())
        assertNull(shadowOf(context).nextStartedService)
    }

    @Test
    fun anOldLabelMapCannotOverrideTheNewLanguage() = runBlocking {
        assertEquals(true, select("ru"))
        GlobalState.notificationLabels = mapOf("stop" to "停止", "switch" to "切换", "reset" to "重置")
        val service = Robolectric.buildService(FluxoraService::class.java).get()
        val notification = service.createFluxoraNotificationBuilder().build()
        assertEquals("Остановить", notification.actions[0].title.toString())
        assertEquals("Сменить", notification.actions[1].title.toString())
    }

    @Test
    fun traditionalAliasesPersistAndSynchronizeAndroidAppLocale() {
        for (tag in listOf("zh_TC", "zh_TW", "zh-HK", "zh-MO", "zh-Hant-HK")) {
            assertEquals(true, select(tag))
            assertEquals("zh-TW", AppLocale.selection(context))
            if (Build.VERSION.SDK_INT >= 33) {
                assertEquals("zh-TW", context.getSystemService(LocaleManager::class.java)
                    .applicationLocales.toLanguageTags())
            }
        }
    }

    @Test
    fun systemSelectionClearsAndroidOverrideAndKeepsTheSentinel() {
        assertEquals(true, select("fa-IR"))
        assertEquals(true, select("system"))
        assertEquals("system", AppLocale.selection(context))
        if (Build.VERSION.SDK_INT >= 33) {
            assertEquals(LocaleList.getEmptyLocaleList(), context.getSystemService(LocaleManager::class.java)
                .applicationLocales)
        }
        assertNull(shadowOf(context).nextStartedService)
    }

    @Test
    fun unsupportedInputDoesNotReplaceTheSavedLanguage() {
        assertEquals(true, select("ko"))
        assertEquals("INVALID_LOCALE", select("not-a-locale"))
        assertEquals("ko", AppLocale.selection(context))
    }

    @Test
    fun aFreshContextReadsThePersistedSelectionWithoutFlutterOrACachedLabel() {
        select("ja")
        val fresh = context.createPackageContext(context.packageName, 0)
        assertEquals("接続済み", AppLocale.text(fresh, R.string.core_connected))
        assertFalse(GlobalState.isServiceEngineRunning())
    }

    @Test
    fun coldNativeEntryMigratesTheLegacyConfigWithoutChangingOtherSettings() {
        val legacy = """{"appSetting":{"locale":"zh_TC","autoRun":false},"profiles":[{"name":"User profile"}]}"""
        val preferences = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        preferences.edit().putString("flutter.config", legacy).commit()
        assertEquals("已連線", AppLocale.text(context, R.string.core_connected))
        assertEquals(legacy, preferences.getString("flutter.config", null))
        assertEquals("zh-TW", AppLocale.selection(context))
    }

    @Test
    fun malformedLegacyConfigFallsBackWithoutOverwritingTheConfig() {
        val preferences = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        preferences.edit().putString("flutter.config", "{invalid").commit()
        assertEquals("system", AppLocale.selection(context))
        assertEquals("{invalid", preferences.getString("flutter.config", null))
    }

    @Test
    fun systemChangesAffectOnlyTheSystemSelection() {
        select("ko")
        RuntimeEnvironment.setQualifiers("ru")
        assertEquals("연결됨", AppLocale.text(context, R.string.core_connected))
        select("system")
        assertEquals("Подключено", AppLocale.text(context, R.string.core_connected))
        RuntimeEnvironment.setQualifiers("ja")
        AppLocale.onConfigurationChanged(context)
        assertEquals("接続済み", AppLocale.text(context, R.string.core_connected))
    }

    @Test
    fun everyLocaleLoadsNativeActionsAndCardLayoutWithoutEnglishFallback() {
        val expected = mapOf("en" to "Close", "zh_CN" to "关闭", "zh_TC" to "關閉",
            "ja" to "閉じる", "ko" to "닫기", "ru" to "Закрыть", "fa" to "بستن")
        for ((locale, close) in expected) {
            select(locale)
            val localized = AppLocale.context(context)
            val layout = LayoutInflater.from(localized).inflate(R.layout.activity_switch_card, null)
            assertEquals(locale, close, layout.findViewById<TextView>(R.id.btn_close).text.toString())
            assertFalse(localized.getString(R.string.switch_card_service_stopped).isBlank())
        }
    }

    @Test
    fun russianCountsUseTheirPluralForms() {
        select("ru")
        val resources = AppLocale.context(context).resources
        assertEquals("Group · 1 узел", resources.getQuantityString(R.plurals.switch_card_group_nodes, 1, "Group", 1))
        assertEquals("Group · 2 узла", resources.getQuantityString(R.plurals.switch_card_group_nodes, 2, "Group", 2))
        assertEquals("Group · 5 узлов", resources.getQuantityString(R.plurals.switch_card_group_nodes, 5, "Group", 5))
    }

    @Test
    fun persianUsesRtlWhilePreservingLatinNodeNames() {
        select("fa")
        assertEquals(View.LAYOUT_DIRECTION_RTL, AppLocale.context(context).resources.configuration.layoutDirection)
        val wrapped = AppLocale.displayName(context, "node.example:443")
        assertTrue(wrapped.contains("node.example:443"))
        assertNotEquals("node.example:443", wrapped)
        assertTrue(AppLocale.text(context, R.string.notification_selected_node, wrapped).contains(wrapped))
    }

    @Test
    fun changingLanguageRenamesExistingChannelsWithoutChangingImportance() {
        val manager = context.getSystemService(NotificationManager::class.java)
        manager.createNotificationChannel(NotificationChannel(GlobalState.NOTIFICATION_CHANNEL,
            "Old channel", NotificationManager.IMPORTANCE_HIGH))
        select("ja")
        val channel = manager.getNotificationChannel(GlobalState.NOTIFICATION_CHANNEL)
        assertEquals("Fluxora サービス", channel.name.toString())
        assertEquals(NotificationManager.IMPORTANCE_HIGH, channel.importance)
    }
}

/** Android rename replaces its target; Windows File.renameTo does not. */
@Implements(AtomicFile::class)
class AndroidAtomicRenameShadow {
    companion object {
        @JvmStatic
        @Implementation(minSdk = 30)
        fun rename(source: File, target: File) {
            Files.move(source.toPath(), target.toPath(),
                StandardCopyOption.ATOMIC_MOVE, StandardCopyOption.REPLACE_EXISTING)
        }
    }
}

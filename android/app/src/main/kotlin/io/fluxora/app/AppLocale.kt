package io.fluxora.app

import android.app.LocaleManager
import android.content.Context
import android.content.res.Configuration
import android.content.res.Resources
import android.os.Build
import android.os.LocaleList
import android.util.AtomicFile
import android.util.Log
import androidx.core.text.BidiFormatter
import io.fluxora.app.plugins.VpnPlugin
import io.fluxora.app.services.refreshNotificationChannelNames
import org.json.JSONObject
import java.io.File
import java.io.FileNotFoundException
import java.io.IOException
import java.io.RandomAccessFile
import java.util.Locale
import java.util.concurrent.CopyOnWriteArraySet

/** Native entry points can start before Dart, so the selection must survive the process. */
object AppLocale {
    const val SYSTEM = "system"
    private var lastResolvedTag: String? = null
    private val listeners = CopyOnWriteArraySet<() -> Unit>()
    private val fileLock = Any()

    internal fun normalize(value: String): String? {
        if (value == SYSTEM) return SYSTEM
        val locale = Locale.forLanguageTag(value.replace('_', '-'))
        return when (locale.language) {
            "zh" -> when {
                locale.script.equals("Hant", true) -> "zh-TW"
                locale.script.equals("Hans", true) -> "zh-CN"
                locale.country.uppercase(Locale.ROOT) in setOf("TC", "TW", "HK", "MO") -> "zh-TW"
                else -> "zh-CN"
            }
            "en", "ja", "ko", "ru", "fa" -> locale.language
            else -> null
        }
    }

    private fun record(context: Context) = AtomicFile(File(context.filesDir, "app_locale"))

    private fun <T> withRecord(context: Context, block: (AtomicFile) -> T): T = synchronized(fileLock) {
        // AtomicFile needs external mutual exclusion: a reader may otherwise
        // remove an in-progress .new file while recovering its prior value.
        RandomAccessFile(File(context.filesDir, "app_locale.lock"), "rw").use { lockFile ->
            lockFile.channel.lock().use { block(record(context)) }
        }
    }

    private fun savedSelection(context: Context): String? = try {
        withRecord(context) { normalize(String(it.readFully(), Charsets.UTF_8)) }
    } catch (_: FileNotFoundException) {
        null
    } catch (error: IOException) {
        Log.w("AppLocale", "Could not read app locale", error)
        null
    }

    fun selection(context: Context): String {
        // FilesProvider also runs in :background. An atomic, tiny record avoids
        // stale SharedPreferences caches in an already running second process.
        savedSelection(context)?.let { return it }
        // Upgrade path for a receiver/service launched before the first Flutter UI.
        val legacy = runCatching {
            val json = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
                .getString("flutter.config", null) ?: return@runCatching null
            JSONObject(json).optJSONObject("appSetting")?.optString("locale")
                ?.let(::normalize)
        }.getOrNull()
        return legacy ?: SYSTEM
    }

    private fun resolvedLocale(context: Context): Locale {
        val selected = selection(context)
        if (selected != SYSTEM) return Locale.forLanguageTag(selected)
        val systemLocales = if (Build.VERSION.SDK_INT >= 33) {
            context.getSystemService(LocaleManager::class.java)?.systemLocales
                ?: Resources.getSystem().configuration.locales
        } else Resources.getSystem().configuration.locales
        for (index in 0 until systemLocales.size()) {
            val tag = normalize(systemLocales[index].toLanguageTag()) ?: continue
            return Locale.forLanguageTag(tag)
        }
        return Locale.ENGLISH
    }

    fun context(base: Context): Context {
        val locale = resolvedLocale(base)
        val configuration = Configuration(base.resources.configuration).apply {
            setLocales(LocaleList(locale))
            setLayoutDirection(locale)
        }
        return base.createConfigurationContext(configuration)
    }

    fun text(context: Context, id: Int, vararg arguments: Any): String =
        AppLocale.context(context).getString(id, *arguments)

    /** Isolate user node/group names from surrounding RTL punctuation without changing their data. */
    fun displayName(context: Context, value: String): String =
        BidiFormatter.getInstance(resolvedLocale(context)).unicodeWrap(value)

    fun set(context: Context, value: String): Boolean {
        val selected = requireNotNull(normalize(value)) { "Unsupported app locale" }
        val changed = selection(context) != selected
        if (savedSelection(context) != selected) {
            withRecord(context) { file ->
                val output = file.startWrite()
                try {
                    output.write(selected.toByteArray(Charsets.UTF_8))
                    file.finishWrite(output)
                    if (String(file.readFully(), Charsets.UTF_8) != selected) {
                        throw IOException("Could not save app locale")
                    }
                } catch (error: Exception) {
                    file.failWrite(output)
                    throw error
                }
            }
        }
        syncPlatform(context, selected)
        refresh(context, changed)
        return changed
    }

    fun initialize(context: Context) {
        syncPlatform(context, selection(context))
        lastResolvedTag = resolvedLocale(context).toLanguageTag()
        context.refreshNotificationChannelNames()
    }

    private fun syncPlatform(context: Context, selected: String) {
        if (Build.VERSION.SDK_INT < 33) return
        val manager = context.getSystemService(LocaleManager::class.java) ?: return
        val locales = if (selected == SYSTEM) LocaleList.getEmptyLocaleList()
            else LocaleList.forLanguageTags(selected)
        if (manager.applicationLocales != locales) manager.applicationLocales = locales
    }

    fun onConfigurationChanged(context: Context) = refresh(context, false)

    private fun refresh(context: Context, force: Boolean) {
        val tag = resolvedLocale(context).toLanguageTag()
        if (!force && lastResolvedTag == tag) return
        lastResolvedTag = tag
        context.refreshNotificationChannelNames()
        // Rebuild display text only. This path never starts/stops the proxy session.
        VpnPlugin.refreshForegroundNotification()
        GlobalState.requestTileUpdate()
        GlobalState.getCurrentAppPlugin()?.refreshLocalizedShortcuts()
        listeners.forEach { it() }
    }

    fun addListener(listener: () -> Unit) { listeners.add(listener) }
    fun removeListener(listener: () -> Unit) { listeners.remove(listener) }
}

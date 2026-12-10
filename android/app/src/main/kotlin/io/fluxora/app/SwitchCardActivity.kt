package io.fluxora.app

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.os.Bundle
import android.os.Build
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.BaseAdapter
import android.widget.LinearLayout
import android.widget.ListView
import android.widget.TextView
import io.fluxora.app.services.EXTRA_SHOW_SWITCH_CARD
import io.fluxora.app.services.NotificationComponentCache
import io.fluxora.app.extensions.getActionIntent
import io.fluxora.app.extensions.wrapAction
import org.json.JSONObject
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.CompletableFuture
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit

/// Legacy native picker. Pinned shortcuts retaining this component forward to
/// the shared quick control; explicit legacy picker launches remain supported.
class SwitchCardActivity : Activity() {
    private class Node(
        val name: String,
        var delay: Int,
        var testing: Boolean,
        var selected: Boolean,
    )

    private class Group(
        val name: String,
        val nodes: MutableList<Node> = mutableListOf(),
        var testUrl: String = "",
        val type: String = "Selector",
        val fixed: String = "",
    )

    private val groups = mutableListOf<Group>()
    private var selectedGroup = 0
    private var mode = "rule"

    private val nodes: MutableList<Node>
        get() = groups.getOrNull(selectedGroup)?.nodes ?: mutableListOf()
    private var adapter: NodeAdapter? = null
    private val io = Executors.newFixedThreadPool(5)

    private lateinit var statusView: TextView
    private val localeChanged: () -> Unit = {
        if (!isFinishing && !isDestroyed) recreate()
    }

    override fun attachBaseContext(newBase: Context) {
        super.attachBaseContext(AppLocale.context(newBase))
    }

    /// 点「订阅」后要先把 App 拉起来、再关自己，见 `btn_profiles`。
    private var closeWhenBackgrounded = false

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT < 33) AppLocale.addListener(localeChanged)
        if (intent.action == wrapAction("CHANGE")) {
            startActivity(getActionIntent("CHANGE"))
            finish()
            return
        }
        setFinishOnTouchOutside(true)
        setContentView(R.layout.activity_switch_card)
        val metrics = resources.displayMetrics
        val width = minOf((440 * metrics.density).toInt(), metrics.widthPixels - (32 * metrics.density).toInt())
        window.setLayout(width, ViewGroup.LayoutParams.WRAP_CONTENT)

        statusView = findViewById(R.id.card_status)
        statusView.setOnClickListener {
            val group = groups.getOrNull(selectedGroup)
            if (group == null) loadNodes()
            else if (group.type in listOf("URLTest", "Fallback") && group.fixed.isNotEmpty()) {
                io.execute {
                    runCatching {
                        request("unlock", mapOf("group" to group.name))
                        loadNodes()
                    }.onFailure { error -> runOnUiThread {
                        statusView.text = errorText(R.string.switch_card_restore_auto_failed, error)
                    } }
                }
            }
        }
        val list = findViewById<ListView>(R.id.node_list)
        list.layoutParams.height = minOf((360 * metrics.density).toInt(),
            (metrics.heightPixels - 260 * metrics.density).toInt().coerceAtLeast((120 * metrics.density).toInt()))
        adapter = NodeAdapter(this)
        list.adapter = adapter
        list.setOnItemClickListener { _, _, position, _ ->
            nodes.getOrNull(position)?.let { select(it) }
        }
        list.setOnItemLongClickListener { _, _, position, _ ->
            nodes.getOrNull(position)?.let { testDelay(it) }
            true
        }

        findViewById<TextView>(R.id.btn_close).setOnClickListener { finish() }
        findViewById<TextView>(R.id.btn_open_app).setOnClickListener { openApp(false) }
        findViewById<TextView>(R.id.btn_profiles).setOnClickListener {
            // 切订阅要重新生成配置，原生卡片做不到 —— 把用户送到 App 里。
            //
            // 这里**不能**紧接着 finish()。卡片是 singleInstance + 独立
            // taskAffinity 的独立任务，finish() 会把整个任务移除；而 MainActivity
            // 此时可能还没 resume（冷启动要建引擎、热启动要切任务）。任务先没了、
            // 新界面还没上来，系统就回到桌面 —— 表现就是「点订阅把 App 退出了」，
            // 进程随后被回收，连带把代理/VPN 服务一起带走。
            //
            // 改成：先把 App 拉起来，等卡片真正让位（onPause）再关自己。
            openApp(true)
        }
        findViewById<TextView>(R.id.btn_test).setOnClickListener { testAll() }
        findViewById<TextView>(R.id.btn_locate).setOnClickListener { locateSelectedNode() }

        loadNodes()
    }

    private fun openApp(profiles: Boolean) {
        runCatching {
            startActivity(Intent(Intent.ACTION_MAIN).apply {
                component = NotificationComponentCache.get(this@SwitchCardActivity)
                addCategory(Intent.CATEGORY_LAUNCHER)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
                if (profiles) putExtra("open_profiles", true)
                else putExtra(EXTRA_SHOW_SWITCH_CARD, true)
            })
            closeWhenBackgrounded = true
        }.onFailure {
            statusView.text = errorText(R.string.switch_card_open_failed, it)
        }
    }

    override fun onStop() {
        super.onStop()
        // 用 onStop 而不是 onPause：A→B 的顺序是 A.onPause → B.onCreate →
        // B.onResume → A.onStop，只有在 onStop 里 App 才真正起来了。
        // 下拉通知栏只会 pause 不会 stop，所以这里不会被误触发。
        if (closeWhenBackgrounded && !isFinishing) finish()
    }

    override fun onDestroy() {
        AppLocale.removeListener(localeChanged)
        io.shutdownNow()
        super.onDestroy()
    }

    private fun request(method: String, arguments: Map<String, String> = emptyMap()): Any? {
        val response = CompletableFuture<Any?>()
        runOnUiThread {
            if (isDestroyed || isFinishing) {
                response.cancel(false)
                return@runOnUiThread
            }
            GlobalState.requestSwitchCard(method, arguments, object : MethodChannel.Result {
                override fun success(result: Any?) { response.complete(result) }
                override fun error(code: String, message: String?, details: Any?) {
                    response.completeExceptionally(IllegalStateException(message ?: code))
                }
                override fun notImplemented() {
                    response.completeExceptionally(IllegalStateException(getString(R.string.switch_card_service_unavailable)))
                }
            })
        }
        val timeout = if (method == "delay") {
            getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
                .getLong("flutter.core_test_timeout", 10_000L).coerceAtLeast(10_000L) + 3_000L
        } else 6_000L
        return response.get(timeout, TimeUnit.MILLISECONDS)
    }

    private fun loadNodes() {
        if (!GlobalState.isServiceEngineRunning() && GlobalState.currentRunState == RunState.STOP) {
            showUnavailable(getString(R.string.switch_card_service_stopped))
            return
        }
        io.execute {
            // 冷启动期间，内核可能还没有发布当前配置的节点。
            var lastError: Exception? = null
            for (attempt in 0 until 8) {
            try {
                val snapshot = SwitchCardSnapshot(request("groups", mapOf(
                    "show-hidden" to showHiddenGroups().toString(),
                )) as String)
                val proxies = snapshot.proxies
                check(snapshot.mode == "direct" || proxies.length() > 0) { getString(R.string.switch_card_service_unavailable) }
                val collected = mutableListOf<Group>()
                for (groupName in snapshot.groupNames) {
                    val group = proxies.optJSONObject(groupName) ?: continue
                    // 只认 Selector 会漏掉 url-test / fallback / load-balance
                    // 这些组 —— 它们同样是"可以切换的组"，只是类型不同。
                    val groupType = group.optString("type")
                    if (groupType == "Direct" || groupType == "Reject") continue
                    if (group.optJSONArray("all") == null) continue
                    val all = group.optJSONArray("all") ?: continue
                    val now = group.optString("now")
                    val entry = Group(groupName, testUrl = group.optString("testUrl"), type = groupType, fixed = group.optString("fixed"))
                    val seen = mutableSetOf<String>()
                    for (i in 0 until all.length()) {
                        val name = all.getString(i)
                        // 同一批节点会出现在多个组里，组内也可能重复 —— 按名字去重，
                        // 否则列表里同一个节点会出现好几次。
                        if (!seen.add(name)) continue
                        val delay = lastDelay(proxies.optJSONObject(name))
                        entry.nodes.add(Node(name, delay, false, name == now))
                    }
                    collected.add(entry)
                }
                val preferred = if (snapshot.mode == "global") "GLOBAL" else readPreferredGroup()
                runOnUiThread {
                    if (isDestroyed || isFinishing) return@runOnUiThread
                    mode = snapshot.mode
                    groups.clear()
                    groups.addAll(collected)
                    val index = groups.indexOfFirst { it.name == preferred }
                    selectedGroup = if (index >= 0) index else 0
                    adapter?.notifyDataSetChanged()
                    renderChips()
                    updateStatus()
                    findViewById<View>(R.id.btn_open_app).visibility = View.GONE
                    findViewById<View>(R.id.node_list).visibility = if (groups.isEmpty()) View.GONE else View.VISIBLE
                    findViewById<TextView>(R.id.btn_test).isEnabled = groups.isNotEmpty()
                    findViewById<TextView>(R.id.btn_locate).isEnabled = groups.isNotEmpty()
                }
                return@execute
            } catch (_: InterruptedException) {
                return@execute
            } catch (e: Exception) {
                lastError = e
                if (attempt < 7) {
                    try {
                        Thread.sleep(250L + attempt * 150L)
                    } catch (_: InterruptedException) {
                        return@execute
                    }
                }
            }
            }
            showUnavailable(errorText(R.string.switch_card_load_failed, lastError))
        }
    }

    private fun showUnavailable(message: String) = runOnUiThread {
        if (isDestroyed || isFinishing) return@runOnUiThread
        statusView.text = message
        findViewById<View>(R.id.node_list).visibility = View.GONE
        findViewById<View>(R.id.btn_open_app).visibility = View.VISIBLE
        findViewById<TextView>(R.id.btn_test).isEnabled = false
        findViewById<TextView>(R.id.btn_locate).isEnabled = false
    }

    private fun errorText(resource: Int, error: Throwable?): String = getString(
        resource, AppLocale.displayName(this, error?.message?.takeIf { it.isNotBlank() }
            ?: getString(R.string.error_unknown)))

    /// Match the application's URL override setting before probing.
    private fun testUrlForCurrentGroup(): String {
        val prefs = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val config = runCatching { JSONObject(prefs.getString("flutter.config", "") ?: "") }.getOrNull()
        return switchCardTestUrl(groups.getOrNull(selectedGroup)?.testUrl, config,
            prefs.getString("flutter.core_test_url", null))
    }

    private fun readPreferredGroup(): String? =
        getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            .getString("flutter.core_group", null)

    private fun showHiddenGroups(): Boolean = runCatching {
        val saved = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            .getString("flutter.config", null) ?: return@runCatching false
        JSONObject(saved).optJSONObject("proxiesStyle")?.optBoolean("showHiddenItems", false) ?: false
    }.getOrDefault(false)

    private fun updateStatus() {
        val group = groups.getOrNull(selectedGroup)
        statusView.text = when {
            mode == "direct" -> getString(R.string.switch_card_direct)
            group == null -> getString(R.string.switch_card_empty)
            group.type in listOf("URLTest", "Fallback") && group.fixed.isNotEmpty() ->
                getString(R.string.switch_card_locked, AppLocale.displayName(this, group.name))
            else -> resources.getQuantityString(R.plurals.switch_card_group_nodes,
                group.nodes.size, AppLocale.displayName(this, group.name), group.nodes.size)
        }
    }

    private fun locateSelectedNode() {
        val position = nodes.indexOfFirst { it.selected }
        if (position < 0) {
            statusView.text = getString(R.string.switch_card_no_selection)
            return
        }
        val list = findViewById<ListView>(R.id.node_list)
        list.smoothScrollToPositionFromTop(position, list.height / 3, 280)
        list.announceForAccessibility(getString(R.string.switch_card_selected,
            AppLocale.displayName(this, nodes[position].name)))
    }

    /// 分组切换用一排横向 chips：节点会同时出现在多个组里，平铺展开必然重复。
    private fun renderChips() {
        val row = findViewById<LinearLayout>(R.id.group_chips)
        row.removeAllViews()
        val density = resources.displayMetrics.density
        for ((index, group) in groups.withIndex()) {
            val chip = TextView(this)
            chip.text = group.name
            chip.isSelected = index == selectedGroup
            chip.isFocusable = true
            chip.textSize = 13f
            chip.minHeight = (48 * density).toInt()
            chip.gravity = android.view.Gravity.CENTER
            chip.maxLines = 1
            chip.ellipsize = android.text.TextUtils.TruncateAt.END
            chip.maxWidth = (140 * density).toInt()
            chip.setPadding(
                (12 * density).toInt(),
                (6 * density).toInt(),
                (12 * density).toInt(),
                (6 * density).toInt(),
            )
            chip.setTextColor(
                getColor(
                    if (index == selectedGroup) R.color.switch_card_text
                    else R.color.switch_card_sub,
                ),
            )
            if (index == selectedGroup) {
                chip.background = getDrawable(R.drawable.bg_chip_selected)
            }
            chip.setOnClickListener {
                if (selectedGroup != index) {
                    selectedGroup = index
                    adapter?.notifyDataSetChanged()
                    renderChips()
                    updateStatus()
                }
            }
            val params = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT,
                LinearLayout.LayoutParams.WRAP_CONTENT,
            )
            params.marginEnd = (6 * density).toInt()
            row.addView(chip, params)
        }
    }

    /// 节点历史的最后一条就是上次测得的延迟。
    private fun lastDelay(detail: JSONObject?): Int {
        val history = detail?.optJSONArray("history") ?: return -2
        if (history.length() == 0) return -2
        val delay = history.optJSONObject(history.length() - 1)?.optInt("delay", 0) ?: 0
        return if (delay in 1..65534) delay else -1
    }

    private fun testAll() {
        val current = nodes.toList()
        if (current.isEmpty()) return
        statusView.text = getString(R.string.switch_card_testing)
        for (node in current) testDelay(node)
    }

    private fun testDelay(node: Node) {
        if (node.testing) return
        val groupName = groups.getOrNull(selectedGroup)?.name ?: return
        node.testing = true
        val testUrl = testUrlForCurrentGroup()
        runOnUiThread { adapter?.notifyDataSetChanged() }
        io.execute {
            val value = try {
                (request("delay", mapOf("node" to node.name, "url" to testUrl, "group" to groupName)) as? Number)
                    ?.toInt() ?: -1
            } catch (e: Exception) {
                -1
            }
            runOnUiThread {
                node.delay = value
                node.testing = false
                adapter?.notifyDataSetChanged()
                if (nodes.none { it.testing }) updateStatus()
            }
        }
    }

    private fun select(node: Node) {
        val group = groups.getOrNull(selectedGroup) ?: return
        if (group.type !in listOf("Selector", "URLTest", "Fallback")) {
            statusView.text = getString(R.string.switch_card_automatic)
            return
        }
        io.execute {
            try {
                request("select", mapOf("group" to group.name, "node" to node.name))
                runOnUiThread { finish() }
            } catch (e: Exception) {
                runOnUiThread { statusView.text = errorText(R.string.switch_card_select_failed, e) }
            }
        }
    }

    private inner class NodeAdapter(private val context: Context) : BaseAdapter() {
        override fun getCount() = nodes.size
        override fun getItem(position: Int) = nodes[position]
        override fun getItemId(position: Int) = position.toLong()

        override fun getView(position: Int, convertView: View?, parent: ViewGroup?): View {
            val view = convertView
                ?: LayoutInflater.from(context).inflate(R.layout.item_switch_node, parent, false)
            val node = nodes[position]
            view.isSelected = node.selected
            val name = view.findViewById<TextView>(R.id.node_name)
            val delay = view.findViewById<TextView>(R.id.node_delay)

            // 当前选中的节点加对勾前缀：列表里没有别的视觉层级，靠这个区分。
            name.text = if (node.selected) "✓ ${node.name}" else node.name
            name.contentDescription = if (node.selected)
                context.getString(R.string.switch_card_selected, AppLocale.displayName(context, node.name))
                else node.name
            name.setTextColor(context.getColor(R.color.switch_card_text))

            when {
                node.testing -> {
                    delay.text = "…"
                    delay.setTextColor(context.getColor(R.color.switch_card_sub))
                }
                node.delay < 0 -> {
                    delay.text = if (node.delay == -2) "" else context.getString(R.string.switch_card_unavailable)
                    delay.setTextColor(context.getColor(R.color.switch_card_sub))
                }
                else -> {
                    delay.text = context.getString(R.string.switch_card_delay, node.delay)
                    delay.setTextColor(
                        when {
                            node.delay < 200 -> Color.parseColor("#3BA55D")
                            node.delay < 500 -> Color.parseColor("#D9A03A")
                            else -> Color.parseColor("#D9534F")
                        },
                    )
                }
            }
            return view
        }
    }
}

package io.fluxora.app

import org.json.JSONObject

/** The service supplies an ordered array; JSONObject.keys() is not UI order. */
internal class SwitchCardSnapshot(payload: String) {
    private val data = JSONObject(payload)
    val mode: String = data.getString("mode").also {
        require(it in setOf("rule", "global", "direct")) { "Unknown routing mode" }
    }
    val proxies: JSONObject = data.getJSONObject("proxies")
    val groupNames: List<String> = data.getJSONArray("groupNames").let { names ->
        List(names.length()) { names.getString(it) }
    }
}

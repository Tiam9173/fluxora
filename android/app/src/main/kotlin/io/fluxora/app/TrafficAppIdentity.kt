package io.fluxora.app

/** No addresses or requests; UID includes Android's user/profile namespace. */
internal object TrafficAppIdentity {
    data class Package(val name: String, val installedAt: Long)
    data class Identity(val key: String, val name: String, val status: String)

    fun resolve(uid: Int, packages: List<Package>): Identity? {
        if (uid < 0 || packages.isEmpty() || packages.size > 16 ||
            packages.any { it.name.isBlank() || it.name.length > 200 || it.installedAt <= 0 }) return null
        val sorted = packages.distinctBy { it.name }.sortedBy { it.name }
        val key = "$uid:" + sorted.joinToString("|") { "${it.name}@${it.installedAt}" }
        return if (sorted.size == 1) Identity(key, sorted.single().name, "package")
        else Identity(key, "UID $uid (${sorted.size})", "shared")
    }
}

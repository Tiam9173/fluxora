package io.fluxora.app

import org.junit.Assert.*
import org.junit.Test

class TrafficAppIdentityTest {
    private val one = TrafficAppIdentity.Package("test.one", 100)
    @Test fun invalidAndMissingSourcesStayUnknown() {
        assertNull(TrafficAppIdentity.resolve(-1, listOf(one)))
        assertNull(TrafficAppIdentity.resolve(10001, emptyList()))
        assertNull(TrafficAppIdentity.resolve(10001, listOf(one.copy(installedAt = 0))))
    }
    @Test fun sharedUidDoesNotGuessFirstPackage() {
        val two = TrafficAppIdentity.Package("test.two", 200)
        val a = TrafficAppIdentity.resolve(10001, listOf(one, two))!!
        assertEquals("shared", a.status)
        assertEquals(a, TrafficAppIdentity.resolve(10001, listOf(two, one)))
        assertFalse(a.name.contains("test.one"))
    }
    @Test fun reinstallAndWorkProfileDoNotMerge() {
        val a = TrafficAppIdentity.resolve(10001, listOf(one))!!
        assertNotEquals(a.key, TrafficAppIdentity.resolve(10001, listOf(one.copy(installedAt = 500)))!!.key)
        assertNotEquals(a.key, TrafficAppIdentity.resolve(110001, listOf(one))!!.key)
        assertNotEquals(a.key, TrafficAppIdentity.resolve(10001, listOf(one.copy(name = "test.new")))!!.key)
    }
}

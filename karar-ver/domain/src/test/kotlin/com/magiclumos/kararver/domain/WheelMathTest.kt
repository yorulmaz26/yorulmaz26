package com.magiclumos.kararver.domain

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

class WheelMathTest {
    @Test
    fun `target rotation lands the chosen slice under the pointer`() {
        for (count in 2..12) for (index in 0 until count) {
            for (start in listOf(0f, 37f, 721.5f, -90f)) {
                val target = WheelMath.targetRotation(start, index, count, fullSpins = 4)
                assertEquals(index, WheelMath.indexAtPointer(target, count), "count=$count index=$index start=$start")
                assertTrue(target - start >= 4 * 360f)
                assertTrue(target - start < 5 * 360f)
            }
        }
    }
}

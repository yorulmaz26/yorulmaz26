package com.magiclumos.kararver.domain

/**
 * Çark geometrisi. Gösterge en üstte (saat 12 yönünde) sabittir. Çark [rotation] derece
 * saat yönünde döndürüldüğünde dilim i'nin merkezi, en üst noktaya göre
 * `rotation + (i + 0.5) * sweep` derecededir.
 */
object WheelMath {

    fun sweep(count: Int): Float {
        require(count > 0)
        return 360f / count
    }

    /**
     * [current] dönüşünden başlayıp en az [fullSpins] tam tur atarak, dilim [index]'in
     * merkezini göstergenin altına getiren hedef dönüş açısı.
     */
    fun targetRotation(current: Float, index: Int, count: Int, fullSpins: Int = 5): Float {
        require(count > 0 && index in 0 until count)
        val sweep = sweep(count)
        val desired = mod360(-(index + 0.5f) * sweep)
        val delta = mod360(desired - mod360(current))
        return current + fullSpins * 360f + delta
    }

    /** Verilen dönüşte göstergenin altında kalan dilimin indeksi. */
    fun indexAtPointer(rotation: Float, count: Int): Int {
        val sweep = sweep(count)
        val angle = mod360(-rotation)
        return (angle / sweep).toInt().coerceIn(0, count - 1)
    }

    fun mod360(value: Float): Float {
        val r = value % 360f
        return if (r < 0f) r + 360f else r
    }
}

package com.magiclumos.kararver.domain

import java.security.SecureRandom

/**
 * Rastgelelik kaynağı. Seçim algoritması bu arayüze bağlıdır; böylece üretimde kriptografik
 * olarak güçlü [SecureRandomSource], testlerde ise deterministik bir kaynak kullanılabilir.
 */
fun interface RandomSource {
    /** 0 (dahil) ile [bound] (hariç) arasında tekdüze dağılımlı bir tam sayı döndürür. */
    fun nextInt(bound: Int): Int
}

/** Üretim kaynağı: [SecureRandom] tekdüze dağılım verir (modulo sapması yoktur). */
class SecureRandomSource(private val random: SecureRandom = SecureRandom()) : RandomSource {
    override fun nextInt(bound: Int): Int {
        require(bound > 0) { "bound pozitif olmalı" }
        return random.nextInt(bound)
    }
}

/** Testler için tohumlu, tekrarlanabilir kaynak. */
class SeededRandomSource(seed: Long) : RandomSource {
    private val random = java.util.Random(seed)
    override fun nextInt(bound: Int): Int {
        require(bound > 0) { "bound pozitif olmalı" }
        return random.nextInt(bound)
    }
}

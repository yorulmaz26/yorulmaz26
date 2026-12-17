package com.magiclumos.bugunneoldu.domain

import java.io.File
import java.time.LocalDate

/**
 * Zaman kapsülü kuralları (tek yerde):
 *  - Açılma tarihi oluşturulurken en erken YARIN olabilir.
 *  - Açılma gününe kadar kapsül "mühürlü"dür: içerik gösterilmez ve düzenlenemez; yalnızca açılma tarihi
 *    başka bir gelecek tarihe alınabilir veya kapsül silinebilir.
 *  - Açılma günü geldiğinde içerik okunabilir; açılmış kapsül düzenlenemez (bir anı olarak korunur), silinebilir.
 */
data class TimeCapsule(
    val id: String,
    val title: String,
    /** Mühürlüyken UI katmanına boş gelir; içerik yalnızca açıldıktan sonra doldurulur. */
    val message: String,
    val photo: File?,
    val openDate: LocalDate,
    val createdAt: Long,
    val openedAt: Long?,
    val isOpen: Boolean,
) {
    val hasPhoto: Boolean get() = photo != null

    companion object {
        fun isOpenOn(openDate: LocalDate, today: LocalDate): Boolean = !today.isBefore(openDate)
        fun earliestOpenDate(today: LocalDate): LocalDate = today.plusDays(1)
        fun isValidOpenDate(openDate: LocalDate, today: LocalDate): Boolean = openDate.isAfter(today)
    }
}

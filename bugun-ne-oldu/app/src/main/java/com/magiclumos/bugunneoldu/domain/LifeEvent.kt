package com.magiclumos.bugunneoldu.domain

import androidx.annotation.StringRes
import com.magiclumos.bugunneoldu.R
import java.io.File
import java.time.LocalDate
import java.time.MonthDay
import java.time.Year

enum class EventCategory(val key: String, val emoji: String, @StringRes val labelRes: Int) {
    BIRTHDAY("BIRTHDAY", "🎂", R.string.event_cat_birthday),
    GRADUATION("GRADUATION", "🎓", R.string.event_cat_graduation),
    NEW_JOB("NEW_JOB", "💼", R.string.event_cat_new_job),
    MOVING("MOVING", "🏠", R.string.event_cat_moving),
    TRAVEL("TRAVEL", "✈️", R.string.event_cat_travel),
    CELEBRATION("CELEBRATION", "🎉", R.string.event_cat_celebration),
    OTHER("OTHER", "⭐", R.string.event_cat_other),
    CUSTOM("CUSTOM", "🏷️", R.string.event_cat_custom);

    companion object {
        val selectable = entries.filter { it != CUSTOM }
        fun fromKey(key: String?): EventCategory = entries.firstOrNull { it.key == key } ?: OTHER
    }
}

enum class Recurrence { NONE, YEARLY;
    companion object {
        fun fromKey(key: String?): Recurrence = entries.firstOrNull { it.name == key } ?: NONE
    }
}

data class CustomCategory(val id: String, val name: String)

/**
 * Önemli yaşam olayı. Tarih bir takvim günüdür (LocalDate); saat dilimi değişse de aynı gün kalır.
 *
 * Yıllık tekrar kuralı: olay, kendi tarihinden SONRAKİ her yıl aynı ay-günde "yıl dönümü" olarak görünür.
 * 29 Şubat'taki olaylar artık yıl olmayan yıllarda 28 Şubat'ta gösterilir. Olay tarihinden önceki yıllarda görünmez.
 */
data class LifeEvent(
    val id: String,
    val title: String,
    val description: String,
    val date: LocalDate,
    val category: EventCategory,
    val customCategory: CustomCategory?,
    val recurrence: Recurrence,
    val cover: File?,
    val createdAt: Long,
) {
    /** Belirtilen yıldaki tekrar tarihi; yıllık değilse veya olay o yıldan sonra ise null (asıl yıl hariç). */
    fun anniversaryIn(year: Int): LocalDate? {
        if (recurrence != Recurrence.YEARLY || year <= date.year) return null
        return anniversaryDate(MonthDay.from(date), year)
    }

    /** [day] gününde bu olay görünür mü: asıl tarih veya yıllık tekrar. */
    fun occursOn(day: LocalDate): Boolean = day == date || anniversaryIn(day.year) == day

    /** [day] gününe denk gelen tekrar kaçıncı yıl dönümü (asıl tarihte 0). */
    fun yearsSince(day: LocalDate): Int = day.year - date.year

    /** [from]..[to] (dahil) aralığındaki bütün görünme günleri. */
    fun occurrencesBetween(from: LocalDate, to: LocalDate): List<LocalDate> {
        val out = ArrayList<LocalDate>()
        if (!date.isBefore(from) && !date.isAfter(to)) out += date
        if (recurrence == Recurrence.YEARLY) {
            for (y in maxOf(from.year, date.year + 1)..to.year) {
                val d = anniversaryDate(MonthDay.from(date), y)
                if (!d.isBefore(from) && !d.isAfter(to)) out += d
            }
        }
        return out
    }

    companion object {
        fun anniversaryDate(md: MonthDay, year: Int): LocalDate =
            if (md.monthValue == 2 && md.dayOfMonth == 29 && !Year.isLeap(year.toLong())) LocalDate.of(year, 2, 28)
            else md.atYear(year)
    }
}

/** Takvimde/ana sayfada belirli bir güne düşen olay görünümü. */
data class EventOccurrence(val event: LifeEvent, val date: LocalDate) {
    val isAnniversary: Boolean get() = date != event.date
    val years: Int get() = event.yearsSince(date)
}

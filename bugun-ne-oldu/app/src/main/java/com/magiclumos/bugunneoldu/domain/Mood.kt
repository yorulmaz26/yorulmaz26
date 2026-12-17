package com.magiclumos.bugunneoldu.domain

import androidx.annotation.StringRes
import com.magiclumos.bugunneoldu.R

/**
 * Ruh hâli seçenekleri. [key] veritabanına ve yedek dosyasına yazılan kalıcı anahtardır;
 * enum adı veya sırası değişse bile kayıtlı veriler bozulmaz.
 */
enum class Mood(val key: String, val emoji: String, @StringRes val labelRes: Int) {
    VERY_HAPPY("very_happy", "😄", R.string.mood_very_happy),
    HAPPY("happy", "🙂", R.string.mood_happy),
    PEACEFUL("peaceful", "😌", R.string.mood_peaceful),
    NORMAL("normal", "😐", R.string.mood_normal),
    TIRED("tired", "😴", R.string.mood_tired),
    SAD("sad", "😢", R.string.mood_sad),
    STRESSED("stressed", "😣", R.string.mood_stressed),
    EXCITED("excited", "🤩", R.string.mood_excited),
    GRATEFUL("grateful", "🙏", R.string.mood_grateful);

    companion object {
        fun fromKey(key: String?): Mood? = key?.let { k -> entries.firstOrNull { it.key == k } }
    }
}

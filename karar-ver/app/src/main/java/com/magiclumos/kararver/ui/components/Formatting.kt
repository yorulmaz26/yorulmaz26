package com.magiclumos.kararver.ui.components

import java.text.DateFormat
import java.util.Date
import java.util.Locale

/** Cihaz diline göre tarih-saat biçimi (çoklu dile hazır). */
fun formatDateTime(epochMillis: Long, locale: Locale = Locale.getDefault()): String =
    DateFormat.getDateTimeInstance(DateFormat.MEDIUM, DateFormat.SHORT, locale).format(Date(epochMillis))

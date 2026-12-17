package com.magiclumos.kararver.ui.home

import androidx.annotation.StringRes
import com.magiclumos.kararver.R

/** Hazır hızlı başlangıç şablonları: genel ve tarafsız; marka veya yaşam tercihi dayatmaz. */
enum class QuickTemplate(@StringRes val title: Int, @StringRes val items: Int, val compare: Boolean = false) {
    FOOD(R.string.tpl_food, R.string.tpl_food_options),
    ACTIVITY(R.string.tpl_activity, R.string.tpl_activity_options),
    ORDER(R.string.tpl_order, R.string.tpl_order_options),
    PURCHASE(R.string.tpl_compare_purchase, R.string.tpl_compare_purchase_criteria, compare = true),
}

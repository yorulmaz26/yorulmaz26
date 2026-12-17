package com.magiclumos.kararver.ui.home

import android.content.res.Resources
import androidx.annotation.StringRes
import com.magiclumos.kararver.R
import com.magiclumos.kararver.data.db.DecisionCategory
import com.magiclumos.kararver.data.db.TemplateKind
import com.magiclumos.kararver.data.repo.CriterionDraft
import com.magiclumos.kararver.data.repo.TemplateDraft
import com.magiclumos.kararver.domain.OptionText

/**
 * Hazır şablonlar: genel ve tarafsız; belirli ürün/marka veya yaşam tercihi dayatmaz.
 * Metinler kaynak dosyasındadır (çoklu dil). Ölçüt satırlarına karşılık gelen ağırlık ve gruplar burada.
 */
enum class QuickTemplate(
    @StringRes val title: Int,
    @StringRes val items: Int,
    val category: DecisionCategory,
    val kind: TemplateKind,
    val weights: List<Int> = emptyList(),
    @StringRes val groups: List<Int?> = emptyList(),
) {
    FOOD(R.string.tpl_food, R.string.tpl_food_options, DecisionCategory.DAILY, TemplateKind.QUICK_PICK),
    ACTIVITY(R.string.tpl_activity, R.string.tpl_activity_options, DecisionCategory.HOBBY, TemplateKind.QUICK_PICK),
    ORDER(R.string.tpl_order, R.string.tpl_order_options, DecisionCategory.DAILY, TemplateKind.QUICK_PICK),
    PURCHASE(
        R.string.tpl_compare_purchase, R.string.tpl_compare_purchase_criteria, DecisionCategory.SHOPPING, TemplateKind.COMPARE,
        weights = listOf(4, 4, 5, 3), groups = listOf(R.string.grp_cost, R.string.grp_quality, R.string.grp_need, R.string.grp_quality),
    ),
    COURSE(
        R.string.tpl_course, R.string.tpl_course_criteria, DecisionCategory.EDUCATION_WORK, TemplateKind.COMPARE,
        weights = listOf(4, 3, 5, 3), groups = listOf(R.string.grp_cost, R.string.grp_time, R.string.grp_quality, R.string.grp_time),
    ),
    TRIP(
        R.string.tpl_trip, R.string.tpl_trip_criteria, DecisionCategory.TRAVEL, TemplateKind.COMPARE,
        weights = listOf(4, 3, 4, 3), groups = listOf(R.string.grp_cost, R.string.grp_time, R.string.grp_experience, R.string.grp_comfort),
    ),
    PROS_CONS(R.string.tpl_pros_cons, R.string.tpl_pros_cons_options, DecisionCategory.OTHER, TemplateKind.PROS_CONS),
    ;

    val compare: Boolean get() = kind == TemplateKind.COMPARE

    fun toDraft(res: Resources): TemplateDraft {
        val lines = OptionText.parseLines(res.getString(items))
        return TemplateDraft(
            name = res.getString(title),
            category = category,
            kind = kind,
            options = if (kind == TemplateKind.COMPARE) emptyList() else lines,
            criteria = if (kind == TemplateKind.COMPARE) {
                lines.mapIndexed { i, n -> CriterionDraft(n, weights.getOrElse(i) { 3 }, groups.getOrNull(i)?.let(res::getString)) }
            } else emptyList(),
        )
    }
}

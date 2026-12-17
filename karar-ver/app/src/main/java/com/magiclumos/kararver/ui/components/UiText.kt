package com.magiclumos.kararver.ui.components

import android.annotation.SuppressLint
import android.content.Context
import androidx.annotation.PluralsRes
import androidx.annotation.StringRes
import androidx.compose.runtime.Composable
import androidx.compose.ui.platform.LocalContext

/** ViewModel'de bağlamsız tutulan, UI'da çözülen metin (tekil veya çoğul kaynak). */
data class UiText(
    /** @StringRes veya (quantity varsa) @PluralsRes */
    val id: Int,
    val args: List<Any> = emptyList(),
    /** null değilse [id] bir plurals kaynağıdır. */
    val quantity: Int? = null,
) {
    @SuppressLint("ResourceType")
    fun resolve(context: Context): String = if (quantity != null) {
        context.resources.getQuantityString(id, quantity, *args.toTypedArray())
    } else {
        context.getString(id, *args.toTypedArray())
    }

    @Composable
    fun resolve(): String = resolve(LocalContext.current)

    companion object {
        fun string(@StringRes id: Int, args: List<Any> = emptyList()) = UiText(id, args)
        fun plural(@PluralsRes id: Int, quantity: Int, args: List<Any>) = UiText(id, args, quantity)
    }
}

package com.magiclumos.bugunneoldu.ui.navigation

import androidx.compose.runtime.staticCompositionLocalOf

/**
 * Fotoğraf seçici, dosya seçici gibi sistem ekranlarını açmadan önce çağrılır;
 * bu ekranlardan dönüşte uygulama kilidi yeniden sorulmaz.
 */
val LocalLockSuppressor = staticCompositionLocalOf<() -> Unit> { {} }

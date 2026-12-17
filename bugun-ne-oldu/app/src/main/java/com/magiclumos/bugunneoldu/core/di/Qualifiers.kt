package com.magiclumos.bugunneoldu.core.di

import javax.inject.Qualifier

/** Ekran kapansa bile tamamlanması gereken işler (ör. editörden çıkarken son otomatik kayıt). */
@Qualifier
@Retention(AnnotationRetention.BINARY)
annotation class ApplicationScope

@Qualifier
@Retention(AnnotationRetention.BINARY)
annotation class IoDispatcher

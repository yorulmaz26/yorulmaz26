package com.magiclumos.bugunneoldu.ui.navigation

import kotlinx.serialization.Serializable

@Serializable data object HomeRoute
@Serializable data object CalendarRoute
@Serializable data object MemoriesRoute
@Serializable data object ProfileRoute

/** [entryId] null ise yeni kayıt; [dateEpochDay] yeni kaydın tarihi (varsayılan bugün). */
@Serializable data class EditorRoute(val entryId: String? = null, val dateEpochDay: Long? = null)
@Serializable data class EntryDetailRoute(val entryId: String)
@Serializable data class PhotoViewerRoute(val entryId: String, val index: Int)
@Serializable data class VideoPlayerRoute(val mediaId: String)
@Serializable data object PrivacyRoute
@Serializable data object AboutRoute
@Serializable data object DataManagementRoute
@Serializable data object LockSetupRoute

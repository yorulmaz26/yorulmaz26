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
@Serializable data object StatsRoute
@Serializable data object MemoryBookRoute
@Serializable data object DataManagementRoute
@Serializable data object LockSetupRoute

// ---- 2. aşama ----
@Serializable data object CapsulesRoute
@Serializable data object NewCapsuleRoute
@Serializable data class CapsuleDetailRoute(val capsuleId: String)
@Serializable data object EventsRoute
@Serializable data class EventEditorRoute(val eventId: String? = null, val dateEpochDay: Long? = null)
@Serializable data class EventDetailRoute(val eventId: String)
@Serializable data class LinkEntriesRoute(val eventId: String)

// ---- 3. aşama ----
@Serializable data object CloudRoute
@Serializable data object ConflictsRoute
@Serializable data object PremiumRoute
@Serializable data object AiRoute
@Serializable data object ThemeRoute

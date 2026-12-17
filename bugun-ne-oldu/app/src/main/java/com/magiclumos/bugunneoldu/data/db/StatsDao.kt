package com.magiclumos.bugunneoldu.data.db

import androidx.room.Dao
import androidx.room.Query
import java.time.LocalDate
import kotlinx.coroutines.flow.Flow

/** İstatistik için kayıt başına tek satırlık hafif özet (metin ve medya yüklenmez). */
data class StatRow(
    val entryDate: LocalDate,
    val mood: String?,
    val isFavorite: Boolean,
    val hasPhoto: Boolean,
)

@Dao
interface StatsDao {
    /** Taslaklar istatistiğe dahil edilmez. */
    @Query(
        """
        SELECT entryDate, mood, isFavorite,
          EXISTS (SELECT 1 FROM media_attachments m WHERE m.entryId = j.id AND m.mediaType = 'IMAGE') AS hasPhoto
        FROM journal_entries j WHERE isDraft = 0
        """,
    )
    fun observeRows(): Flow<List<StatRow>>
}

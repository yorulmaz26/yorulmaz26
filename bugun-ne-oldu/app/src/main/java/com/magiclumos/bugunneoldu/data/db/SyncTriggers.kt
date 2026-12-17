package com.magiclumos.bugunneoldu.data.db

import androidx.room.RoomDatabase
import androidx.sqlite.db.SupportSQLiteDatabase

/**
 * Yerel değişiklikleri giden kutusuna yazan SQLite tetikleyicileri. Room tetikleyicileri yönetmediği için
 * migration'da ve her açılışta (IF NOT EXISTS) kurulur. Taslaklar senkronlanmaz.
 */
object SyncTriggers {
    const val ENTRY = "entry"
    const val CAPSULE = "capsule"
    const val EVENT = "event"
    const val CATEGORY = "category"
    const val LINK = "link"

    private const val NOW = "CAST(strftime('%s','now') AS INTEGER) * 1000"
    private const val ACTIVE = "(SELECT applying FROM sync_control WHERE id = 1) = 0"

    /**
     * Tetikleyici gövdesindeki "OR REPLACE", dış ifadenin çakışma kuralıyla (Room: OR ABORT) ezilir;
     * bu yüzden önce silinip sonra eklenir.
     */
    private fun upsert(type: String, idExpr: String) =
        "DELETE FROM sync_outbox WHERE entityType = '$type' AND entityId = $idExpr; " +
            "INSERT INTO sync_outbox(entityType, entityId, changedAt) VALUES ('$type', $idExpr, $NOW);"

    val STATEMENTS: List<String> = buildList {
        add("INSERT OR IGNORE INTO sync_control(id, applying) VALUES (1, 0)")
        // Günlük kayıtları (taslak değilse). Taslaktan kayda geçiş UPDATE ile yakalanır.
        add("CREATE TRIGGER IF NOT EXISTS sync_entry_ins AFTER INSERT ON journal_entries WHEN NEW.isDraft = 0 AND $ACTIVE BEGIN ${upsert(ENTRY, "NEW.id")} END")
        add("CREATE TRIGGER IF NOT EXISTS sync_entry_upd AFTER UPDATE ON journal_entries WHEN NEW.isDraft = 0 AND $ACTIVE BEGIN ${upsert(ENTRY, "NEW.id")} END")
        add("CREATE TRIGGER IF NOT EXISTS sync_entry_del AFTER DELETE ON journal_entries WHEN OLD.isDraft = 0 AND $ACTIVE BEGIN ${upsert(ENTRY, "OLD.id")} END")
        // Medya, ait olduğu kaydın parçası olarak gönderilir.
        val draftOf = { col: String -> "(SELECT isDraft FROM journal_entries WHERE id = $col) = 0" }
        add("CREATE TRIGGER IF NOT EXISTS sync_media_ins AFTER INSERT ON media_attachments WHEN ${draftOf("NEW.entryId")} AND $ACTIVE BEGIN ${upsert(ENTRY, "NEW.entryId")} END")
        add("CREATE TRIGGER IF NOT EXISTS sync_media_upd AFTER UPDATE ON media_attachments WHEN ${draftOf("NEW.entryId")} AND $ACTIVE BEGIN ${upsert(ENTRY, "NEW.entryId")} END")
        add("CREATE TRIGGER IF NOT EXISTS sync_media_del AFTER DELETE ON media_attachments WHEN ${draftOf("OLD.entryId")} AND $ACTIVE BEGIN ${upsert(ENTRY, "OLD.entryId")} END")
        for ((table, type) in listOf("time_capsules" to CAPSULE, "life_events" to EVENT, "event_categories" to CATEGORY)) {
            add("CREATE TRIGGER IF NOT EXISTS sync_${type}_ins AFTER INSERT ON $table WHEN $ACTIVE BEGIN ${upsert(type, "NEW.id")} END")
            add("CREATE TRIGGER IF NOT EXISTS sync_${type}_upd AFTER UPDATE ON $table WHEN $ACTIVE BEGIN ${upsert(type, "NEW.id")} END")
            add("CREATE TRIGGER IF NOT EXISTS sync_${type}_del AFTER DELETE ON $table WHEN $ACTIVE BEGIN ${upsert(type, "OLD.id")} END")
        }
        add("CREATE TRIGGER IF NOT EXISTS sync_link_ins AFTER INSERT ON event_entry_links WHEN $ACTIVE BEGIN ${upsert(LINK, "NEW.eventId || '_' || NEW.entryId")} END")
        add("CREATE TRIGGER IF NOT EXISTS sync_link_del AFTER DELETE ON event_entry_links WHEN $ACTIVE BEGIN ${upsert(LINK, "OLD.eventId || '_' || OLD.entryId")} END")
    }

    fun install(db: SupportSQLiteDatabase) {
        STATEMENTS.forEach(db::execSQL)
    }

    /** Yeni kurulumlarda ve her açılışta tetikleyicilerin var olduğunu garanti eder. */
    val callback = object : RoomDatabase.Callback() {
        override fun onOpen(db: SupportSQLiteDatabase) {
            install(db)
        }
    }
}

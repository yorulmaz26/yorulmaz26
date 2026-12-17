package com.magiclumos.kararver.data.db

import android.content.Context
import androidx.room.Database
import androidx.room.Room
import androidx.room.RoomDatabase
import androidx.room.TypeConverter
import androidx.room.TypeConverters
import androidx.room.migration.Migration
import androidx.sqlite.db.SupportSQLiteDatabase

class Converters {
    @TypeConverter fun typeToString(t: DecisionType): String = t.name
    @TypeConverter fun stringToType(s: String): DecisionType = DecisionType.valueOf(s)
    @TypeConverter fun methodToString(m: ResultMethod): String = m.name
    @TypeConverter fun stringToMethod(s: String): ResultMethod = ResultMethod.valueOf(s)
    @TypeConverter fun categoryToString(c: DecisionCategory): String = c.name
    @TypeConverter fun stringToCategory(s: String): DecisionCategory =
        runCatching { DecisionCategory.valueOf(s) }.getOrDefault(DecisionCategory.OTHER)
    @TypeConverter fun statusToString(s: DecisionStatus): String = s.name
    @TypeConverter fun stringToStatus(s: String): DecisionStatus =
        runCatching { DecisionStatus.valueOf(s) }.getOrDefault(DecisionStatus.OPEN)
    @TypeConverter fun kindToString(k: TemplateKind): String = k.name
    @TypeConverter fun stringToKind(s: String): TemplateKind = TemplateKind.valueOf(s)
}

/**
 * v1 → v2: Gelişmiş karar araçları. Mevcut kayıtlar korunur:
 *  - decisions: kategori (OTHER), durum (sonucu/nihai kararı olanlar DECIDED, diğerleri OPEN), günlük alanları
 *  - decision_options.emoji, criteria.groupName/rationale
 *  - yeni tablolar: pros_cons, templates, template_items
 */
val MIGRATION_1_2 = object : Migration(1, 2) {
    override fun migrate(db: SupportSQLiteDatabase) {
        db.execSQL("ALTER TABLE decisions ADD COLUMN category TEXT NOT NULL DEFAULT 'OTHER'")
        db.execSQL("ALTER TABLE decisions ADD COLUMN status TEXT NOT NULL DEFAULT 'OPEN'")
        db.execSQL("ALTER TABLE decisions ADD COLUMN decidedAt INTEGER")
        db.execSQL("ALTER TABLE decisions ADD COLUMN outcomeNote TEXT")
        db.execSQL("ALTER TABLE decisions ADD COLUMN reviewAt INTEGER")
        db.execSQL(
            """
            UPDATE decisions SET status = 'DECIDED', decidedAt = updatedAt
            WHERE finalChoice IS NOT NULL OR EXISTS (SELECT 1 FROM decision_results r WHERE r.decisionId = decisions.id)
            """.trimIndent(),
        )
        db.execSQL("ALTER TABLE decision_options ADD COLUMN emoji TEXT")
        db.execSQL("ALTER TABLE criteria ADD COLUMN groupName TEXT")
        db.execSQL("ALTER TABLE criteria ADD COLUMN rationale TEXT")
        db.execSQL(
            "CREATE TABLE IF NOT EXISTS `pros_cons` (`id` INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, `optionId` INTEGER NOT NULL, " +
                "`kind` TEXT NOT NULL, `text` TEXT NOT NULL, `importance` INTEGER NOT NULL, `position` INTEGER NOT NULL, " +
                "FOREIGN KEY(`optionId`) REFERENCES `decision_options`(`id`) ON UPDATE NO ACTION ON DELETE CASCADE )",
        )
        db.execSQL("CREATE INDEX IF NOT EXISTS `index_pros_cons_optionId` ON `pros_cons` (`optionId`)")
        db.execSQL(
            "CREATE TABLE IF NOT EXISTS `templates` (`id` INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, `name` TEXT NOT NULL, " +
                "`category` TEXT NOT NULL, `kind` TEXT NOT NULL, `createdAt` INTEGER NOT NULL, `updatedAt` INTEGER NOT NULL)",
        )
        db.execSQL(
            "CREATE TABLE IF NOT EXISTS `template_items` (`id` INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, `templateId` INTEGER NOT NULL, " +
                "`itemType` TEXT NOT NULL, `text` TEXT NOT NULL, `weight` INTEGER NOT NULL DEFAULT 3, `groupName` TEXT, `position` INTEGER NOT NULL, " +
                "FOREIGN KEY(`templateId`) REFERENCES `templates`(`id`) ON UPDATE NO ACTION ON DELETE CASCADE )",
        )
        db.execSQL("CREATE INDEX IF NOT EXISTS `index_template_items_templateId` ON `template_items` (`templateId`)")
    }
}

/** SQLite içinde rastgele UUID v4 üretir (mevcut kayıtlara kalıcı kimlik vermek için). */
private const val SQL_UUID =
    "lower(hex(randomblob(4))) || '-' || lower(hex(randomblob(2))) || '-4' || substr(lower(hex(randomblob(2))), 2) || '-' || " +
        "substr('89ab', 1 + (abs(random()) % 4), 1) || substr(lower(hex(randomblob(2))), 2) || '-' || lower(hex(randomblob(6)))"

/**
 * v2 → v3: İsteğe bağlı bulut senkronizasyonu için meta veriler. Mevcut kayıtlar korunur; her kayda
 * benzersiz uuid verilir, syncVersion 0 (henüz gönderilmedi) olur. Senkronizasyon kullanıcı onayı olmadan çalışmaz.
 */
val MIGRATION_2_3 = object : Migration(2, 3) {
    override fun migrate(db: SupportSQLiteDatabase) {
        for (table in listOf("decisions", "templates")) {
            db.execSQL("ALTER TABLE $table ADD COLUMN uuid TEXT NOT NULL DEFAULT ''")
            db.execSQL("ALTER TABLE $table ADD COLUMN syncVersion INTEGER NOT NULL DEFAULT 0")
            db.execSQL("ALTER TABLE $table ADD COLUMN syncedAt INTEGER")
            db.execSQL("UPDATE $table SET uuid = ($SQL_UUID)")
            db.execSQL("CREATE UNIQUE INDEX IF NOT EXISTS `index_${table}_uuid` ON `$table` (`uuid`)")
        }
        db.execSQL(
            "CREATE TABLE IF NOT EXISTS `sync_tombstones` (`collection` TEXT NOT NULL, `uuid` TEXT NOT NULL, " +
                "`version` INTEGER NOT NULL, PRIMARY KEY(`collection`, `uuid`))",
        )
    }
}

/**
 * Şema sürümleri:
 *  - 1: MVP (kararlar, seçenekler, ölçütler, puanlar, sonuçlar)
 *  - 2: Gelişmiş araçlar (karar günlüğü, kategoriler, artı/eksi, şablonlar, ölçüt grupları) — [MIGRATION_1_2]
 *  - 3: Senkronizasyon meta verisi (uuid, syncVersion, syncedAt, sync_tombstones) — [MIGRATION_2_3]
 * Şema JSON'ları app/schemas altında dışa aktarılır; her sürüm artışı için [MIGRATIONS]'a
 * bir Migration eklenir ve MigrationTest ile doğrulanır. Yıkıcı migration KULLANILMAZ.
 */
@Database(
    entities = [
        DecisionEntity::class,
        DecisionOptionEntity::class,
        CriterionEntity::class,
        OptionScoreEntity::class,
        DecisionResultEntity::class,
        ProConEntity::class,
        TemplateEntity::class,
        TemplateItemEntity::class,
        SyncTombstoneEntity::class,
    ],
    version = 3,
    exportSchema = true,
)
@TypeConverters(Converters::class)
abstract class KararVerDatabase : RoomDatabase() {
    abstract fun decisionDao(): DecisionDao
    abstract fun templateDao(): TemplateDao
    abstract fun syncDao(): SyncDao

    companion object {
        const val NAME = "karar_ver.db"

        val MIGRATIONS: Array<Migration> = arrayOf(MIGRATION_1_2, MIGRATION_2_3)

        fun build(context: Context): KararVerDatabase =
            Room.databaseBuilder(context, KararVerDatabase::class.java, NAME)
                .addMigrations(*MIGRATIONS)
                .build()
    }
}

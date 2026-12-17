package com.magiclumos.kararver.data.db

import android.content.Context
import androidx.room.Database
import androidx.room.Room
import androidx.room.RoomDatabase
import androidx.room.TypeConverter
import androidx.room.TypeConverters
import androidx.room.migration.Migration

class Converters {
    @TypeConverter fun typeToString(t: DecisionType): String = t.name
    @TypeConverter fun stringToType(s: String): DecisionType = DecisionType.valueOf(s)
    @TypeConverter fun methodToString(m: ResultMethod): String = m.name
    @TypeConverter fun stringToMethod(s: String): ResultMethod = ResultMethod.valueOf(s)
}

/**
 * Şema sürümleri:
 *  - 1: MVP (kararlar, seçenekler, ölçütler, puanlar, sonuçlar)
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
    ],
    version = 1,
    exportSchema = true,
)
@TypeConverters(Converters::class)
abstract class KararVerDatabase : RoomDatabase() {
    abstract fun decisionDao(): DecisionDao

    companion object {
        const val NAME = "karar_ver.db"

        val MIGRATIONS: Array<Migration> = arrayOf()

        fun build(context: Context): KararVerDatabase =
            Room.databaseBuilder(context, KararVerDatabase::class.java, NAME)
                .addMigrations(*MIGRATIONS)
                .build()
    }
}

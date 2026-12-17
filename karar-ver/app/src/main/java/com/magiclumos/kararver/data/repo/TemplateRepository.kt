package com.magiclumos.kararver.data.repo

import androidx.room.withTransaction
import com.magiclumos.kararver.data.db.DecisionCategory
import com.magiclumos.kararver.data.db.KararVerDatabase
import com.magiclumos.kararver.data.db.TemplateEntity
import com.magiclumos.kararver.data.db.TemplateItemEntity
import com.magiclumos.kararver.data.db.TemplateKind
import com.magiclumos.kararver.data.db.SyncCollections
import com.magiclumos.kararver.data.db.SyncTombstoneEntity
import kotlinx.coroutines.flow.Flow

/** Şablon maddeleri: seçenekler ve ölçütler (ağırlık + grup). */
data class TemplateDraft(
    val name: String,
    val category: DecisionCategory,
    val kind: TemplateKind,
    val options: List<String>,
    val criteria: List<CriterionDraft>,
)

class TemplateRepository(
    private val db: KararVerDatabase,
    private val clock: () -> Long = System::currentTimeMillis,
) {
    private val dao = db.templateDao()

    fun observe(): Flow<List<TemplateEntity>> = dao.observeTemplates()

    suspend fun count(): Int = dao.count()

    suspend fun load(id: Long): TemplateDraft? {
        val t = dao.getTemplate(id) ?: return null
        val items = dao.getItems(id)
        return TemplateDraft(
            name = t.name,
            category = t.category,
            kind = t.kind,
            options = items.filter { it.itemType == OPTION }.map { it.text },
            criteria = items.filter { it.itemType == CRITERION }.map { CriterionDraft(it.text, it.weight, it.groupName) },
        )
    }

    suspend fun save(existingId: Long?, draft: TemplateDraft): Long = db.withTransaction {
        val now = clock()
        val existing = existingId?.let { dao.getTemplate(it) }
        val id = if (existing != null) {
            dao.updateTemplate(existing.copy(name = draft.name.trim(), category = draft.category, kind = draft.kind, updatedAt = now))
            existing.id
        } else {
            dao.insertTemplate(TemplateEntity(name = draft.name.trim(), category = draft.category, kind = draft.kind, createdAt = now, updatedAt = now))
        }
        dao.replaceItems(
            id,
            draft.options.filter { it.isNotBlank() }.map { TemplateItemEntity(templateId = id, itemType = OPTION, text = it.trim(), position = 0) } +
                draft.criteria.filter { it.name.isNotBlank() }.map {
                    TemplateItemEntity(templateId = id, itemType = CRITERION, text = it.name.trim(), weight = it.weight, groupName = it.group?.ifBlank { null }, position = 0)
                },
        )
        id
    }

    /** Şablonu “(kopya)” ekiyle çoğaltır. */
    suspend fun duplicate(id: Long, copySuffix: String): Long? {
        val d = load(id) ?: return null
        return save(null, d.copy(name = "${d.name} $copySuffix"))
    }

    suspend fun delete(id: Long) = db.withTransaction {
        val t = dao.getTemplate(id) ?: return@withTransaction
        if (t.syncVersion > 0) db.syncDao().insertTombstone(SyncTombstoneEntity(SyncCollections.TEMPLATES, t.uuid, t.syncVersion))
        dao.deleteTemplate(id)
    }

    suspend fun deleteAll() = db.withTransaction {
        dao.getAll().filter { it.syncVersion > 0 }.forEach {
            db.syncDao().insertTombstone(SyncTombstoneEntity(SyncCollections.TEMPLATES, it.uuid, it.syncVersion))
        }
        dao.deleteAll()
    }

    companion object {
        const val OPTION = "OPTION"
        const val CRITERION = "CRITERION"
    }
}

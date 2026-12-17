package com.magiclumos.kararver.data

import androidx.test.ext.junit.runners.AndroidJUnit4
import com.magiclumos.kararver.data.db.DecisionCategory
import com.magiclumos.kararver.data.db.TemplateKind
import com.magiclumos.kararver.data.repo.CriterionDraft
import com.magiclumos.kararver.data.repo.TemplateDraft
import com.magiclumos.kararver.data.repo.TemplateRepository
import com.magiclumos.kararver.inMemoryDb
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config
import kotlin.test.assertEquals
import kotlin.test.assertNotEquals
import kotlin.test.assertNull
import kotlin.test.assertTrue

@RunWith(AndroidJUnit4::class)
@Config(sdk = [35])
class TemplateRepositoryTest {
    private val db = inMemoryDb()
    private var now = 100L
    private val repo = TemplateRepository(db) { now }

    private val draft = TemplateDraft(
        name = "  Telefon alımı ",
        category = DecisionCategory.SHOPPING,
        kind = TemplateKind.COMPARE,
        options = listOf("Model A", " ", "Model B"),
        criteria = listOf(CriterionDraft("Fiyat", 5, "Maliyet"), CriterionDraft("Kamera", 3, " "), CriterionDraft("", 2)),
    )

    @Test
    fun createLoadAndTrim(): Unit = runBlocking {
        val id = repo.save(null, draft)
        val loaded = repo.load(id)!!
        assertEquals("Telefon alımı", loaded.name)
        assertEquals(DecisionCategory.SHOPPING, loaded.category)
        assertEquals(TemplateKind.COMPARE, loaded.kind)
        assertEquals(listOf("Model A", "Model B"), loaded.options)
        assertEquals(listOf(CriterionDraft("Fiyat", 5, "Maliyet"), CriterionDraft("Kamera", 3, null)), loaded.criteria)
        assertEquals(1, repo.count())
    }

    @Test
    fun editReplacesItemsAndKeepsId(): Unit = runBlocking {
        val id = repo.save(null, draft)
        now = 200L
        val again = repo.save(id, draft.copy(name = "Telefon", options = listOf("C"), criteria = emptyList(), kind = TemplateKind.QUICK_PICK))
        assertEquals(id, again)
        val loaded = repo.load(id)!!
        assertEquals("Telefon", loaded.name)
        assertEquals(listOf("C"), loaded.options)
        assertTrue(loaded.criteria.isEmpty())
        assertEquals(200L, repo.observe().first().single().updatedAt)
    }

    @Test
    fun duplicateCreatesIndependentCopy(): Unit = runBlocking {
        val id = repo.save(null, draft)
        val copy = repo.duplicate(id, "(kopya)")!!
        assertNotEquals(id, copy)
        assertEquals("Telefon alımı (kopya)", repo.load(copy)!!.name)
        repo.save(copy, repo.load(copy)!!.copy(options = listOf("Z")))
        assertEquals(listOf("Model A", "Model B"), repo.load(id)!!.options)
        assertNull(repo.duplicate(999, "(kopya)"))
    }

    @Test
    fun deleteRemovesItemsToo(): Unit = runBlocking {
        val a = repo.save(null, draft)
        repo.save(null, draft.copy(name = "İkinci"))
        repo.delete(a)
        assertNull(repo.load(a))
        assertEquals(1, repo.count())
        assertTrue(db.templateDao().getItems(a).isEmpty())
        repo.deleteAll()
        assertEquals(0, repo.count())
    }
}

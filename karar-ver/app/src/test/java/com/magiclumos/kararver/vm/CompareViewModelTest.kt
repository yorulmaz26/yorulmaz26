package com.magiclumos.kararver.vm

import androidx.lifecycle.SavedStateHandle
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.magiclumos.kararver.data.repo.DecisionRepository
import com.magiclumos.kararver.domain.ScoringError
import com.magiclumos.kararver.inMemoryDb
import com.magiclumos.kararver.ui.compare.CompareViewModel
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeout
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.annotation.Config
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

@RunWith(AndroidJUnit4::class)
@Config(sdk = [35])
class CompareViewModelTest {
    @get:Rule val main = MainDispatcherRule()

    private fun filled(): Pair<CompareViewModel, DecisionRepository> {
        val repo = DecisionRepository(inMemoryDb())
        val vm = CompareViewModel(repo, SavedStateHandle())
        val s = vm.state.value
        vm.onTitleChange("Hangi daire?")
        vm.renameOption(s.options[0].key, "Daire A")
        vm.renameOption(s.options[1].key, "Daire B")
        vm.renameCriterion(s.criteria[0].key, "Fiyat")
        vm.setWeight(s.criteria[0].key, 5)
        return vm to repo
    }

    @Test
    fun missingScoresBlockCalculation() {
        val (vm, _) = filled()
        val s = vm.state.value
        vm.setScore(s.options[0].key, s.criteria[0].key, 4)
        vm.calculate()
        assertNull(vm.state.value.outcome)
        assertFalse(vm.state.value.showResult)
        val e = vm.state.value.errors.single() as ScoringError.MissingScore
        assertEquals(s.options[1].key.toString(), e.optionKey)
    }

    @Test
    fun tieAndWinnerAndInvalidationOnEdit() {
        val (vm, _) = filled()
        val s = vm.state.value
        vm.setScore(s.options[0].key, s.criteria[0].key, 3)
        vm.setScore(s.options[1].key, s.criteria[0].key, 3)
        vm.calculate()
        assertTrue(vm.state.value.outcome!!.isTie)

        vm.setScore(s.options[1].key, s.criteria[0].key, 4)
        assertNull(vm.state.value.outcome, "girdi değişince eski sonuç geçersiz olmalı")
        vm.calculate()
        val o = vm.state.value.outcome!!
        assertFalse(o.isTie)
        assertEquals(listOf(s.options[1].key.toString()), o.leaderKeys)
        assertEquals(20, o.ranking.first().total)
    }

    @Test
    fun titleRequiredToSaveAndReloadForEditing(): Unit = runBlocking {
        val (vm, repo) = filled()
        vm.onTitleChange(" ")
        vm.save()
        assertTrue(vm.state.value.titleError)
        vm.onTitleChange("Hangi daire?")
        val s = vm.state.value
        vm.setScore(s.options[0].key, s.criteria[0].key, 5)
        vm.setScore(s.options[1].key, s.criteria[0].key, 2)
        vm.calculate()
        vm.onFinalChoice("Daire B")
        vm.onNoteChange("Ulaşım daha kolay")
        vm.save()
        val saved = withTimeout(5_000) { vm.state.first { it.savedId != null && !it.dirty } }

        val vm2 = CompareViewModel(repo, SavedStateHandle(mapOf(CompareViewModel.ARG_ID to saved.savedId!!)))
        val loaded = withTimeout(5_000) { vm2.state.first { it.savedId != null } }
        assertEquals("Hangi daire?", loaded.title)
        assertEquals(listOf("Daire A", "Daire B"), loaded.options.map { it.label })
        assertEquals("Daire B", loaded.finalChoice)
        assertEquals("Ulaşım daha kolay", loaded.note)
        assertEquals(2, loaded.scores.size)
        val detail = withTimeout(5_000) { repo.observeDetail(saved.savedId).first { it != null } }!!
        assertNotNull(detail.results.singleOrNull { it.resultText == "Daire A" })
    }
}

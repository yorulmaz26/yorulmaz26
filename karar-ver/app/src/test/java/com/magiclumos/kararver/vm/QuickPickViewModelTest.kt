package com.magiclumos.kararver.vm

import androidx.lifecycle.SavedStateHandle
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.magiclumos.kararver.ScriptedRandom
import com.magiclumos.kararver.data.db.ResultMethod
import com.magiclumos.kararver.data.repo.DecisionRepository
import com.magiclumos.kararver.domain.RandomPicker
import com.magiclumos.kararver.inMemoryDb
import com.magiclumos.kararver.ui.quickpick.QuickPickViewModel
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
class QuickPickViewModelTest {
    @get:Rule val main = MainDispatcherRule()

    private fun vm(random: ScriptedRandom = ScriptedRandom(1), handle: SavedStateHandle = SavedStateHandle()): Pair<QuickPickViewModel, DecisionRepository> {
        val repo = DecisionRepository(inMemoryDb())
        return QuickPickViewModel(repo, RandomPicker(random), handle) to repo
    }

    @Test
    fun duplicateAskConfirmationAndCanProceed() {
        val (vm, _) = vm()
        vm.onInputChange("Pizza"); vm.addFromInput()
        vm.onInputChange(" pizza "); vm.addFromInput()
        assertNotNull(vm.state.value.duplicatePrompt)
        assertEquals(1, vm.state.value.options.size)
        vm.confirmDuplicate()
        assertEquals(2, vm.state.value.options.size)
        assertNull(vm.state.value.duplicatePrompt)
        assertEquals("", vm.state.value.input)
    }

    @Test
    fun bulkAddOneOptionPerLineAndEmptyRejected() {
        val (vm, _) = vm()
        vm.addBulk("A\n\nB\n  C  ")
        assertEquals(listOf("A", "B", "C"), vm.state.value.options.map { it.label })
        vm.onInputChange("   "); vm.addFromInput()
        assertNotNull(vm.state.value.inputError)
        assertEquals(3, vm.state.value.options.size)
    }

    @Test
    fun editRemoveAndReorder() {
        val (vm, _) = vm()
        vm.addBulk("A\nB\nC")
        val keys = vm.state.value.options.map { it.key }
        vm.moveOption(keys[2], -1)
        assertEquals(listOf("A", "C", "B"), vm.state.value.options.map { it.label })
        assertNull(vm.editOption(keys[0], "Z"))
        assertNotNull(vm.editOption(keys[0], " "))
        vm.removeOption(keys[1])
        assertEquals(listOf("Z", "C"), vm.state.value.options.map { it.label })
    }

    @Test
    fun pickNeedsTwoOptionsAndResultComesFromPicker() {
        val random = ScriptedRandom(2)
        val (vm, _) = vm(random)
        vm.addBulk("Tek")
        assertFalse(vm.state.value.canPick)
        vm.pick(animated = false)
        assertNull(vm.state.value.result)
        assertEquals(0, random.calls)

        vm.addBulk("İki\nÜç")
        vm.pick(animated = true)
        // Sonuç belirlendi ama animasyon bitene kadar gösterilmez.
        assertTrue(vm.state.value.isSpinning)
        assertNull(vm.state.value.result)
        assertEquals(2, vm.state.value.spin?.index)
        vm.onSpinFinished()
        assertEquals("Üç", vm.state.value.result)
        assertEquals(ResultMethod.WHEEL, vm.state.value.lastMethod)
    }

    @Test
    fun saveCreatesThenUpdatesSameDecision(): Unit = runBlocking {
        val (vm, repo) = vm(ScriptedRandom(0, 1))
        vm.addBulk("A\nB")
        vm.pick(animated = false)
        vm.save("Varsayılan")
        val s1 = withTimeout(5_000) { vm.state.first { it.savedId != null } }
        vm.pick(animated = false)
        vm.save("Varsayılan")
        withTimeout(5_000) { vm.state.first { it.savedResult } }
        val detail = withTimeout(5_000) { repo.observeDetail(s1.savedId!!).first { it != null && it.results.size == 2 } }!!
        assertEquals("Varsayılan", detail.decision.title)
        assertEquals(listOf("B", "A"), detail.results.map { it.resultText })
        assertEquals(1, repo.count())
    }

    @Test
    fun stateRestoredFromSavedStateHandle() {
        val handle = SavedStateHandle()
        val (vm1, _) = vm(handle = handle)
        vm1.onTitleChange("Başlık")
        vm1.addBulk("A\nB")
        val (vm2, _) = vm(handle = handle)
        assertEquals("Başlık", vm2.state.value.title)
        assertEquals(listOf("A", "B"), vm2.state.value.options.map { it.label })
    }
}

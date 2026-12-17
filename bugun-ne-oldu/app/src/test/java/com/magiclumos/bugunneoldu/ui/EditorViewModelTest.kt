package com.magiclumos.bugunneoldu.ui

import android.net.Uri
import androidx.lifecycle.SavedStateHandle
import androidx.lifecycle.ViewModel
import androidx.lifecycle.ViewModelProvider
import androidx.lifecycle.ViewModelStore
import androidx.lifecycle.viewmodel.CreationExtras
import androidx.navigation.testing.invoke
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.FakeAudioRecorderEngine
import com.magiclumos.bugunneoldu.TestEnv
import com.magiclumos.bugunneoldu.data.repo.EntryDraft
import com.magiclumos.bugunneoldu.domain.Mood
import com.magiclumos.bugunneoldu.ui.editor.EditorViewModel
import com.magiclumos.bugunneoldu.ui.editor.SaveStatus
import com.magiclumos.bugunneoldu.ui.navigation.EditorRoute
import java.time.LocalDate
import kotlin.reflect.KClass
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertIs
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.advanceTimeBy
import kotlinx.coroutines.test.advanceUntilIdle
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.test.setMain
import org.junit.After
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner

@OptIn(ExperimentalCoroutinesApi::class)
@RunWith(RobolectricTestRunner::class)
class EditorViewModelTest {
    private val dispatcher = StandardTestDispatcher()
    private val scope = TestScope(dispatcher)
    private lateinit var env: TestEnv
    private val store = ViewModelStore()

    @Before fun setUp() {
        Dispatchers.setMain(dispatcher)
        env = TestEnv(dispatcher = dispatcher, queryContext = dispatcher)
    }

    @After fun tearDown() {
        store.clear()
        env.close()
        Dispatchers.resetMain()
    }

    private fun vm(route: EditorRoute = EditorRoute()): EditorViewModel {
        val created = EditorViewModel(SavedStateHandle(route = route), env.repo, env.media, FakeAudioRecorderEngine(), env.appClock, scope)
        return ViewModelProvider.create(store, object : ViewModelProvider.Factory {
            @Suppress("UNCHECKED_CAST")
            override fun <T : ViewModel> create(modelClass: KClass<T>, extras: CreationExtras): T = created as T
        })[route.toString(), EditorViewModel::class]
    }

    private suspend fun entries() = env.dao.entriesChunk(100, 0)

    @Test fun typingCreatesSingleDraftAfterPause() = scope.runTest {
        val vm = vm()
        advanceUntilIdle()
        vm.onTitleChange("Deniz")
        advanceTimeBy(300)
        vm.onContentChange("Bugün denize girdik")
        advanceTimeBy(300)
        vm.onContentChange("Bugün denize girdik, su soğuktu")
        assertTrue(entries().isEmpty(), "her tuşta yazılmamalı")
        advanceUntilIdle()
        val rows = entries()
        assertEquals(1, rows.size)
        assertTrue(rows.single().entry.isDraft)
        assertEquals("Bugün denize girdik, su soğuktu", rows.single().entry.content)
        assertIs<SaveStatus.Saved>(vm.state.value.saveStatus)

        vm.onMoodSelected(Mood.PEACEFUL)
        advanceUntilIdle()
        assertEquals(1, entries().size, "aynı taslak güncellenmeli")
        assertEquals("peaceful", entries().single().entry.mood)
    }

    @Test fun emptySaveShowsErrorAndCreatesNothing() = scope.runTest {
        val vm = vm()
        advanceUntilIdle()
        vm.onMoodSelected(Mood.HAPPY) // yalnız ruh hâli anlamlı içerik sayılmaz
        vm.save()
        advanceUntilIdle()
        assertEquals(R.string.editor_empty_error, vm.state.value.message)
        assertNull(vm.state.value.savedEntryId)
        assertTrue(entries().isEmpty())
    }

    @Test fun immediateSaveWhileAutosavePendingDoesNotDuplicate() = scope.runTest {
        val vm = vm()
        advanceUntilIdle()
        vm.onTitleChange("Hızlı")
        vm.save()
        advanceUntilIdle()
        val rows = entries()
        assertEquals(1, rows.size)
        assertFalse(rows.single().entry.isDraft)
        assertEquals(rows.single().entry.id, vm.state.value.savedEntryId)
    }

    @Test fun defaultDateIsTodayAndCustomDateIsUsed() = scope.runTest {
        val vm = vm(EditorRoute(dateEpochDay = LocalDate.of(2026, 12, 1).toEpochDay()))
        advanceUntilIdle()
        assertEquals(LocalDate.of(2026, 12, 1), vm.state.value.date)
        vm.onDateChange(LocalDate.of(2030, 1, 1)) // gelecek tarih bugüne sabitlenir
        assertEquals(LocalDate.of(2026, 12, 17), vm.state.value.date)

        val vm2 = vm(EditorRoute())
        advanceUntilIdle()
        assertEquals(LocalDate.of(2026, 12, 17), vm2.state.value.date)
    }

    @Test fun leavingAfterClearingDeletesDraft() = scope.runTest {
        val vm = vm()
        advanceUntilIdle()
        vm.onTitleChange("geçici")
        advanceUntilIdle()
        assertEquals(1, entries().size)
        vm.onTitleChange("")
        advanceUntilIdle()
        store.clear() // ekran kapandı
        advanceUntilIdle()
        assertTrue(entries().isEmpty())
    }

    @Test fun leavingFlushesPendingChanges() = scope.runTest {
        val vm = vm()
        advanceUntilIdle()
        vm.onTitleChange("Son cümle")
        advanceTimeBy(100) // otomatik kayıt henüz tetiklenmedi
        store.clear()
        advanceUntilIdle()
        assertEquals("Son cümle", entries().single().entry.title)
    }

    @Test fun editingExistingEntryKeepsItFinalAndNeverEmptiesIt() = scope.runTest {
        val id = env.repo.createEntry(EntryDraft("Eski", "metin", "", LocalDate.of(2026, 12, 10), Mood.SAD), isDraft = false)
        val vm = vm(EditorRoute(entryId = id))
        advanceUntilIdle()
        assertFalse(vm.state.value.isNew)
        assertEquals("Eski", vm.state.value.title)
        assertEquals(Mood.SAD, vm.state.value.mood)
        vm.onTitleChange("Yeni")
        advanceUntilIdle()
        val e = env.repo.getEntry(id)!!
        assertEquals("Yeni", e.title)
        assertFalse(e.isDraft)

        vm.onTitleChange("")
        vm.onContentChange("")
        advanceUntilIdle()
        store.clear()
        advanceUntilIdle()
        val kept = env.repo.getEntry(id)
        assertNotNull(kept, "tamamlanmış kayıt boşaltılarak silinmez")
        assertEquals("Yeni", kept.title)
    }

    @Test fun photoOnlyEntryCreatesDraftWithPhoto() = scope.runTest {
        val vm = vm()
        advanceUntilIdle()
        vm.addPhotos(listOf(Uri.fromFile(env.samplePhoto())))
        advanceUntilIdle()
        assertEquals(1, vm.state.value.photos.size)
        vm.save()
        advanceUntilIdle()
        val row = entries().single()
        assertFalse(row.entry.isDraft)
        assertEquals(1, row.media.size)
    }
}

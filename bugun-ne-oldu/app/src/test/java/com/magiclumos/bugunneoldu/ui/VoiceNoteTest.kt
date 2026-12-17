package com.magiclumos.bugunneoldu.ui

import androidx.lifecycle.SavedStateHandle
import androidx.lifecycle.ViewModel
import androidx.lifecycle.ViewModelProvider
import androidx.lifecycle.ViewModelStore
import androidx.lifecycle.viewmodel.CreationExtras
import androidx.navigation.testing.invoke
import com.magiclumos.bugunneoldu.FakeAudioRecorderEngine
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.TestEnv
import com.magiclumos.bugunneoldu.data.db.MediaTypes
import com.magiclumos.bugunneoldu.ui.editor.EditorViewModel
import com.magiclumos.bugunneoldu.ui.editor.RecorderState
import com.magiclumos.bugunneoldu.ui.navigation.EditorRoute
import kotlin.reflect.KClass
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertIs
import kotlin.test.assertNull
import kotlin.test.assertTrue
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.advanceTimeBy
import kotlinx.coroutines.test.advanceUntilIdle
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.test.setMain
import org.junit.After
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner

/**
 * Sesli günlük senaryoları: kayıt/durdurma, çok kısa kayıt, başlatılamama (ör. izin sonrası mikrofon meşgul),
 * arka plana geçiş, telefon araması (ses odağı kaybı), süre sınırı, yeniden kaydetme, silme, ekran kapanırken kayıt.
 * Not: Kayıt sürerken zamanlayıcı döngüsü çalıştığı için advanceUntilIdle yalnızca kayıt durduktan sonra çağrılır.
 */
@OptIn(ExperimentalCoroutinesApi::class)
@RunWith(RobolectricTestRunner::class)
class VoiceNoteTest {
    private val dispatcher = StandardTestDispatcher()
    private val scope = TestScope(dispatcher)
    private lateinit var env: TestEnv
    private val engine = FakeAudioRecorderEngine()
    private val store = ViewModelStore()

    @Before fun setUp() {
        Dispatchers.setMain(dispatcher)
        env = TestEnv(dispatcher = dispatcher, queryContext = dispatcher)
        env.media.clearTemp()
    }

    @After fun tearDown() {
        store.clear()
        env.close()
        Dispatchers.resetMain()
    }

    private fun vm(route: EditorRoute = EditorRoute()): EditorViewModel {
        val created = EditorViewModel(SavedStateHandle(route = route), env.repo, env.media, engine, env.appClock, scope)
        return ViewModelProvider.create(store, object : ViewModelProvider.Factory {
            @Suppress("UNCHECKED_CAST")
            override fun <T : ViewModel> create(modelClass: KClass<T>, extras: CreationExtras): T = created as T
        })[route.toString(), EditorViewModel::class]
    }

    private suspend fun audioRows() = env.dao.entriesChunk(100, 0).flatMap { it.media }.filter { it.mediaType == MediaTypes.AUDIO }

    private fun TestScope.record(vm: EditorViewModel, ms: Long = 3_000) {
        vm.startRecording()
        runCurrent()
        env.clock.advanceMillis(ms)
        advanceTimeBy(ms)
    }

    @Test fun recordAndStop_attachesToNewDraft() = scope.runTest {
        val vm = vm()
        advanceUntilIdle()
        record(vm)
        val rec = vm.state.value.recorder
        assertIs<RecorderState.Recording>(rec)
        assertTrue(rec.elapsedMs >= 2_800, "zamanlayıcı ilerlemeli: ${rec.elapsedMs}")
        assertTrue(rec.level > 0f)
        vm.stopRecording()
        advanceUntilIdle()

        assertEquals(RecorderState.Idle, vm.state.value.recorder)
        val rows = audioRows()
        assertEquals(1, rows.size)
        assertEquals(5_000, rows.single().durationMs) // dosyadan okunan süre
        assertEquals("audio/mp4", rows.single().mimeType)
        assertEquals(4096L, rows.single().sizeBytes)
        assertTrue(env.media.fileFor(rows.single().localPath).exists())
        assertTrue(env.media.tempDir.listFiles().isNullOrEmpty(), "geçici dosya kalmamalı")
        assertEquals(1, vm.state.value.audios.size)
        assertTrue(env.dao.entriesChunk(10, 0).single().entry.isDraft)
    }

    @Test fun tooShortRecording_isDiscarded() = scope.runTest {
        val vm = vm()
        advanceUntilIdle()
        record(vm, ms = 400)
        vm.stopRecording()
        advanceUntilIdle()
        assertTrue(audioRows().isEmpty())
        assertEquals(R.string.audio_too_short, vm.state.value.message)
        assertTrue(env.media.tempDir.listFiles().isNullOrEmpty())
        assertTrue(env.dao.entriesChunk(10, 0).isEmpty(), "boş taslak oluşmamalı")
    }

    @Test fun recorderFailsToStart_showsErrorAndKeepsEditorWorking() = scope.runTest {
        engine.failOnStart = true
        val vm = vm()
        advanceUntilIdle()
        vm.startRecording()
        advanceUntilIdle()
        assertEquals(RecorderState.Idle, vm.state.value.recorder)
        assertEquals(R.string.audio_start_failed, vm.state.value.message)
        assertTrue(env.media.tempDir.listFiles().isNullOrEmpty())
        vm.onTitleChange("Yazı yine kaydedilir")
        advanceUntilIdle()
        assertEquals("Yazı yine kaydedilir", env.dao.entriesChunk(10, 0).single().entry.title)
    }

    @Test fun goingToBackground_stopsAndKeepsRecording() = scope.runTest {
        val vm = vm()
        advanceUntilIdle()
        record(vm)
        vm.onBackgrounded()
        advanceUntilIdle()
        assertEquals(1, audioRows().size)
        assertEquals(R.string.audio_stopped_background, vm.state.value.message)
    }

    @Test fun phoneCallOrFocusLoss_stopsAndKeepsRecording() = scope.runTest {
        val vm = vm()
        advanceUntilIdle()
        record(vm)
        engine.onInterrupt!!.invoke()
        advanceUntilIdle()
        assertEquals(1, audioRows().size)
        assertEquals(R.string.audio_interrupted, vm.state.value.message)
    }

    @Test fun durationLimit_stopsAndKeepsRecording() = scope.runTest {
        val vm = vm()
        advanceUntilIdle()
        record(vm)
        engine.onLimit!!.invoke()
        advanceUntilIdle()
        assertEquals(1, audioRows().size)
        assertEquals(R.string.audio_limit_reached, vm.state.value.message)
    }

    @Test fun reRecord_replacesOldOnlyAfterNewIsSaved() = scope.runTest {
        val vm = vm()
        advanceUntilIdle()
        record(vm)
        vm.stopRecording()
        advanceUntilIdle()
        val old = vm.state.value.audios.single()

        // Başarısız yeniden kayıt eskisini silmez.
        vm.startRecording(replacing = old)
        runCurrent()
        vm.stopRecording() // süre 0 → çok kısa
        advanceUntilIdle()
        assertEquals(listOf(old.id), vm.state.value.audios.map { it.id })
        assertTrue(old.file.exists())

        vm.startRecording(replacing = old)
        runCurrent()
        env.clock.advanceMillis(2_000)
        advanceTimeBy(2_000)
        vm.stopRecording()
        advanceUntilIdle()
        val now = vm.state.value.audios
        assertEquals(1, now.size)
        assertFalse(now.single().id == old.id)
        assertFalse(old.file.exists(), "eski dosya silinmeli")
        assertEquals(0, now.single().displayOrder)
    }

    @Test fun removeAudio_deletesRowAndFile() = scope.runTest {
        val vm = vm()
        advanceUntilIdle()
        record(vm)
        vm.stopRecording()
        advanceUntilIdle()
        val clip = vm.state.value.audios.single()
        vm.removeAudio(clip)
        advanceUntilIdle()
        assertTrue(audioRows().isEmpty())
        assertFalse(clip.file.exists())
    }

    @Test fun maxFiveRecordingsPerEntry() = scope.runTest {
        val vm = vm()
        advanceUntilIdle()
        repeat(EditorViewModel.MAX_AUDIO) {
            record(vm)
            vm.stopRecording()
            advanceUntilIdle()
        }
        assertEquals(5, audioRows().size)
        assertEquals((0..4).toList(), audioRows().map { it.displayOrder }.sorted())
        vm.startRecording()
        runCurrent()
        assertEquals(RecorderState.Idle, vm.state.value.recorder)
        assertEquals(R.string.audio_limit_count, vm.state.value.message)
        assertEquals(5, engine.started)
    }

    @Test fun closingEditorWhileRecording_keepsRecording() = scope.runTest {
        vm()
        advanceUntilIdle()
        val vm = vm()
        record(vm)
        store.clear() // ekran kapandı → onCleared
        advanceUntilIdle()
        assertEquals(1, audioRows().size)
        assertTrue(engine.released > 0)
        val entry = env.dao.entriesChunk(10, 0).single()
        assertTrue(entry.entry.isDraft, "yalnızca sesli kayıt da taslak olarak korunur")
    }

    @Test fun deletingEntry_deletesAudioFiles() = scope.runTest {
        val vm = vm()
        advanceUntilIdle()
        record(vm)
        vm.stopRecording()
        advanceUntilIdle()
        val clip = vm.state.value.audios.single()
        env.repo.deleteEntry(clip.entryId)
        assertFalse(clip.file.exists())
        assertNull(env.repo.getEntry(clip.entryId))
    }
}

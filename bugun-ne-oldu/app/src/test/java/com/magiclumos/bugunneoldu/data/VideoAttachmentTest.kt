package com.magiclumos.bugunneoldu.data

import androidx.lifecycle.SavedStateHandle
import androidx.lifecycle.ViewModel
import androidx.lifecycle.ViewModelProvider
import androidx.lifecycle.ViewModelStore
import androidx.lifecycle.viewmodel.CreationExtras
import androidx.navigation.testing.invoke
import com.magiclumos.bugunneoldu.FakeAudioRecorderEngine
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.TestEnv
import com.magiclumos.bugunneoldu.TestMediaProvider
import com.magiclumos.bugunneoldu.data.db.MediaTypes
import com.magiclumos.bugunneoldu.data.media.MediaFileStore
import com.magiclumos.bugunneoldu.data.media.MediaTooLargeException
import com.magiclumos.bugunneoldu.data.media.UnsupportedMediaException
import com.magiclumos.bugunneoldu.data.repo.EntryDraft
import com.magiclumos.bugunneoldu.ui.editor.EditorViewModel
import com.magiclumos.bugunneoldu.ui.navigation.EditorRoute
import java.io.File
import java.time.LocalDate
import kotlin.reflect.KClass
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.advanceUntilIdle
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.test.setMain
import org.junit.After
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner

@OptIn(ExperimentalCoroutinesApi::class)
@RunWith(RobolectricTestRunner::class)
class VideoAttachmentTest {
    private val dispatcher = StandardTestDispatcher()
    private val scope = TestScope(dispatcher)
    private lateinit var env: TestEnv
    private val store = ViewModelStore()

    @Before fun setUp() {
        Dispatchers.setMain(dispatcher)
        env = TestEnv(dispatcher = dispatcher, queryContext = dispatcher)
        Robolectric.setupContentProvider(TestMediaProvider::class.java, TestMediaProvider.AUTHORITY)
    }

    @After fun tearDown() {
        store.clear()
        env.close()
        Dispatchers.resetMain()
    }

    private fun videoFile(name: String, bytes: Int = 8192) =
        File(env.context.cacheDir, name).apply { writeBytes(ByteArray(bytes) { (it % 200).toByte() }) }

    private fun mediaFiles() = env.media.mediaDir.listFiles()!!.map { it.name }.toSet()

    private fun vm(): EditorViewModel {
        val created = EditorViewModel(SavedStateHandle(route = EditorRoute()), env.repo, env.media, FakeAudioRecorderEngine(), env.appClock, scope)
        return ViewModelProvider.create(store, object : ViewModelProvider.Factory {
            @Suppress("UNCHECKED_CAST")
            override fun <T : ViewModel> create(modelClass: KClass<T>, extras: CreationExtras): T = created as T
        })["e", EditorViewModel::class]
    }

    @Test fun mp4IsCopiedWithThumbnailAndMetadata() = scope.runTest {
        val src = videoFile("tatil.mp4")
        val vm = vm()
        advanceUntilIdle()
        vm.addVideo(TestMediaProvider.register("tatil.mp4", src, "video/mp4"))
        advanceUntilIdle()
        src.delete() // galeriden silinse de anıdaki kopya kalır

        val clip = vm.state.value.videos.single()
        assertTrue(clip.file.exists())
        assertEquals(8192L, clip.file.length())
        assertEquals(8192L, clip.sizeBytes)
        assertEquals(12_000L, clip.durationMs)
        assertEquals("video/mp4", clip.mimeType)
        assertTrue(clip.thumbnail!!.exists())
        assertNull(vm.state.value.videoProgress)
        // Video, "Fotoğraflı" filtresine girmez ama kayıt kartında kapak olarak kullanılır.
        val entry = env.repo.getEntry(clip.entryId)!!
        assertEquals(clip.thumbnail, entry.coverImage)
        assertTrue(entry.photos.isEmpty())
        assertEquals(0, env.dao.mediaCountOfType(clip.entryId, MediaTypes.IMAGE))
    }

    @Test fun unsupportedType_isRejectedWithoutCopy() = scope.runTest {
        val before = mediaFiles()
        val vm = vm()
        advanceUntilIdle()
        vm.addVideo(TestMediaProvider.register("film.avi", videoFile("film.avi"), "video/x-msvideo"))
        advanceUntilIdle()
        assertEquals(R.string.video_unsupported, vm.state.value.message)
        assertEquals(before, mediaFiles())
        assertTrue(env.dao.entriesChunk(10, 0).isEmpty())
    }

    @Test fun corruptVideo_isRejectedAndCopyRemoved() = runTest {
        env.inspector.isVideo = { false }
        val uri = TestMediaProvider.register("bozuk.mp4", videoFile("bozuk.mp4"), "video/mp4")
        val before = mediaFiles()
        assertFailsWith<UnsupportedMediaException> { env.media.importVideo(uri) }
        assertEquals(before, mediaFiles())
    }

    @Test fun largeVideo_asksForConfirmation() = scope.runTest {
        val uri = TestMediaProvider.register("uzun.mp4", videoFile("uzun.mp4"), "video/mp4", reportedSize = MediaFileStore.LARGE_VIDEO_BYTES + 1)
        val vm = vm()
        advanceUntilIdle()
        vm.addVideo(uri)
        advanceUntilIdle()
        assertNotNull(vm.state.value.pendingLargeVideo)
        assertTrue(vm.state.value.videos.isEmpty())

        vm.dismissLargeVideo()
        assertNull(vm.state.value.pendingLargeVideo)
        assertTrue(env.dao.entriesChunk(10, 0).isEmpty())

        vm.addVideo(uri)
        advanceUntilIdle()
        vm.confirmLargeVideo()
        advanceUntilIdle()
        assertEquals(1, vm.state.value.videos.size)
    }

    @Test fun tooLargeVideo_isRefused() = scope.runTest {
        val uri = TestMediaProvider.register("dev.mp4", videoFile("dev.mp4"), "video/mp4", reportedSize = MediaFileStore.MAX_VIDEO_BYTES + 1)
        val vm = vm()
        advanceUntilIdle()
        vm.addVideo(uri)
        advanceUntilIdle()
        assertEquals(R.string.video_too_large, vm.state.value.message)
        assertFailsWith<MediaTooLargeException> { env.media.importVideo(uri) }
    }

    @Test fun thumbnailFailure_stillAddsVideo() = runTest {
        env.inspector.thumbnailOk = false
        val id = env.repo.createEntry(EntryDraft(entryDate = LocalDate.of(2026, 12, 1)), isDraft = false)
        val v = env.media.importVideo(TestMediaProvider.register("a.mp4", videoFile("a.mp4"), "video/mp4"))
        env.repo.attachVideo(id, v)
        val clip = env.repo.getEntry(id)!!.videos.single()
        assertNull(clip.thumbnail)
        assertNull(env.repo.getEntry(id)!!.coverImage)
    }

    @Test fun removeVideo_deletesVideoAndThumbnail_andDeleteEntryCleansAll() = runTest {
        val id = env.repo.createEntry(EntryDraft(entryDate = LocalDate.of(2026, 12, 1)), isDraft = false)
        repeat(2) { i ->
            env.repo.attachVideo(id, env.media.importVideo(TestMediaProvider.register("v$i.mp4", videoFile("v$i.mp4"), "video/mp4")))
        }
        val clips = env.repo.getEntry(id)!!.videos
        env.repo.removeMedia(clips[0].id)
        assertFalse(clips[0].file.exists())
        assertFalse(clips[0].thumbnail!!.exists())
        assertEquals(0, env.repo.getEntry(id)!!.videos.single().displayOrder)

        env.repo.deleteEntry(id)
        assertFalse(clips[1].file.exists())
        assertFalse(clips[1].thumbnail!!.exists())
    }

    @Test fun orphanCleanup_keepsReferencedThumbnails() = runTest {
        val id = env.repo.createEntry(EntryDraft(entryDate = LocalDate.of(2026, 12, 1)), isDraft = false)
        env.repo.attachVideo(id, env.media.importVideo(TestMediaProvider.register("k.mp4", videoFile("k.mp4"), "video/mp4")))
        env.clock.advanceMillis(3 * 60 * 60 * 1000L)
        env.repo.cleanOrphanMedia()
        val clip = env.repo.getEntry(id)!!.videos.single()
        assertTrue(clip.file.exists())
        assertTrue(clip.thumbnail!!.exists())
    }

    @Test fun maxFiveVideos() = scope.runTest {
        val vm = vm()
        advanceUntilIdle()
        repeat(EditorViewModel.MAX_VIDEO) { i ->
            vm.addVideo(TestMediaProvider.register("m$i.mp4", videoFile("m$i.mp4"), "video/mp4"))
            advanceUntilIdle()
        }
        assertEquals(5, vm.state.value.videos.size)
        vm.addVideo(TestMediaProvider.register("m6.mp4", videoFile("m6.mp4"), "video/mp4"))
        advanceUntilIdle()
        assertEquals(R.string.video_limit_count, vm.state.value.message)
        assertEquals(5, env.dao.entriesChunk(10, 0).single().media.size)
    }

    @Test fun photosFilterIgnoresVideoOnlyEntries() = runTest {
        val id = env.repo.createEntry(EntryDraft(title = "Video", entryDate = LocalDate.of(2026, 12, 1)), isDraft = false)
        env.repo.attachVideo(id, env.media.importVideo(TestMediaProvider.register("f.mp4", videoFile("f.mp4"), "video/mp4")))
        val src = env.dao.pagingSource(false, true, null, null, null, null)
        val result = src.load(androidx.paging.PagingSource.LoadParams.Refresh(null, 10, false))
        assertTrue((result as androidx.paging.PagingSource.LoadResult.Page).data.isEmpty())
    }
}

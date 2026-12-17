package com.magiclumos.bugunneoldu

import androidx.compose.ui.test.hasContentDescription
import androidx.compose.ui.test.hasSetTextAction
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onAllNodesWithText
import androidx.compose.ui.test.onFirst
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performTextInput
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.magiclumos.bugunneoldu.data.repo.JournalRepository
import dagger.hilt.android.testing.HiltAndroidRule
import dagger.hilt.android.testing.HiltAndroidTest
import javax.inject.Inject
import kotlinx.coroutines.runBlocking
import org.junit.After
import org.junit.Before
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith

/** Gerçek cihaz/emülatörde temel akış: kayıt oluştur → detay → ana sayfa → Anılarım araması → takvim → sil. */
@HiltAndroidTest
@RunWith(AndroidJUnit4::class)
class JournalEndToEndTest {
    @get:Rule(order = 0) val hilt = HiltAndroidRule(this)
    @get:Rule(order = 1) val compose = createAndroidComposeRule<MainActivity>()

    @Inject lateinit var repo: JournalRepository

    @Before fun setUp() {
        hilt.inject()
        runBlocking { repo.deleteAll() }
    }

    @After fun tearDown() {
        runBlocking { repo.deleteAll() }
    }

    private fun waitText(text: String) = compose.waitUntil(10_000) {
        compose.onAllNodesWithText(text, substring = true).fetchSemanticsNodes().isNotEmpty()
    }

    private fun waitDesc(desc: String) = compose.waitUntil(10_000) {
        compose.onAllNodes(hasContentDescription(desc)).fetchSemanticsNodes().isNotEmpty()
    }

    @Test fun createSearchAndDeleteEntry() {
        waitText("Hafızan seni bekliyor")
        compose.onAllNodesWithText("Yeni Kayıt").onFirst().performClick()
        waitText("Yeni kayıt")
        val fields = compose.onAllNodes(hasSetTextAction())
        fields[0].performTextInput("Emülatör testi")
        fields[1].performTextInput("Şemsiyeyi unuttum ama güzel bir gündü")
        compose.onAllNodesWithText("Huzurluyum").onFirst().performClick()
        waitText("Otomatik kaydedildi")
        compose.onNodeWithText("Kaydet").performClick()
        waitDesc("Düzenle")
        waitText("Şemsiyeyi unuttum")

        compose.onAllNodes(hasContentDescription("Favorilere ekle")).onFirst().performClick()
        waitDesc("Favorilerden çıkar")
        compose.onAllNodes(hasContentDescription("Geri")).onFirst().performClick()
        waitText("Son anıların")

        compose.onAllNodesWithText("Anılarım").onFirst().performClick()
        compose.onNode(hasSetTextAction()).performTextInput("SEMSIYE")
        waitText("Emülatör testi")

        compose.onAllNodesWithText("Takvim").onFirst().performClick()
        waitText("Emülatör testi")
        compose.onAllNodesWithText("Emülatör testi").onFirst().performClick()
        waitDesc("Sil")
        compose.onAllNodes(hasContentDescription("Sil")).onFirst().performClick()
        compose.onAllNodesWithText("Sil").onFirst().performClick()
        waitText("Bu güne ait kayıt yok")
    }
}

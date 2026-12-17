package com.magiclumos.bugunneoldu.ui.book

import android.content.Context
import android.net.Uri
import androidx.annotation.StringRes
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.core.time.AppClock
import com.magiclumos.bugunneoldu.core.time.DateFormats
import com.magiclumos.bugunneoldu.data.repo.JournalRepository
import com.magiclumos.bugunneoldu.domain.JournalEntry
import com.magiclumos.bugunneoldu.pdf.MemoryBookGenerator
import com.magiclumos.bugunneoldu.pdf.MemoryBookOptions
import com.magiclumos.bugunneoldu.pdf.NotEnoughSpaceException
import dagger.hilt.android.lifecycle.HiltViewModel
import dagger.hilt.android.qualifiers.ApplicationContext
import java.io.File
import java.io.IOException
import java.time.YearMonth
import javax.inject.Inject
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

enum class BookPeriod { MONTH, YEAR }

sealed interface BookPhase {
    data object Idle : BookPhase
    data class Generating(val done: Int, val total: Int) : BookPhase
    data class Ready(val file: File) : BookPhase
}

data class MemoryBookState(
    val period: BookPeriod = BookPeriod.MONTH,
    val month: YearMonth,
    val favoritesOnly: Boolean = false,
    val includePhotos: Boolean = true,
    val loading: Boolean = true,
    val entries: List<JournalEntry> = emptyList(),
    val excluded: Set<String> = emptySet(),
    val phase: BookPhase = BookPhase.Idle,
    @StringRes val message: Int? = null,
) {
    val year: Int get() = month.year
    val selected: List<JournalEntry> get() = entries.filter { it.id !in excluded }
    val selectedPhotoCount: Int get() = selected.sumOf { minOf(it.photos.size, MAX_PHOTOS_PER_ENTRY) }

    companion object {
        const val MAX_PHOTOS_PER_ENTRY = 2
    }
}

@HiltViewModel
class MemoryBookViewModel @Inject constructor(
    @ApplicationContext private val context: Context,
    private val repository: JournalRepository,
    private val generator: MemoryBookGenerator,
    private val clock: AppClock,
) : ViewModel() {
    private val _state = MutableStateFlow(MemoryBookState(month = YearMonth.from(clock.today())))
    val state: StateFlow<MemoryBookState> = _state.asStateFlow()
    private var loadJob: Job? = null
    private var generateJob: Job? = null

    init {
        reload()
    }

    val maxMonth: YearMonth get() = YearMonth.from(clock.today())

    fun setPeriod(period: BookPeriod) = change { it.copy(period = period) }
    fun previous() = change { if (it.period == BookPeriod.MONTH) it.copy(month = it.month.minusMonths(1)) else it.copy(month = it.month.minusYears(1)) }
    fun next() = change {
        val n = if (it.period == BookPeriod.MONTH) it.month.plusMonths(1) else it.month.plusYears(1)
        it.copy(month = if (n.isAfter(maxMonth)) maxMonth else n)
    }
    fun setFavoritesOnly(v: Boolean) = change { it.copy(favoritesOnly = v) }
    fun setIncludePhotos(v: Boolean) = _state.update { it.copy(includePhotos = v, phase = BookPhase.Idle) }

    fun toggle(id: String) = _state.update {
        it.copy(excluded = if (id in it.excluded) it.excluded - id else it.excluded + id, phase = BookPhase.Idle)
    }

    fun selectAll(select: Boolean) = _state.update {
        it.copy(excluded = if (select) emptySet() else it.entries.map { e -> e.id }.toSet(), phase = BookPhase.Idle)
    }

    private fun change(transform: (MemoryBookState) -> MemoryBookState) {
        if (_state.value.phase is BookPhase.Generating) return
        _state.update { transform(it).copy(phase = BookPhase.Idle) }
        reload()
    }

    private fun reload() {
        loadJob?.cancel()
        val s = _state.value
        val (from, to) = range(s)
        _state.update { it.copy(loading = true) }
        loadJob = viewModelScope.launch {
            val entries = repository.entriesBetween(from, to, s.favoritesOnly).filter { it.hasMeaningfulContent }
            _state.update { it.copy(loading = false, entries = entries, excluded = it.excluded.intersect(entries.map { e -> e.id }.toSet())) }
        }
    }

    private fun range(s: MemoryBookState) = if (s.period == BookPeriod.MONTH) {
        s.month.atDay(1) to s.month.atEndOfMonth()
    } else {
        s.month.withMonth(1).atDay(1) to s.month.withMonth(12).atEndOfMonth()
    }

    fun periodLabel(s: MemoryBookState = _state.value): String =
        if (s.period == BookPeriod.MONTH) DateFormats.monthYear(s.month) else s.year.toString()

    fun fileName(s: MemoryBookState = _state.value): String =
        if (s.period == BookPeriod.MONTH) "Bugun-Ne-Oldu-${s.month}.pdf" else "Bugun-Ne-Oldu-${s.year}.pdf"

    fun generate() {
        val s = _state.value
        if (s.phase is BookPhase.Generating) return
        val entries = s.selected
        if (entries.isEmpty()) {
            _state.update { it.copy(message = R.string.book_nothing_selected) }
            return
        }
        _state.update { it.copy(phase = BookPhase.Generating(0, entries.size)) }
        generateJob = viewModelScope.launch {
            try {
                val file = generator.generate(
                    MemoryBookOptions(
                        title = context.getString(if (s.period == BookPeriod.MONTH) R.string.book_title_month else R.string.book_title_year),
                        periodLabel = periodLabel(s),
                        fileName = fileName(s),
                        entries = entries,
                        includePhotos = s.includePhotos,
                        maxPhotosPerEntry = MemoryBookState.MAX_PHOTOS_PER_ENTRY,
                    ),
                ) { done, total -> _state.update { it.copy(phase = BookPhase.Generating(done, total)) } }
                _state.update { it.copy(phase = BookPhase.Ready(file)) }
            } catch (e: CancellationException) {
                _state.update { it.copy(phase = BookPhase.Idle) }
                throw e
            } catch (e: NotEnoughSpaceException) {
                _state.update { it.copy(phase = BookPhase.Idle, message = R.string.book_error_space) }
            } catch (e: OutOfMemoryError) {
                _state.update { it.copy(phase = BookPhase.Idle, message = R.string.book_error_memory) }
            } catch (e: Exception) {
                _state.update { it.copy(phase = BookPhase.Idle, message = R.string.book_error_generic) }
            }
        }
    }

    fun cancel() {
        generateJob?.cancel()
        generateJob = null
        _state.update { it.copy(phase = BookPhase.Idle, message = R.string.book_cancelled) }
    }

    /** Kullanıcının Dosyalar penceresinden seçtiği konuma kopyalar (SAF). */
    fun saveTo(uri: Uri) {
        val file = (_state.value.phase as? BookPhase.Ready)?.file ?: return
        viewModelScope.launch {
            val ok = withContext(Dispatchers.IO) {
                try {
                    context.contentResolver.openOutputStream(uri, "wt")?.use { out -> file.inputStream().use { it.copyTo(out) } } != null
                } catch (e: IOException) {
                    false
                } catch (e: SecurityException) {
                    false
                }
            }
            _state.update { it.copy(message = if (ok) R.string.book_saved else R.string.book_error_save) }
        }
    }

    fun messageShown() = _state.update { it.copy(message = null) }
}

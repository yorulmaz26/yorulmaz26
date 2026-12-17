package com.magiclumos.kararver.ui.home

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.magiclumos.kararver.data.db.DecisionSummaryRow
import com.magiclumos.kararver.data.repo.DecisionRepository
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.stateIn

class HomeViewModel(repository: DecisionRepository) : ViewModel() {
    /** null: yükleniyor */
    val recent: StateFlow<List<DecisionSummaryRow>?> = repository.observeSummaries()
        .map { it.take(3) }
        .stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), null)
}

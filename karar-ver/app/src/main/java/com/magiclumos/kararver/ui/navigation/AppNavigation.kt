package com.magiclumos.kararver.ui.navigation

import androidx.compose.runtime.Composable
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.res.stringResource
import androidx.lifecycle.createSavedStateHandle
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.navigation.NavHostController
import androidx.navigation.NavType
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.rememberNavController
import androidx.navigation.navArgument
import com.magiclumos.kararver.AppContainer
import com.magiclumos.kararver.domain.OptionText
import com.magiclumos.kararver.ui.compare.CompareScreen
import com.magiclumos.kararver.ui.compare.CompareViewModel
import com.magiclumos.kararver.ui.history.DecisionDetailScreen
import com.magiclumos.kararver.ui.history.DecisionDetailViewModel
import com.magiclumos.kararver.ui.history.HistoryScreen
import com.magiclumos.kararver.ui.history.HistoryViewModel
import com.magiclumos.kararver.ui.home.HomeScreen
import com.magiclumos.kararver.ui.home.HomeViewModel
import com.magiclumos.kararver.ui.home.QuickTemplate
import com.magiclumos.kararver.ui.onboarding.OnboardingChoice
import com.magiclumos.kararver.ui.onboarding.OnboardingScreen
import com.magiclumos.kararver.ui.quickpick.QuickPickScreen
import com.magiclumos.kararver.ui.quickpick.QuickPickViewModel
import com.magiclumos.kararver.ui.settings.SettingsScreen
import com.magiclumos.kararver.ui.settings.SettingsViewModel
import com.magiclumos.kararver.ui.yesno.YesNoScreen
import com.magiclumos.kararver.ui.yesno.YesNoViewModel

object Routes {
    const val ONBOARDING = "onboarding"
    const val HOME = "home"
    const val QUICK_PICK = "quick_pick?id={id}&tpl={tpl}"
    const val YES_NO = "yes_no"
    const val COMPARE = "compare?id={id}&tpl={tpl}"
    const val HISTORY = "history"
    const val DETAIL = "detail/{id}"
    const val SETTINGS = "settings"

    fun quickPick(id: Long? = null, tpl: QuickTemplate? = null) = "quick_pick?id=${id ?: -1}&tpl=${tpl?.name.orEmpty()}"
    fun compare(id: Long? = null, tpl: QuickTemplate? = null) = "compare?id=${id ?: -1}&tpl=${tpl?.name.orEmpty()}"
    fun detail(id: Long) = "detail/$id"
}

private val editorArgs = listOf(
    navArgument("id") { type = NavType.LongType; defaultValue = -1L },
    navArgument("tpl") { type = NavType.StringType; defaultValue = "" },
)

@Composable
private fun resolveTemplate(name: String?): Pair<String, List<String>>? {
    val t = QuickTemplate.entries.firstOrNull { it.name == name } ?: return null
    return stringResource(t.title) to OptionText.parseLines(stringResource(t.items))
}

@Composable
fun AppNavigation(
    container: AppContainer,
    startOnboarding: Boolean,
    onOnboardingDone: () -> Unit,
    navController: NavHostController = rememberNavController(),
) {
    // Başlangıç hedefi yalnızca ilk açılışta belirlenir; ayar değişince grafik yeniden kurulmaz.
    val start = rememberSaveable { if (startOnboarding) Routes.ONBOARDING else Routes.HOME }
    NavHost(navController, startDestination = start) {
        composable(Routes.ONBOARDING) {
            OnboardingScreen { choice ->
                onOnboardingDone()
                navController.navigate(Routes.HOME) { popUpTo(navController.graph.id) { inclusive = true } }
                when (choice) {
                    OnboardingChoice.LUCK -> navController.navigate(Routes.quickPick())
                    OnboardingChoice.COMPARE -> navController.navigate(Routes.compare())
                    OnboardingChoice.HOME -> Unit
                }
            }
        }
        composable(Routes.HOME) {
            HomeScreen(
                viewModel = viewModel { HomeViewModel(container.decisions) },
                onQuickPick = { navController.navigate(Routes.quickPick()) },
                onYesNo = { navController.navigate(Routes.YES_NO) },
                onCompare = { navController.navigate(Routes.compare()) },
                onHistory = { navController.navigate(Routes.HISTORY) },
                onSettings = { navController.navigate(Routes.SETTINGS) },
                onTemplate = { t -> navController.navigate(if (t.compare) Routes.compare(tpl = t) else Routes.quickPick(tpl = t)) },
                onOpenDecision = { navController.navigate(Routes.detail(it)) },
            )
        }
        composable(Routes.QUICK_PICK, arguments = editorArgs) { entry ->
            QuickPickScreen(
                viewModel = viewModel { QuickPickViewModel(container.decisions, container.picker, createSavedStateHandle()) },
                template = resolveTemplate(entry.arguments?.getString("tpl")),
                onBack = { navController.popBackStack() },
            )
        }
        composable(Routes.YES_NO) {
            YesNoScreen(
                viewModel = viewModel { YesNoViewModel(container.decisions, container.picker, createSavedStateHandle()) },
                onBack = { navController.popBackStack() },
            )
        }
        composable(Routes.COMPARE, arguments = editorArgs) { entry ->
            CompareScreen(
                viewModel = viewModel { CompareViewModel(container.decisions, createSavedStateHandle()) },
                template = resolveTemplate(entry.arguments?.getString("tpl")),
                onBack = { navController.popBackStack() },
            )
        }
        composable(Routes.HISTORY) {
            HistoryScreen(
                viewModel = viewModel { HistoryViewModel(container.decisions) },
                onBack = { navController.popBackStack() },
                onOpen = { navController.navigate(Routes.detail(it)) },
            )
        }
        composable(Routes.DETAIL, arguments = listOf(navArgument("id") { type = NavType.LongType })) {
            DecisionDetailScreen(
                viewModel = viewModel { DecisionDetailViewModel(container.decisions, createSavedStateHandle()) },
                onBack = { navController.popBackStack() },
                onEditQuickPick = { navController.navigate(Routes.quickPick(id = it)) },
                onEditCompare = { navController.navigate(Routes.compare(id = it)) },
            )
        }
        composable(Routes.SETTINGS) {
            SettingsScreen(
                viewModel = viewModel { SettingsViewModel(container.settings, container.decisions) },
                onBack = { navController.popBackStack() },
                onShowOnboarding = { navController.navigate(Routes.ONBOARDING) },
            )
        }
    }
}

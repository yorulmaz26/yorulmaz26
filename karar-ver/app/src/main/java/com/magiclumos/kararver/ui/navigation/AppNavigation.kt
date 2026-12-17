package com.magiclumos.kararver.ui.navigation

import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.remember
import androidx.compose.ui.platform.LocalContext
import com.magiclumos.kararver.BuildConfig
import com.magiclumos.kararver.data.export.HistoryCsv
import com.magiclumos.kararver.ui.cloud.AccountScreen
import com.magiclumos.kararver.ui.cloud.AccountViewModel
import com.magiclumos.kararver.ui.cloud.CloudNav
import com.magiclumos.kararver.ui.cloud.LocalCloudNav
import com.magiclumos.kararver.ui.cloud.PremiumScreen
import com.magiclumos.kararver.ui.cloud.PremiumViewModel
import androidx.compose.ui.platform.LocalResources
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.produceState
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.lifecycle.createSavedStateHandle
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.navigation.NavHostController
import androidx.navigation.NavType
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.rememberNavController
import androidx.navigation.navArgument
import com.magiclumos.kararver.AppContainer
import com.magiclumos.kararver.data.db.TemplateKind
import com.magiclumos.kararver.data.repo.TemplateDraft
import com.magiclumos.kararver.ui.compare.CompareScreen
import com.magiclumos.kararver.ui.compare.CompareViewModel
import com.magiclumos.kararver.ui.history.DecisionDetailScreen
import com.magiclumos.kararver.ui.history.DecisionDetailViewModel
import com.magiclumos.kararver.ui.history.HistoryScreen
import com.magiclumos.kararver.ui.history.HistoryViewModel
import com.magiclumos.kararver.ui.history.StatsScreen
import com.magiclumos.kararver.ui.history.StatsViewModel
import com.magiclumos.kararver.ui.home.HomeScreen
import com.magiclumos.kararver.ui.home.HomeViewModel
import com.magiclumos.kararver.ui.home.QuickTemplate
import com.magiclumos.kararver.ui.onboarding.OnboardingChoice
import com.magiclumos.kararver.ui.onboarding.OnboardingScreen
import com.magiclumos.kararver.ui.proscons.ProsConsScreen
import com.magiclumos.kararver.ui.proscons.ProsConsViewModel
import com.magiclumos.kararver.ui.quickpick.QuickPickScreen
import com.magiclumos.kararver.ui.quickpick.QuickPickViewModel
import com.magiclumos.kararver.ui.settings.SettingsScreen
import com.magiclumos.kararver.ui.settings.SettingsViewModel
import com.magiclumos.kararver.ui.templates.TemplateEditorScreen
import com.magiclumos.kararver.ui.templates.TemplateEditorViewModel
import com.magiclumos.kararver.ui.templates.TemplatesScreen
import com.magiclumos.kararver.ui.templates.TemplatesViewModel
import com.magiclumos.kararver.ui.yesno.YesNoScreen
import com.magiclumos.kararver.ui.yesno.YesNoViewModel

object Routes {
    const val ONBOARDING = "onboarding"
    const val HOME = "home"
    const val QUICK_PICK = "quick_pick?id={id}&tpl={tpl}"
    const val YES_NO = "yes_no"
    const val COMPARE = "compare?id={id}&tpl={tpl}"
    const val PROS_CONS = "pros_cons?id={id}&tpl={tpl}"
    const val HISTORY = "history"
    const val DETAIL = "detail/{id}"
    const val SETTINGS = "settings"
    const val TEMPLATES = "templates"
    const val TEMPLATE_EDIT = "template_edit?id={id}"
    const val STATS = "stats"
    const val ACCOUNT = "account"
    const val PREMIUM = "premium"

    /** Şablon parametresi: hazır şablon “b:AD”, kullanıcı şablonu “u:KİMLİK”. */
    fun builtIn(t: QuickTemplate) = "b:${t.name}"
    fun user(id: Long) = "u:$id"

    fun quickPick(id: Long? = null, tpl: String? = null) = "quick_pick?id=${id ?: -1}&tpl=${tpl.orEmpty()}"
    fun compare(id: Long? = null, tpl: String? = null) = "compare?id=${id ?: -1}&tpl=${tpl.orEmpty()}"
    fun prosCons(id: Long? = null, tpl: String? = null) = "pros_cons?id=${id ?: -1}&tpl=${tpl.orEmpty()}"
    fun detail(id: Long) = "detail/$id"
    fun templateEdit(id: Long?) = "template_edit?id=${id ?: -1}"

    fun forTemplate(kind: TemplateKind, tpl: String) = when (kind) {
        TemplateKind.QUICK_PICK -> quickPick(tpl = tpl)
        TemplateKind.COMPARE -> compare(tpl = tpl)
        TemplateKind.PROS_CONS -> prosCons(tpl = tpl)
    }
}

private val editorArgs = listOf(
    navArgument("id") { type = NavType.LongType; defaultValue = -1L },
    navArgument("tpl") { type = NavType.StringType; defaultValue = "" },
)

/** Şablon parametresini (hazır veya kullanıcı) taslağa çözer; kullanıcı şablonu veritabanından yüklenir. */
@Composable
private fun resolveTemplate(container: AppContainer, param: String?): TemplateDraft? {
    val res = LocalResources.current
    val draft by produceState<TemplateDraft?>(null, param) {
        value = when {
            param.isNullOrEmpty() -> null
            param.startsWith("b:") -> QuickTemplate.entries.firstOrNull { it.name == param.removePrefix("b:") }?.toDraft(res)
            param.startsWith("u:") -> param.removePrefix("u:").toLongOrNull()?.let { container.templates.load(it) }
            else -> null
        }
    }
    return draft
}

@Composable
fun AppNavigation(
    container: AppContainer,
    startOnboarding: Boolean,
    onOnboardingDone: () -> Unit,
    navController: NavHostController = rememberNavController(),
    openDecisionId: Long? = null,
    onOpenDecisionHandled: () -> Unit = {},
) {
    // Başlangıç hedefi yalnızca ilk açılışta belirlenir; ayar değişince grafik yeniden kurulmaz.
    val start = rememberSaveable { if (startOnboarding) Routes.ONBOARDING else Routes.HOME }
    LaunchedEffect(openDecisionId) {
        if (openDecisionId != null && openDecisionId > 0) {
            navController.navigate(Routes.detail(openDecisionId))
            onOpenDecisionHandled()
        }
    }
    val cloudNav = remember(container) {
        if (container.cloud.enabled) {
            CloudNav(
                container.cloud,
                openAccount = { navController.navigate(Routes.ACCOUNT) { launchSingleTop = true } },
                openPremium = { navController.navigate(Routes.PREMIUM) { launchSingleTop = true } },
            )
        } else null
    }
    CompositionLocalProvider(LocalCloudNav provides cloudNav) {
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
                viewModel = viewModel { HomeViewModel(container.decisions, container.clock) },
                onQuickPick = { navController.navigate(Routes.quickPick()) },
                onYesNo = { navController.navigate(Routes.YES_NO) },
                onCompare = { navController.navigate(Routes.compare()) },
                onHistory = { navController.navigate(Routes.HISTORY) },
                onSettings = { navController.navigate(Routes.SETTINGS) },
                onTemplate = { t -> navController.navigate(Routes.forTemplate(t.kind, Routes.builtIn(t))) },
                onOpenDecision = { navController.navigate(Routes.detail(it)) },
                onProsCons = { navController.navigate(Routes.prosCons()) },
                onTemplates = { navController.navigate(Routes.TEMPLATES) },
            )
        }
        composable(Routes.QUICK_PICK, arguments = editorArgs) { entry ->
            val tpl = resolveTemplate(container, entry.arguments?.getString("tpl"))
            QuickPickScreen(
                viewModel = viewModel { QuickPickViewModel(container.decisions, container.picker, createSavedStateHandle()) },
                template = tpl?.let { it.name to it.options },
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
            val tpl = resolveTemplate(container, entry.arguments?.getString("tpl"))
            val vm = viewModel { CompareViewModel(container.decisions, createSavedStateHandle()) }
            LaunchedEffect(tpl) { tpl?.let { vm.prefillTemplate(it.name, it.options, it.criteria, it.category) } }
            CompareScreen(viewModel = vm, template = null, onBack = { navController.popBackStack() })
        }
        composable(Routes.PROS_CONS, arguments = editorArgs) { entry ->
            val tpl = resolveTemplate(container, entry.arguments?.getString("tpl"))
            val vm = viewModel { ProsConsViewModel(container.decisions, createSavedStateHandle()) }
            LaunchedEffect(tpl) { tpl?.let { vm.prefill(it.name, it.options, it.category) } }
            ProsConsScreen(viewModel = vm, onBack = { navController.popBackStack() })
        }
        composable(Routes.HISTORY) {
            HistoryScreen(
                viewModel = viewModel { HistoryViewModel(container.decisions, container.reminders, container.clock) },
                onBack = { navController.popBackStack() },
                onOpen = { navController.navigate(Routes.detail(it)) },
                onStats = { navController.navigate(Routes.STATS) },
                exportCsv = { notes -> HistoryCsv.build(container.decisions, notes) },
            )
        }
        composable(Routes.STATS) {
            StatsScreen(viewModel { StatsViewModel(container.decisions) }, onBack = { navController.popBackStack() })
        }
        composable(Routes.DETAIL, arguments = listOf(navArgument("id") { type = NavType.LongType })) {
            DecisionDetailScreen(
                viewModel = viewModel { DecisionDetailViewModel(container.decisions, container.reminders, createSavedStateHandle(), container.clock) },
                onBack = { navController.popBackStack() },
                onEditQuickPick = { navController.navigate(Routes.quickPick(id = it)) },
                onEditCompare = { navController.navigate(Routes.compare(id = it)) },
                onEditProsCons = { navController.navigate(Routes.prosCons(id = it)) },
            )
        }
        composable(Routes.TEMPLATES) {
            TemplatesScreen(
                viewModel = viewModel { TemplatesViewModel(container.templates) { container.canCreateTemplate() } },
                onBack = { navController.popBackStack() },
                onUseBuiltIn = { t ->
                    container.cloud.telemetry.track("template_used", mapOf("kind" to t.kind.name))
                    navController.navigate(Routes.forTemplate(t.kind, Routes.builtIn(t)))
                },
                onUseUser = { t ->
                    container.cloud.telemetry.track("template_used", mapOf("kind" to t.kind.name))
                    navController.navigate(Routes.forTemplate(t.kind, Routes.user(t.id)))
                },
                onEdit = { navController.navigate(Routes.templateEdit(it)) },
            )
        }
        composable(Routes.TEMPLATE_EDIT, arguments = listOf(navArgument("id") { type = NavType.LongType; defaultValue = -1L })) {
            TemplateEditorScreen(
                viewModel = viewModel { TemplateEditorViewModel(container.templates, createSavedStateHandle()) { container.canCreateTemplate() } },
                onDone = { navController.popBackStack() },
            )
        }
        composable(Routes.SETTINGS) {
            SettingsScreen(
                viewModel = viewModel { SettingsViewModel(container.settings, container.decisions, container.templates, container.reminders) },
                onBack = { navController.popBackStack() },
                onShowOnboarding = { navController.navigate(Routes.ONBOARDING) },
                onAccount = { cloudNav?.openAccount?.invoke() },
                onPremium = { cloudNav?.openPremium?.invoke() },
            )
        }
        composable(Routes.ACCOUNT) {
            val ctx = LocalContext.current.applicationContext
            AccountScreen(
                vm = viewModel { AccountViewModel(container.cloud, AccountViewModel.scheduler(ctx)) },
                onBack = { navController.popBackStack() },
                onPremium = { cloudNav?.openPremium?.invoke() },
            )
        }
        composable(Routes.PREMIUM) {
            PremiumScreen(
                vm = viewModel { PremiumViewModel(container.cloud, BuildConfig.PREMIUM_PRODUCT_ID) },
                onBack = { navController.popBackStack() },
                onAccount = { cloudNav?.openAccount?.invoke() },
            )
        }
    }
    }
}

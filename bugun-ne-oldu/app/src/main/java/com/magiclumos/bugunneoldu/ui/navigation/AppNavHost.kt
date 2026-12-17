package com.magiclumos.bugunneoldu.ui.navigation

import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.AutoStories
import androidx.compose.material.icons.filled.CalendarMonth
import androidx.compose.material.icons.filled.Home
import androidx.compose.material.icons.filled.Person
import androidx.compose.material.icons.outlined.Add
import androidx.compose.material.icons.outlined.AutoStories
import androidx.compose.material.icons.outlined.CalendarMonth
import androidx.compose.material.icons.outlined.Home
import androidx.compose.material.icons.outlined.Person
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.foundation.text.BasicText
import androidx.compose.foundation.text.TextAutoSize
import androidx.compose.material3.LocalContentColor
import androidx.compose.material3.LocalTextStyle
import androidx.compose.ui.unit.sp
import androidx.compose.material3.NavigationBarItemDefaults
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.layout.layout
import androidx.compose.ui.unit.Constraints
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.navigation.NavDestination.Companion.hasRoute
import androidx.navigation.NavDestination.Companion.hierarchy
import androidx.navigation.NavGraph.Companion.findStartDestination
import androidx.navigation.NavHostController
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.currentBackStackEntryAsState
import androidx.navigation.compose.rememberNavController
import com.magiclumos.bugunneoldu.R
import com.magiclumos.bugunneoldu.ui.calendar.CalendarScreen
import com.magiclumos.bugunneoldu.ui.detail.EntryDetailScreen
import com.magiclumos.bugunneoldu.ui.detail.PhotoViewerScreen
import com.magiclumos.bugunneoldu.ui.editor.EditorScreen
import com.magiclumos.bugunneoldu.ui.home.HomeScreen
import com.magiclumos.bugunneoldu.ui.lock.LockSetupScreen
import com.magiclumos.bugunneoldu.ui.memories.MemoriesScreen
import com.magiclumos.bugunneoldu.ui.stats.StatsScreen
import com.magiclumos.bugunneoldu.ui.book.MemoryBookScreen
import com.magiclumos.bugunneoldu.ui.profile.AboutScreen
import com.magiclumos.bugunneoldu.ui.profile.DataManagementScreen
import com.magiclumos.bugunneoldu.ui.profile.PrivacyScreen
import com.magiclumos.bugunneoldu.ui.profile.ProfileScreen
import com.magiclumos.bugunneoldu.ui.capsule.CapsuleDetailScreen
import com.magiclumos.bugunneoldu.ui.capsule.CapsuleListScreen
import com.magiclumos.bugunneoldu.ui.capsule.NewCapsuleScreen
import com.magiclumos.bugunneoldu.ui.events.EventDetailScreen
import com.magiclumos.bugunneoldu.ui.events.EventEditorScreen
import com.magiclumos.bugunneoldu.ui.events.EventListScreen
import com.magiclumos.bugunneoldu.ui.events.LinkEntriesScreen
import com.magiclumos.bugunneoldu.ui.media.VideoPlayerScreen
import kotlin.reflect.KClass

private data class TopLevel(
    val route: Any,
    val routeClass: KClass<*>,
    val label: Int,
    val icon: ImageVector,
    val selectedIcon: ImageVector,
)

private val topLevels = listOf(
    TopLevel(HomeRoute, HomeRoute::class, R.string.nav_home, Icons.Outlined.Home, Icons.Filled.Home),
    TopLevel(CalendarRoute, CalendarRoute::class, R.string.nav_calendar, Icons.Outlined.CalendarMonth, Icons.Filled.CalendarMonth),
    TopLevel(MemoriesRoute, MemoriesRoute::class, R.string.nav_memories, Icons.Outlined.AutoStories, Icons.Filled.AutoStories),
    TopLevel(ProfileRoute, ProfileRoute::class, R.string.nav_profile, Icons.Outlined.Person, Icons.Filled.Person),
)

enum class LaunchTarget { NEW_ENTRY, CAPSULES }

@Composable
fun AppRoot(launchTarget: LaunchTarget?, onLaunchTargetHandled: () -> Unit) {
    val navController = rememberNavController()
    val backStack by navController.currentBackStackEntryAsState()
    val destination = backStack?.destination
    val showBottomBar = destination == null || topLevels.any { t -> destination.hierarchy.any { it.hasRoute(t.routeClass) } }

    LaunchedEffect(launchTarget) {
        when (launchTarget) {
            LaunchTarget.NEW_ENTRY -> navController.navigate(EditorRoute())
            LaunchTarget.CAPSULES -> navController.navigate(CapsulesRoute) { launchSingleTop = true }
            null -> return@LaunchedEffect
        }
        onLaunchTargetHandled()
    }

    Scaffold(
        contentWindowInsets = WindowInsets(0),
        bottomBar = {
            if (showBottomBar) BottomBar(navController, destination)
        },
    ) { padding ->
        NavHost(
            navController = navController,
            startDestination = HomeRoute,
            modifier = Modifier.fillMaxSize().padding(padding),
            enterTransition = { fadeIn() },
            exitTransition = { fadeOut() },
        ) {
            composable<HomeRoute> {
                HomeScreen(
                    onNewEntry = { navController.navigate(EditorRoute()) },
                    onOpenEntry = { navController.navigate(EntryDetailRoute(it)) },
                    onEditEntry = { navController.navigate(EditorRoute(entryId = it)) },
                    onSeeAll = { navController.navigateTopLevel(MemoriesRoute) },
                    onOpenCapsules = { navController.navigate(CapsulesRoute) },
                    onOpenEvent = { navController.navigate(EventDetailRoute(it)) },
                )
            }
            composable<CalendarRoute> {
                CalendarScreen(
                    onOpenEntry = { navController.navigate(EntryDetailRoute(it)) },
                    onNewEntryForDay = { navController.navigate(EditorRoute(dateEpochDay = it.toEpochDay())) },
                    onOpenEvents = { navController.navigate(EventsRoute) },
                    onOpenEvent = { navController.navigate(EventDetailRoute(it)) },
                    onNewEventForDay = { navController.navigate(EventEditorRoute(dateEpochDay = it.toEpochDay())) },
                )
            }
            composable<MemoriesRoute> {
                MemoriesScreen(
                    onOpenEntry = { navController.navigate(EntryDetailRoute(it)) },
                    onNewEntry = { navController.navigate(EditorRoute()) },
                    onOpenCapsules = { navController.navigate(CapsulesRoute) },
                    onOpenEvent = { navController.navigate(EventDetailRoute(it)) },
                    onOpenBook = { navController.navigate(MemoryBookRoute) },
                )
            }
            composable<ProfileRoute> {
                ProfileScreen(
                    onOpenLockSetup = { navController.navigate(LockSetupRoute) },
                    onOpenData = { navController.navigate(DataManagementRoute) },
                    onOpenPrivacy = { navController.navigate(PrivacyRoute) },
                    onOpenAbout = { navController.navigate(AboutRoute) },
                    onOpenStats = { navController.navigate(StatsRoute) },
                    onOpenBook = { navController.navigate(MemoryBookRoute) },
                    onOpenCloud = { navController.navigate(CloudRoute) },
                    onOpenPremium = { navController.navigate(PremiumRoute) },
                    onOpenAi = { navController.navigate(AiRoute) },
                    onOpenTheme = { navController.navigate(ThemeRoute) },
                )
            }
            composable<EditorRoute> {
                EditorScreen(
                    onClose = { navController.popBackStack() },
                    onOpenVideo = { navController.navigate(VideoPlayerRoute(it)) },
                    onSaved = { id ->
                        val prev = navController.previousBackStackEntry?.destination
                        if (prev?.hasRoute(EntryDetailRoute::class) == true) {
                            navController.popBackStack()
                        } else {
                            navController.navigate(EntryDetailRoute(id)) {
                                popUpTo<EditorRoute> { inclusive = true }
                            }
                        }
                    },
                )
            }
            composable<EntryDetailRoute> {
                EntryDetailScreen(
                    onBack = { navController.popBackStack() },
                    onEdit = { navController.navigate(EditorRoute(entryId = it)) },
                    onOpenPhoto = { id, index -> navController.navigate(PhotoViewerRoute(id, index)) },
                    onOpenVideo = { navController.navigate(VideoPlayerRoute(it)) },
                    onOpenEvent = { navController.navigate(EventDetailRoute(it)) },
                )
            }
            composable<CapsulesRoute> {
                CapsuleListScreen(
                    onBack = { navController.popBackStack() },
                    onNew = { navController.navigate(NewCapsuleRoute) },
                    onOpen = { navController.navigate(CapsuleDetailRoute(it)) },
                )
            }
            composable<NewCapsuleRoute> {
                NewCapsuleScreen(
                    onClose = { navController.popBackStack() },
                    onSealed = { id ->
                        navController.navigate(CapsuleDetailRoute(id)) { popUpTo<NewCapsuleRoute> { inclusive = true } }
                    },
                )
            }
            composable<EventsRoute> {
                EventListScreen(
                    onBack = { navController.popBackStack() },
                    onNew = { navController.navigate(EventEditorRoute()) },
                    onOpen = { navController.navigate(EventDetailRoute(it)) },
                )
            }
            composable<EventEditorRoute> {
                EventEditorScreen(
                    onClose = { navController.popBackStack() },
                    onSaved = { id ->
                        val prev = navController.previousBackStackEntry?.destination
                        if (prev?.hasRoute(EventDetailRoute::class) == true) {
                            navController.popBackStack()
                        } else {
                            navController.navigate(EventDetailRoute(id)) { popUpTo<EventEditorRoute> { inclusive = true } }
                        }
                    },
                )
            }
            composable<EventDetailRoute> {
                EventDetailScreen(
                    onBack = { navController.popBackStack() },
                    onEdit = { navController.navigate(EventEditorRoute(eventId = it)) },
                    onOpenEntry = { navController.navigate(EntryDetailRoute(it)) },
                    onLinkEntries = { navController.navigate(LinkEntriesRoute(it)) },
                )
            }
            composable<LinkEntriesRoute> { LinkEntriesScreen(onBack = { navController.popBackStack() }) }
            composable<CapsuleDetailRoute> { CapsuleDetailScreen(onBack = { navController.popBackStack() }) }
            composable<VideoPlayerRoute> { VideoPlayerScreen(onBack = { navController.popBackStack() }) }
            composable<PhotoViewerRoute> { PhotoViewerScreen(onClose = { navController.popBackStack() }) }
            composable<LockSetupRoute> { LockSetupScreen(onDone = { navController.popBackStack() }) }
            composable<DataManagementRoute> { DataManagementScreen(onBack = { navController.popBackStack() }) }
            composable<PrivacyRoute> { PrivacyScreen(onBack = { navController.popBackStack() }) }
            composable<AboutRoute> { AboutScreen(onBack = { navController.popBackStack() }) }
            composable<StatsRoute> { StatsScreen(onBack = { navController.popBackStack() }) }
            composable<MemoryBookRoute> { MemoryBookScreen(onBack = { navController.popBackStack() }) }
            composable<CloudRoute> {
                com.magiclumos.bugunneoldu.ui.cloud.CloudScreen(
                    onBack = { navController.popBackStack() },
                    onOpenConflicts = { navController.navigate(ConflictsRoute) },
                )
            }
            composable<ThemeRoute> {
                com.magiclumos.bugunneoldu.ui.theme.ThemeScreen(
                    onBack = { navController.popBackStack() },
                    onOpenPremium = { navController.navigate(PremiumRoute) },
                )
            }
            composable<AiRoute> {
                com.magiclumos.bugunneoldu.ui.ai.AiScreen(
                    onBack = { navController.popBackStack() },
                    onOpenEntry = { navController.navigate(EntryDetailRoute(it)) },
                    onOpenPremium = { navController.navigate(PremiumRoute) },
                )
            }
            composable<PremiumRoute> { com.magiclumos.bugunneoldu.ui.premium.PremiumScreen(onBack = { navController.popBackStack() }) }
            composable<ConflictsRoute> { com.magiclumos.bugunneoldu.ui.cloud.ConflictsScreen(onBack = { navController.popBackStack() }) }
        }
    }
}

private fun NavHostController.navigateTopLevel(route: Any) {
    navigate(route) {
        popUpTo(graph.findStartDestination().id) { saveState = true }
        launchSingleTop = true
        restoreState = true
    }
}

@Composable
private fun BottomBar(navController: NavHostController, destination: androidx.navigation.NavDestination?) {
    NavigationBar(containerColor = MaterialTheme.colorScheme.surfaceContainerLowest, tonalElevation = 0.dp) {
        val items = topLevels.take(2) + listOf(null) + topLevels.drop(2)
        items.forEach { item ->
            if (item == null) {
                NavigationBarItem(
                    selected = false,
                    onClick = { navController.navigate(EditorRoute()) },
                    icon = {
                        // 40 dp daire çizilir ama yerleşimde diğer simgeler gibi 24 dp yer kaplar; etiketler aynı hizada kalır.
                        Surface(
                            shape = CircleShape,
                            color = MaterialTheme.colorScheme.primary,
                            modifier = Modifier.layout { measurable, _ ->
                                val big = 40.dp.roundToPx()
                                val slot = 24.dp.roundToPx()
                                val p = measurable.measure(Constraints.fixed(big, big))
                                layout(slot, slot) { p.place((slot - big) / 2, (slot - big) / 2) }
                            },
                        ) {
                            Box(contentAlignment = Alignment.Center) {
                                Icon(Icons.Outlined.Add, contentDescription = null, tint = MaterialTheme.colorScheme.onPrimary)
                            }
                        }
                    },
                    label = { NavLabel(stringResource(R.string.nav_new_entry)) },
                    colors = NavigationBarItemDefaults.colors(unselectedTextColor = MaterialTheme.colorScheme.onSurfaceVariant),
                )
            } else {
                val selected = destination?.hierarchy?.any { it.hasRoute(item.routeClass) } == true
                NavigationBarItem(
                    selected = selected,
                    onClick = { navController.navigateTopLevel(item.route) },
                    icon = { Icon(if (selected) item.selectedIcon else item.icon, contentDescription = null) },
                    label = { NavLabel(stringResource(item.label)) },
                    colors = NavigationBarItemDefaults.colors(
                        indicatorColor = MaterialTheme.colorScheme.primaryContainer,
                        selectedIconColor = MaterialTheme.colorScheme.primary,
                        selectedTextColor = MaterialTheme.colorScheme.primary,
                        unselectedIconColor = MaterialTheme.colorScheme.onSurfaceVariant,
                        unselectedTextColor = MaterialTheme.colorScheme.onSurfaceVariant,
                    ),
                )
            }
        }
    }
}

/**
 * Alt menü etiketi: dar ekranlarda ve uzun çevirilerde (ör. "Ana Sayfa", "Nouvelle note") kırpılmak yerine
 * 10 sp'ye kadar küçülür; yalnızca bu da yetmezse üç nokta ile kısaltılır.
 */
@Composable
private fun NavLabel(text: String) {
    val style = LocalTextStyle.current
    BasicText(
        text = text,
        style = style.copy(color = LocalContentColor.current),
        maxLines = 1,
        overflow = TextOverflow.Ellipsis,
        autoSize = TextAutoSize.StepBased(minFontSize = 10.sp, maxFontSize = style.fontSize, stepSize = 0.5.sp),
    )
}

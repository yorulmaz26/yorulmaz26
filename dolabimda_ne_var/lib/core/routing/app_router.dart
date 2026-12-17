import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/screen_map.dart';
import '../design_system/coming_soon_screen.dart';
import '../flags/feature_registry.dart';
import '../localization/l10n.dart';
import '../persistence/device_prefs.dart';
import '../design_system/components.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Bir rota → FeatureGate(featureId). Ekran oluşturucu [screenBuilders]
/// eşlemesinden gelir; kodu olmayan özellikler ComingSoonScreen gösterir.
GoRoute _feature(
  String featureId,
  String path, {
  List<RouteBase> routes = const [],
  bool root = false,
}) {
  return GoRoute(
    path: path,
    name: featureId,
    parentNavigatorKey: root ? rootNavigatorKey : null,
    routes: routes,
    builder: (context, state) {
      final b = screenBuilders[featureId];
      return FeatureGate(
        key: ValueKey('gate:$featureId:${state.uri}'),
        featureId: featureId,
        builder: b == null ? null : (ctx) => b(ctx, state),
      );
    },
  );
}

/// Kayıttaki rota kalıbının son bölümünü (ebeveynine göre göreli) döndürür.
String _rel(FeatureRegistry reg, String id, String parentRoute) {
  final r = reg.byId(id).route;
  assert(r.startsWith('$parentRoute/'), '$r, $parentRoute altında değil');
  return r.substring(parentRoute.length + 1);
}

List<RouteBase> buildRoutes(FeatureRegistry reg) {
  GoRoute f(String id, {List<RouteBase> routes = const []}) =>
      _feature(id, reg.byId(id).route, routes: routes);
  GoRoute c(String id, String parent, {List<RouteBase> routes = const []}) =>
      _feature(id, _rel(reg, id, parent), routes: routes);
  GoRoute rootFull(String id) => _feature(id, reg.byId(id).route, root: true);

  return [
    // Açılış ve hesap akışı: alt menü olmadan tam ekran.
    rootFull('splash'),
    rootFull('welcome_language'),
    rootFull('onboarding'),
    rootFull('welcome_auth'),
    rootFull('onboarding_style'),
    rootFull('auth_sign_in'),
    rootFull('auth_sign_up'),
    rootFull('auth_verify'),
    rootFull('auth_reset'),

    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AppShell(shell: shell),
      branches: [
        // 1) Ana Sayfa
        StatefulShellBranch(
          routes: [
            f('home'),
            f('notifications'),
            f('daily_style'),
            f('style_chat'),
            f(
              'shopping',
              routes: [
                c('shopping_add', '/shopping'),
                c('shopping_item', '/shopping'),
                c('shopping_analyze', '/shopping'),
              ],
            ),
            f('travel'),
            f('inspiration'),
            f('special_events'),
          ],
        ),
        // 2) Dolabım
        StatefulShellBranch(
          routes: [
            f(
              'wardrobe',
              routes: [
                c('wardrobe_add', '/wardrobe'),
                c('wardrobe_batch', '/wardrobe'),
                c('wardrobe_filter', '/wardrobe'),
                c('wardrobe_care_basic', '/wardrobe'),
                c('wardrobe_care_advanced', '/wardrobe'),
                c('wardrobe_locations', '/wardrobe'),
                c('wardrobe_archive', '/wardrobe'),
                c('wardrobe_capsule', '/wardrobe'),
                c('wardrobe_optimize', '/wardrobe'),
                c('wardrobe_import', '/wardrobe'),
                c('wardrobe_challenges', '/wardrobe'),
                c(
                  'wardrobe_item',
                  '/wardrobe',
                  routes: [c('wardrobe_item_edit', '/wardrobe/item/:id')],
                ),
              ],
            ),
          ],
        ),
        // 3) Kombinler (+ Takvim alt sekmesi)
        StatefulShellBranch(
          routes: [
            f(
              'outfits',
              routes: [
                c('outfits_create', '/outfits'),
                c('outfits_suggest_basic', '/outfits'),
                c('outfits_suggest_advanced', '/outfits'),
                c('outfits_try_on', '/outfits'),
                c('outfits_one_five', '/outfits'),
                c('outfits_replace', '/outfits'),
                c('outfits_mood', '/outfits'),
                c('outfits_recreate', '/outfits'),
                c('outfits_refresh', '/outfits'),
                c('outfits_poll', '/outfits'),
                c('outfits_couple', '/outfits'),
                c('outfits_accessories', '/outfits'),
                c(
                  'outfit_detail',
                  '/outfits',
                  routes: [c('outfit_edit', '/outfits/:id')],
                ),
              ],
            ),
            f(
              'calendar',
              routes: [
                c('calendar_week_plan', '/calendar'),
                c('calendar_weather', '/calendar'),
                c('calendar_journal', '/calendar'),
                c('calendar_day', '/calendar'),
              ],
            ),
          ],
        ),
        // 4) Stil Dünyası (V1: Yakında)
        StatefulShellBranch(
          routes: [
            f(
              'style_world',
              routes: [
                for (final d in reg.childrenOf('style_world'))
                  c(d.featureId, '/style-world'),
              ],
            ),
          ],
        ),
        // 5) Profil
        StatefulShellBranch(
          routes: [
            f(
              'profile',
              routes: [
                c('profile_settings', '/profile'),
                c('profile_privacy', '/profile'),
                c('profile_style_basic', '/profile'),
                c('profile_style_advanced', '/profile'),
                c('profile_stats_basic', '/profile'),
                c('profile_stats_advanced', '/profile'),
                c('profile_account', '/profile'),
                c('profile_permissions', '/profile'),
                c('profile_support', '/profile'),
                c('profile_appearance', '/profile'),
                c('profile_color_analysis', '/profile'),
                c('profile_sizes', '/profile'),
                c('profile_family', '/profile'),
                c('profile_sync', '/profile'),
                c('profile_premium', '/profile'),
              ],
            ),
          ],
        ),
      ],
    ),
  ];
}

/// Açılış akışı sırası: marka → dil → onboarding → giriş/üye ol/misafir →
/// stil tercihleri → ana sayfa. Tamamlanan adım tekrar gösterilmez.
String? onboardingRedirect(AppSettings s, String location) {
  const flow = [
    '/splash',
    '/welcome/language',
    '/onboarding',
    '/welcome/auth',
    '/onboarding/style',
  ];
  final path = Uri.parse(location).path;
  if (path == '/splash' || path.startsWith('/auth/')) return null;
  String? required;
  if (!s.languageChosen) {
    required = '/welcome/language';
  } else if (!s.onboardingDone) {
    required = '/onboarding';
  } else if (!s.authChoiceDone) {
    required = '/welcome/auth';
  } else if (!s.stylePrefsDone) {
    required = '/onboarding/style';
  }
  if (required != null) return path == required ? null : required;
  if (flow.contains(path)) return '/home';
  return null;
}

class _RouterRefresh extends ChangeNotifier {
  void ping() => notifyListeners();
}

final routerProvider = Provider<GoRouter>((ref) {
  // Rota ağacı yalnız kayıt YAPISINA bağlıdır (kullanılabilirlik FeatureGate
  // içinde izlenir); izlemek, oturum/Premium değişiminde router'ı yeniden
  // kurup kullanıcıyı açılış ekranına atardı.
  final reg = ref.read(featureRegistryProvider);
  final refresh = _RouterRefresh();
  ref.listen(appSettingsProvider, (_, _) => refresh.ping());
  ref.onDispose(refresh.dispose);
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: refresh,
    routes: buildRoutes(reg),
    redirect: (context, state) =>
        onboardingRedirect(ref.read(appSettingsProvider), state.uri.toString()),
    errorBuilder: (context, state) => AppScaffold(
      title: context.tr('state.not_found.title'),
      body: EmptyState(
        icon: Icons.explore_off_outlined,
        title: context.tr('state.not_found.title'),
        message: context.tr('state.not_found.message'),
        actionLabel: context.tr('tab.home'),
        onAction: () => context.go('/home'),
      ),
    ),
  );
  ref.onDispose(router.dispose);
  return router;
});

/// Beş sabit alt sekmeli ana iskelet. Her sekmenin kendi navigasyon yığını
/// vardır; aktif sekmeye tekrar dokunmak o sekmenin köküne döner.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  static const tabs = [
    (AppTab.home, 'tab.home', Icons.home_outlined, Icons.home_rounded),
    (
      AppTab.wardrobe,
      'tab.wardrobe',
      Icons.checkroom_outlined,
      Icons.checkroom_rounded,
    ),
    (AppTab.outfits, 'tab.outfits', Icons.style_outlined, Icons.style_rounded),
    (
      AppTab.styleWorld,
      'tab.style_world',
      Icons.explore_outlined,
      Icons.explore_rounded,
    ),
    (
      AppTab.profile,
      'tab.profile',
      Icons.person_outline_rounded,
      Icons.person_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      // Sekme etiketleri: <360dp 0.9×, <400dp 1.0×, daha genişte en fazla 1.3× (kelime ortasından kırılmasın);
      // tam metin ipucu ve ekran okuyucu etiketinde korunur.
      bottomNavigationBar: MediaQuery.withClampedTextScaling(
        maxScaleFactor: switch (MediaQuery.sizeOf(context).width) {
          < 360 => 0.9,
          < 400 => 1.0,
          _ => 1.3,
        },
        child: NavigationBar(
          key: const Key('bottom_nav'),
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (i) =>
              shell.goBranch(i, initialLocation: i == shell.currentIndex),
          destinations: [
            for (final t in tabs)
              NavigationDestination(
                key: Key('tab_${appTabIds[t.$1]}'),
                icon: Icon(t.$3),
                selectedIcon: Icon(t.$4),
                label: context.tr(t.$2),
                tooltip: context.tr(t.$2),
              ),
          ],
        ),
      ),
    );
  }
}

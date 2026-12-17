// V3 regresyon matrisi (otomatik kısım).
// Boyutlar: 6 dil × sade/detaylı × açık/koyu/sistem tema × misafir/üye/Premium
// × çevrimiçi/çevrimdışı = 216 kombinasyon. Tamamı yerine her İKİLİ değer
// çiftini en az bir kez kapsayan (all-pairs) deterministik bir alt küme
// çalıştırılır; her satırda beş sabit sekme, Takvim, Premium, senkron,
// sanal deneme ve kapalı Stil Dünyası açılır. Kalan kombinasyonlar ve gerçek
// cihaz/ağ davranışı docs/v3-regression-matrix.md'deki manuel listededir.
import 'package:dolabimda_ne_var/core/entitlements/entitlements.dart';
import 'package:dolabimda_ne_var/core/flags/capabilities.dart';
import 'package:dolabimda_ne_var/core/localization/l10n.dart';
import 'package:dolabimda_ne_var/core/routing/app_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_auth.dart';
import '../helpers/test_app.dart';
import 'package:dolabimda_ne_var/app/app.dart';

const dims = <List<String>>[
  ['tr', 'en', 'it', 'de', 'fr', 'es'],
  ['simple', 'detailed'],
  ['light', 'dark', 'system'],
  ['guest', 'member', 'premium'],
  ['online', 'offline'],
];

/// Basit açgözlü all-pairs üretimi (deterministik).
List<List<int>> allPairs(List<int> sizes) {
  final uncovered = <String>{};
  for (var a = 0; a < sizes.length; a++) {
    for (var b = a + 1; b < sizes.length; b++) {
      for (var x = 0; x < sizes[a]; x++) {
        for (var y = 0; y < sizes[b]; y++) {
          uncovered.add('$a:$x|$b:$y');
        }
      }
    }
  }
  int gain(List<int> r) {
    var g = 0;
    for (var a = 0; a < r.length; a++) {
      for (var b = a + 1; b < r.length; b++) {
        if (uncovered.contains('$a:${r[a]}|$b:${r[b]}')) g++;
      }
    }
    return g;
  }

  List<List<int>> all = [[]];
  for (final s in sizes) {
    all = [for (final p in all) for (var i = 0; i < s; i++) [...p, i]];
  }
  final rows = <List<int>>[];
  while (uncovered.isNotEmpty) {
    var best = all.first;
    var bestGain = -1;
    for (final r in all) {
      final g = gain(r);
      if (g > bestGain) {
        best = r;
        bestGain = g;
      }
    }
    rows.add(best);
    for (var a = 0; a < best.length; a++) {
      for (var b = a + 1; b < best.length; b++) {
        uncovered.remove('$a:${best[a]}|$b:${best[b]}');
      }
    }
  }
  return rows;
}

void main() {
  final rows = allPairs([for (final d in dims) d.length]);

  test('all-pairs kapsaması tam ve makul boyutta', () {
    expect(rows.length, lessThanOrEqualTo(24));
    for (var a = 0; a < dims.length; a++) {
      for (var b = a + 1; b < dims.length; b++) {
        for (var x = 0; x < dims[a].length; x++) {
          for (var y = 0; y < dims[b].length; y++) {
            expect(rows.any((r) => r[a] == x && r[b] == y), isTrue);
          }
        }
      }
    }
  });

  for (final r in rows) {
    final lang = dims[0][r[0]], density = dims[1][r[1]], theme = dims[2][r[2]];
    final account = dims[3][r[3]], net = dims[4][r[4]];
    testWidgets('$lang/$density/$theme/$account/$net', (t) async {
      final auth = FakeAuthService(offline: false);
      if (account != 'guest') {
        auth.seedUser('qa@example.com', 'Passw0rd!');
        await auth.signInWithEmail('qa@example.com', 'Passw0rd!');
      }
      final env = await createTestEnv(
        prefs: onboardedPrefs(lang: lang, density: density, theme: theme),
        auth: auth,
      );
      t.view.physicalSize = const Size(360, 780) * 2;
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      addTearDown(() async {
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 1));
        await t.runAsync(() => env.db.close());
      });
      await t.pumpWidget(ProviderScope(
        overrides: [
          ...env.overrides,
          if (account == 'premium')
            hasPremiumProvider.overrideWith((ref) => Stream.value(true)),
        ],
        child: const DolabimdaNeVarApp(),
      ));
      await t.pump(const Duration(seconds: 4));
      await passSplash(t);
      await settle(t);
      final c = ProviderScope.containerOf(
          t.element(find.byType(Navigator).first));
      // Çevrimiçi: sunucu yetenekleri yüklendi; çevrimdışı: hiçbiri.
      c.read(capabilitiesProvider.notifier)
          .set(net == 'online' ? Capability.all.toSet() : const {});
      auth.offline = net == 'offline';
      final l = L10n(lang);

      Future<void> go(String loc) async {
        c.read(routerProvider).go(loc);
        await settle(t);
        expect(t.takeException(), isNull, reason: loc);
      }

      for (final tab in ['/home', '/wardrobe', '/outfits', '/calendar', '/profile']) {
        await go(tab);
      }
      // Alt menü seçilen dilde.
      for (final k in ['tab.home', 'tab.wardrobe', 'tab.outfits', 'tab.style_world', 'tab.profile']) {
        expect(find.text(l.t(k)), findsWidgets, reason: '$lang $k');
      }
      // Stil Dünyası: moderasyon hazır olmadığından her durumda Yakında.
      await go('/style-world');
      expect(find.byKey(const Key('coming_soon_screen')), findsOneWidget);
      // Bulut özellikleri: çevrimdışıyken dürüst "geçici olarak kullanılamıyor".
      await go('/profile/sync');
      expect(find.byKey(const Key('temporarily_unavailable')),
          net == 'offline' ? findsOneWidget : findsNothing);
      await go('/outfits/try-on');
      expect(find.byKey(const Key('temporarily_unavailable')),
          net == 'offline' ? findsOneWidget : findsNothing);
      await go('/profile/premium');
      if (net == 'online') {
        expect(find.byKey(const Key('temporarily_unavailable')), findsNothing);
      }
      // Kartlar asla "Yakında" etiketiyle aktif V2 özelliğini gizlemez.
      await go('/wardrobe/capsule');
      expect(find.byKey(const Key('coming_soon_screen')), findsNothing);
    });
  }

  // En dar desteklenen ekranda (320 dp) her dil ve görünümde ana sekmeler ve
  // Takvim taşmasız açılır (uzun Almanca/Fransızca/İspanyolca etiketler).
  for (final lang in dims[0]) {
    for (final density in dims[1]) {
      testWidgets('320dp taşma yok – $lang/$density', (t) async {
        await pumpApp(t,
            size: const Size(320, 640),
            prefs: onboardedPrefs(lang: lang, density: density));
        for (final loc in ['/home', '/wardrobe', '/outfits', '/calendar', '/style-world', '/profile', '/profile/settings']) {
          await goTo(t, loc);
          expect(t.takeException(), isNull, reason: '$lang $density $loc');
        }
      });
    }
  }
}

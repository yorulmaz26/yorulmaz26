// V1 ana ekranlarının golden referansları: kadın/erkek × detaylı/sade ×
// açık/koyu varyantları. Saat ve veri sabittir (gerçek dışı demo verisi
// YALNIZCA test ortamındadır; görselsiz kayıtlar kullanılır).
// Güncelleme: flutter test test/goldens --update-goldens
// Referanslar docs/baseline/v1/ dizinine de kopyalanır.
import 'package:dolabimda_ne_var/core/app_providers.dart';
import 'package:dolabimda_ne_var/features/calendar/data/calendar_repository.dart';
import 'package:dolabimda_ne_var/features/outfits/data/outfit_repository.dart';
import 'package:dolabimda_ne_var/features/outfits/domain/outfit_models.dart';
import 'package:dolabimda_ne_var/features/shopping/data/shopping_repository.dart';
import 'package:dolabimda_ne_var/features/shopping/domain/shopping_models.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/wardrobe_repository.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/wardrobe_models.dart';
import 'package:dolabimda_ne_var/core/notifications/local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dolabimda_ne_var/core/localization/languages.dart';

import '../helpers/fake_auth.dart';
import '../helpers/test_app.dart';

final fixedNow = DateTime(2026, 3, 11, 9, 30); // Çarşamba
DateTime clock() => fixedNow;

String garmentId = '';

Future<void> seed(TestEnv env) async {
  const owner = 'guest-test';
  final w = WardrobeRepository(env.db, owner, clock);
  await w.ensureSeed();
  final top = await w.create(
    const GarmentModel(
      id: '',
      wardrobeId: '',
      categoryId: 'cat.tops',
      subcategoryId: 'cat.tops.shirt',
      name: 'Beyaz gömlek',
      colors: ['#F5F5F2'],
      noPhoto: true,
      favorite: true,
      priceMinor: 79990,
      currency: 'TRY',
      seasons: {Season.spring},
    ),
  );
  final bottom = await w.create(
    const GarmentModel(
      id: '',
      wardrobeId: '',
      categoryId: 'cat.bottoms',
      subcategoryId: 'cat.bottoms.jeans',
      name: 'Koyu kot',
      colors: ['#1F2A44'],
      noPhoto: true,
      priceMinor: 119990,
      currency: 'TRY',
    ),
  );
  final shoes = await w.create(
    const GarmentModel(
      id: '',
      wardrobeId: '',
      categoryId: 'cat.shoes',
      subcategoryId: 'cat.shoes.sneakers',
      name: 'Beyaz spor ayakkabı',
      colors: ['#F5F5F2'],
      noPhoto: true,
    ),
  );
  await w.create(
    const GarmentModel(
      id: '',
      wardrobeId: '',
      categoryId: 'cat.outerwear',
      subcategoryId: 'cat.outerwear.trench',
      name: 'Bej trençkot',
      colors: ['#D8C3A5'],
      noPhoto: true,
      status: GarmentStatus.laundry,
    ),
  );
  garmentId = top;
  final o = OutfitRepository(env.db, owner, clock);
  final outfit = await o.create(
    OutfitDraft(
      name: 'Ofis günü',
      pieces: [
        DraftPiece(OutfitSlot.top, top),
        DraftPiece(OutfitSlot.bottom, bottom),
        DraftPiece(OutfitSlot.shoes, shoes),
      ],
    ),
  );
  final c = CalendarRepository(env.db, owner, clock, NoopLocalNotifications());
  final today = await c.planOutfit('2026-03-11', outfit);
  await c.planOutfit('2026-03-09', outfit).then(c.confirmWorn);
  await c.planOutfit('2026-03-13', outfit);
  expect(today, isNotEmpty);
  final s = ShoppingRepository(env.db, owner, clock);
  await s.add(
    const ShoppingEntry(
      id: '',
      name: 'Siyah bot',
      categoryId: 'cat.shoes',
      estPriceMinor: 249900,
      currency: 'TRY',
      priority: 1,
    ),
  );
  await s.add(
    const ShoppingEntry(id: '', name: 'İpek fular', kind: ShoppingKind.want),
  );
}

const variants = {
  'feminine_detailed_light': ('feminine', 'detailed', 'light'),
  'masculine_simple_light': ('masculine', 'simple', 'light'),
  'feminine_detailed_dark': ('feminine', 'detailed', 'dark'),
  'masculine_simple_dark': ('masculine', 'simple', 'dark'),
};

final screens = <String, String Function()>{
  'home': () => '/home',
  'wardrobe': () => '/wardrobe',
  'garment_detail': () => '/wardrobe/item/$garmentId',
  'outfits': () => '/outfits',
  'calendar': () => '/calendar',
  'shopping': () => '/shopping',
  'stats': () => '/profile/stats/basic',
  'profile': () => '/profile',
  'sign_in': () => '/auth/sign-in',
  'coming_soon': () => '/outfits/recreate',
};

void main() {
  for (final v in variants.entries) {
    for (final sc in screens.entries) {
      testWidgets('${sc.key} – ${v.key}', (t) async {
        final (look, density, theme) = v.value;
        // Gerçek gölgeler (test varsayılanı gölgeyi siyah çerçeve çizer).
        debugDisableShadows = false;
        try {
          await pumpApp(
            t,
            prefs: onboardedPrefs(look: look, density: density, theme: theme),
            auth: FakeAuthService(),
            clock: clock,
            seed: seed,
          );
          await goTo(t, sc.value());
          await t.pump(const Duration(milliseconds: 500));
          await settle(t);
          await decodeImages(t);
          expect(t.takeException(), isNull);
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('screens/${sc.key}__${v.key}.png'),
          );
        } finally {
          debugDisableShadows = true;
        }
      });
    }
  }

  // Altı dilde ana ekran ve alt menü (uzun Almanca/Fransızca metinler dahil).
  for (final lang in supportedLanguageCodes) {
    testWidgets('home – $lang', (t) async {
      debugDisableShadows = false;
      try {
        await pumpApp(
          t,
          prefs: onboardedPrefs(lang: lang, look: 'feminine'),
          auth: FakeAuthService(),
          clock: clock,
          seed: seed,
        );
        await goTo(t, '/home');
        await t.pump(const Duration(milliseconds: 500));
        await settle(t);
        expect(t.takeException(), isNull);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('locales/home__$lang.png'),
        );
      } finally {
        debugDisableShadows = true;
      }
    });
  }

  testWidgets('dar ekran (320 dp) ve 2.0 yazı ölçeğinde taşma yok', (t) async {
    await pumpApp(
      t,
      size: const Size(320, 640),
      textScale: 2.0,
      clock: clock,
      seed: seed,
      prefs: onboardedPrefs(look: 'feminine'),
    );
    for (final sc in screens.entries) {
      await goTo(t, sc.value());
      await t.pump(const Duration(milliseconds: 500));
      await settle(t);
      expect(t.takeException(), isNull, reason: sc.key);
    }
  });

  // Saat sağlayıcısının gerçekten kullanıldığını garanti eder.
  test('clockProvider override edilebilir', () async {
    final env = await createTestEnv(clock: clock);
    final c = env.container();
    expect(c.read(clockProvider)(), fixedNow);
    c.dispose();
  });
}

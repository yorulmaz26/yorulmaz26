import 'package:dolabimda_ne_var/app/app.dart';
import 'package:dolabimda_ne_var/core/cloud/cloud_backend.dart';
import 'package:dolabimda_ne_var/core/entitlements/entitlements.dart';
import 'package:dolabimda_ne_var/core/flags/capabilities.dart';
import 'package:dolabimda_ne_var/core/privacy/consents.dart';
import 'package:dolabimda_ne_var/core/routing/app_router.dart';
import 'package:dolabimda_ne_var/features/ai_billing/data/ai_services.dart';
import 'package:dolabimda_ne_var/features/ai_billing/data/billing.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/wardrobe_repository.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/wardrobe_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_auth.dart';
import '../../helpers/test_app.dart';
import 'fakes.dart';

class _NoSpeech implements SpeechInput {
  @override
  Future<bool> start({required String localeTag, required void Function(String, bool) onText}) async {
    onText('siyah pantolonla ne giysem', true);
    return true;
  }

  @override
  Future<void> stop() async {}
}

const uid = 'uid-ali@example.com';

Future<(TestEnv, ProviderContainer)> _start(
  WidgetTester t, {
  required FakeCloudBackend backend,
  bool signedIn = true,
  FakeBillingGateway? gateway,
  Future<void> Function(TestEnv env)? seed,
}) async {
  final auth = FakeAuthService();
  if (signedIn) {
    auth.seedUser('ali@example.com', 'dogru123');
    await auth.signInWithEmail('ali@example.com', 'dogru123');
  }
  final env = await createTestEnv(auth: auth);
  if (seed != null) await seed(env);
  t.view.physicalSize = const Size(412, 915) * 2;
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(ProviderScope(
    overrides: [
      ...env.overrides,
      cloudBackendProvider.overrideWithValue(backend),
      consentMirrorProvider.overrideWithValue(FakeMirror()),
      speechInputProvider.overrideWithValue(_NoSpeech()),
      tryOnUploaderProvider.overrideWithValue(FakeUploader()),
      billingGatewayProvider.overrideWithValue(gateway ?? FakeBillingGateway()),
    ],
    child: const DolabimdaNeVarApp(),
  ));
  await t.pump(const Duration(seconds: 4));
  await passSplash(t);
  await settle(t);
  final c = ProviderScope.containerOf(t.element(find.byType(Navigator).first));
  c.read(capabilitiesProvider.notifier).set(Capability.all.toSet());
  return (env, c);
}

Future<void> _go(WidgetTester t, ProviderContainer c, String loc) async {
  c.read(routerProvider).go(loc);
  await settle(t);
}

Future<void> _stop(WidgetTester t, TestEnv env) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 1));
  await t.runAsync(() => env.db.close());
}

Future<String> _seedGarment(TestEnv env) async {
  final w = WardrobeRepository(env.db, uid, DateTime.now);
  await w.ensureSeed();
  return w.create(const GarmentModel(
    id: '',
    wardrobeId: '',
    categoryId: 'cat.bottoms',
    subcategoryId: 'cat.bottoms.trousers',
    name: 'Siyah pantolon',
    colors: ['#1B1B1B'],
    noPhoto: true,
  ));
}

void main() {
  testWidgets('stil sohbeti: misafir giriş ister, sunucuya gitmez', (t) async {
    final backend = FakeCloudBackend();
    final (env, c) = await _start(t, backend: backend, signedIn: false);
    await _go(t, c, '/style-chat');
    expect(find.byKey(const Key('cloud_sign_in_required')), findsOneWidget);
    expect(find.byKey(const Key('chat_consent_switch')), findsNothing);
    await t.enterText(find.byKey(const Key('chat_input')), 'ne giysem');
    await t.tap(find.byKey(const Key('chat_send')));
    await settle(t);
    expect(find.byKey(const Key('chat_fallback_note')), findsWidgets);
    expect(backend.calls, isEmpty);
    await _stop(t, env);
  });

  testWidgets('stil sohbeti: rıza kapısı, yabancı kimlik süzme, kota, silme', (t) async {
    final backend = FakeCloudBackend();
    late String gid;
    final (env, c) = await _start(t, backend: backend, seed: (e) async => gid = await _seedGarment(e));
    await _go(t, c, '/style-chat');
    expect(find.byKey(const Key('chat_consent_switch')), findsOneWidget);

    // Rıza kapalı: gönderim yerel yedeğe düşer, hiçbir şey gönderilmez.
    await t.enterText(find.byKey(const Key('chat_input')), 'ne giysem');
    await t.tap(find.byKey(const Key('chat_send')));
    await settle(t);
    expect(backend.calls, isEmpty);
    expect(find.byKey(const Key('chat_fallback_note')), findsWidgets);

    // Rızayı aç.
    await t.ensureVisible(find.byKey(const Key('chat_consent_switch')));
    await t.tap(find.byKey(const Key('chat_consent_switch')));
    await settle(t);
    expect(await t.runAsync(() => ConsentRepository(env.db, uid, DateTime.now).isGranted(ConsentKind.ai)),
        isTrue);

    backend.reply('styleChat', {
      'status': 'ok',
      'answer': {
        'reply': 'Siyah pantolonla beyaz bir üst dene.',
        'outfits': [
          {'garmentIds': [gid, 'someone-elses-id'], 'reason': 'kontrast'},
          {'garmentIds': ['foreign-only'], 'reason': 'x'},
        ],
        'missingSuggestions': ['beyaz gömlek'],
      },
      'quota': {'remainingDay': 4, 'remainingMonth': 29,
                'dayReset': '2026-12-18T00:00:00.000Z', 'tier': 'free'},
    });
    // Mikrofon: metin önce düzenlenebilir alana gelir, otomatik gönderilmez.
    await t.tap(find.byKey(const Key('chat_mic')));
    await settle(t);
    expect(find.text('siyah pantolonla ne giysem'), findsOneWidget);
    expect(backend.count('styleChat'), 0);
    await t.tap(find.byKey(const Key('chat_send')));
    await settle(t);
    expect(backend.count('styleChat'), 1);
    expect(backend.calls.last.$2.keys.toSet(), {'text', 'locale', 'requestId'}); // fotoğraf/dolap içeriği gönderilmez
    final list = find.descendant(
        of: find.byKey(const Key('chat_list')), matching: find.byType(Scrollable)).first;
    await t.scrollUntilVisible(find.byKey(const Key('chat_outfit_0')), 200, scrollable: list);
    expect(find.byKey(const Key('chat_outfit_0')), findsOneWidget);
    expect(find.text('Siyah pantolon'), findsWidgets);
    expect(find.byKey(const Key('chat_outfit_1')), findsNothing);
    expect(find.byKey(const Key('quota_badge')), findsOneWidget);
    expect(find.textContaining('Bugün 4 hak'), findsOneWidget);
    expect(find.textContaining('Bu ay 29 hak'), findsOneWidget);
    expect(find.textContaining('Yenilenme:'), findsOneWidget);
    await t.scrollUntilVisible(find.byKey(const Key('chat_missing')), 200, scrollable: list);
    expect(find.byKey(const Key('chat_missing')), findsOneWidget);
    expect(find.text('beyaz gömlek'), findsOneWidget);

    // AI kurulu değil → dürüst yerel yedek.
    backend.fail('styleChat', const CloudCallError('ai_not_configured'));
    await t.enterText(find.byKey(const Key('chat_input')), 'yarın?');
    await t.tap(find.byKey(const Key('chat_send')));
    await settle(t);
    expect(find.byKey(const Key('chat_fallback_note')), findsWidgets);

    // Sohbeti sil.
    await t.tap(find.byKey(const Key('chat_clear')));
    await settle(t);
    await t.tap(find.byType(FilledButton).last);
    await settle(t);
    expect(await t.runAsync(() => env.db.select(env.db.aiChatMessages).get()), isEmpty);
    await _stop(t, env);
  });

  testWidgets('sanal deneme: uyarılar ve rıza olmadan başlatılamaz', (t) async {
    final backend = FakeCloudBackend();
    final (env, c) = await _start(t, backend: backend, seed: (e) async {
      await _seedGarment(e);
      // Premium özellik: sunucu hakkı önbellekte.
      await EntitlementRepository(e.db, uid).cacheServerState(
          EntitlementSnapshot(productId: 'premium_monthly', status: EntitlementStatus.active,
              expiresAt: DateTime.now().toUtc().add(const Duration(days: 30))),
          DateTime.now().toUtc());
    });
    await _go(t, c, '/outfits/try-on');
    expect(find.byKey(const Key('tryon_warnings')), findsOneWidget);
    expect(find.byKey(const Key('tryon_consent_switch')), findsOneWidget);
    final start = find.byKey(const Key('tryon_start'));
    await t.scrollUntilVisible(start, 300, scrollable: find.byType(Scrollable).first);
    await t.tap(start);
    await settle(t);
    expect(backend.calls, isEmpty);
    await _stop(t, env);
  });

  testWidgets('premium: ürün yapılandırılmadıysa dürüst durum ve tablo; fiyat yok', (t) async {
    final backend = FakeCloudBackend();
    final (env, c) = await _start(t, backend: backend);
    await _go(t, c, '/profile/premium');
    expect(find.byKey(const Key('premium_status')), findsOneWidget);
    expect(find.byKey(const Key('premium_store_unavailable')), findsOneWidget);
    expect(find.textContaining('₺'), findsNothing);
    await t.scrollUntilVisible(find.byKey(const Key('premium_table')), 300,
        scrollable: find.byType(Scrollable).first);
    expect(find.byKey(const Key('premium_table')), findsOneWidget);
    await _stop(t, env);
  });

  testWidgets('premium: misafir giriş ister', (t) async {
    final (env, c) = await _start(t, backend: FakeCloudBackend(), signedIn: false);
    await _go(t, c, '/profile/premium');
    expect(find.byKey(const Key('cloud_sign_in_required')), findsOneWidget);
    await _stop(t, env);
  });
}

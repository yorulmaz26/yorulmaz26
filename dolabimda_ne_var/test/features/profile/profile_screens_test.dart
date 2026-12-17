import 'package:dolabimda_ne_var/core/localization/languages.dart';
import 'package:dolabimda_ne_var/core/persistence/device_prefs.dart';
import 'package:dolabimda_ne_var/features/profile/data/notification_prefs_repository.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/wardrobe_repository.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/wardrobe_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_auth.dart';
import '../../helpers/test_app.dart';
import 'feature_test_utils.dart';

const _shirt =
    GarmentModel(id: '', wardrobeId: '', categoryId: 'cat.tops', noPhoto: true);

Future<void> seedGarment(WidgetTester t, TestEnv env, String owner,
        [String? other]) =>
    t.runAsync(() async {
      for (final o in [owner, ?other]) {
        final r = WardrobeRepository(env.db, o, DateTime.now);
        await r.ensureSeed();
        await r.create(_shirt);
      }
    });

Future<List<GarmentModel>> garmentsOf(
        WidgetTester t, TestEnv env, String owner) async =>
    (await t.runAsync(
        () => WardrobeRepository(env.db, owner, DateTime.now).all()))!;

/// Açık onay diyaloğundaki ana (onay) düğmesine basar.
Future<void> confirm(WidgetTester t) => t.tap(find.descendant(
    of: find.byType(AlertDialog), matching: find.byType(FilledButton)));

Future<void> waitReal(WidgetTester t, [int rounds = 8]) async {
  for (var i = 0; i < rounds; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    await t.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  testWidgets('ayarlar: dil değişimi arayüzü anında çevirir', (t) async {
    await pumpFeatureApp(t, location: '/profile/settings');
    expect(find.text('Dil'), findsWidgets);
    await tapKey(t, 'settings_lang_en');
    expect(find.text('Theme'), findsWidgets);
    expect(containerOf(t).read(appSettingsProvider).languageCode, 'en');
    await tapKey(t, 'settings_lang_it');
    expect(find.text('Tema'), findsWidgets);
    expect(containerOf(t).read(appSettingsProvider).languagePref, 'it');
    // Cihaz dili: test ortamında İngilizce; seçim 'system' olarak saklanır.
    await t.drag(find.byKey(const Key('settings_list')), const Offset(0, 3000));
    await t.pumpAndSettle();
    await tapKey(t, 'settings_lang_system');
    final s = containerOf(t).read(appSettingsProvider);
    expect(s.languagePref, 'system');
    expect(supportedLanguageCodes, contains(s.languageCode));
  });

  testWidgets('ayarlar: izin yoksa hatırlatma açılmaz', (t) async {
    final env = await pumpFeatureApp(t, location: '/profile/settings');
    await revealKey(t, 'settings_reminder');
    await tapAndWait(t, 'settings_reminder', settle: true);
    expect(find.textContaining('Bildirim izni verilmedi'), findsOneWidget);
    final pref = await t.runAsync(() =>
        NotificationPrefsRepository(env.db, 'guest-test', DateTime.now)
            .watch()
            .first);
    expect(pref!.enabled, isFalse);
  });

  testWidgets('gizlilik: yerel verileri sil yalnız aktif sahibi siler', (t) async {
    final env = await pumpFeatureApp(t, location: '/profile/privacy');
    await seedGarment(t, env, 'guest-test', 'uid-other');
    await tapKey(t, 'privacy_delete_local');
    expect(find.byType(AlertDialog), findsOneWidget);
    await confirm(t);
    await waitReal(t);
    await t.pumpAndSettle();
    expect(find.text('Yerel veriler silindi.'), findsOneWidget);
    expect(await garmentsOf(t, env, 'guest-test'), isEmpty);
    expect(await garmentsOf(t, env, 'uid-other'), hasLength(1));
  });

  testWidgets('gizlilik: iptal edilirse hiçbir şey silinmez', (t) async {
    final env = await pumpFeatureApp(t, location: '/profile/privacy');
    await seedGarment(t, env, 'guest-test');
    await tapKey(t, 'privacy_delete_local');
    await t.tap(find.text('Vazgeç').last);
    await t.pumpAndSettle();
    expect(await garmentsOf(t, env, 'guest-test'), hasLength(1));
  });

  testWidgets('hesap silme: yakın tarihli giriş istenir, sonra silinir',
      (t) async {
    final auth = FakeAuthService()..seedUser('ali@example.com', 'dogru123');
    await auth.signInWithEmail('ali@example.com', 'dogru123');
    auth.requireRecentLoginForDelete = true;
    final env = await pumpFeatureApp(t, auth: auth, location: '/profile/account');
    await seedGarment(t, env, 'uid-ali@example.com');
    await t.pumpAndSettle();

    await tapKey(t, 'account_delete');
    await confirm(t);
    await waitReal(t);
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('reauth_dialog')), findsOneWidget);
    await t.enterText(find.byKey(const Key('reauth_password')), 'dogru123');
    await t.tap(find.byKey(const Key('reauth_confirm')));
    await waitReal(t);
    await t.pump(const Duration(milliseconds: 400));
    // Hesap silindi; yerel veriler de silinsin mi?
    expect(find.text('Bu hesaba ait, bu cihazdaki yerel veriler de silinsin mi?'),
        findsOneWidget);
    await confirm(t);
    await waitReal(t);
    await t.pump(const Duration(milliseconds: 400));
    expect(auth.currentUser, isNull);
    expect(find.byKey(const Key('home_screen')), findsOneWidget);
    expect(await garmentsOf(t, env, 'uid-ali@example.com'), isEmpty);
  });

  testWidgets('hesap silme: yanlış parola anlaşılır hata, hesap kalır', (t) async {
    final auth = FakeAuthService()..seedUser('ali@example.com', 'dogru123');
    await auth.signInWithEmail('ali@example.com', 'dogru123');
    auth.requireRecentLoginForDelete = true;
    await pumpFeatureApp(t, auth: auth, location: '/profile/account');
    await tapKey(t, 'account_delete');
    await confirm(t);
    await waitReal(t);
    await t.pump(const Duration(milliseconds: 400));
    await t.enterText(find.byKey(const Key('reauth_password')), 'yanlis');
    await t.tap(find.byKey(const Key('reauth_confirm')));
    await waitReal(t);
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('account_error')), findsOneWidget);
    expect(auth.currentUser, isNotNull);
  });

  testWidgets('profil: misafir giriş/üye ol seçeneklerini görür', (t) async {
    await pumpFeatureApp(t, location: '/profile');
    expect(find.byKey(const Key('profile_header')), findsOneWidget);
    await revealKey(t, 'profile_sign_in');
    expect(find.byKey(const Key('profile_sign_in')), findsOneWidget);
  });

  testWidgets('profil: sağlayıcısı kurulu olmayan bulut özelliği dürüstçe geçici kapalı (aile)', (t) async {
    await pumpFeatureApp(t, location: '/profile');
    await tapKey(t, 'tile_profile_family');
    expect(find.byKey(const Key('temporarily_unavailable')), findsOneWidget);
    expect(find.byKey(const Key('coming_soon_screen')), findsNothing);
  });
}

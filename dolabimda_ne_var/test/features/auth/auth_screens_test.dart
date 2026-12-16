import 'package:dolabimda_ne_var/core/app_providers.dart';
import 'package:dolabimda_ne_var/features/wardrobe/data/wardrobe_repository.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/wardrobe_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_auth.dart';
import '../profile/feature_test_utils.dart';

Future<void> enter(WidgetTester t, String key, String text) async {
  await revealKey(t, key);
  await t.enterText(find.byKey(Key(key)), text);
  await t.pump();
}

void main() {
  testWidgets('üye ol: doğrulama hataları gösterilir, istek gönderilmez',
      (t) async {
    final auth = FakeAuthService();
    await pumpFeatureApp(t, auth: auth, location: '/auth/sign-up');
    await enter(t, 'sign_up_email', 'gecersiz');
    await enter(t, 'sign_up_password', 'kisa');
    await enter(t, 'sign_up_password2', 'farkli');
    await tapKey(t, 'sign_up_submit');
    expect(find.text('Geçerli bir e-posta adresi gir.'), findsOneWidget);
    expect(find.text('Parola en az 8 karakter olmalı ve harf ile rakam içermeli.'),
        findsOneWidget);
    expect(find.text('Parolalar eşleşmiyor.'), findsOneWidget);
    expect(auth.currentUser, isNull);
    expect(auth.verificationEmailsSent, 0);
  });

  testWidgets('üye ol → doğrulama ekranı → doğrulandı', (t) async {
    final auth = FakeAuthService();
    await pumpFeatureApp(t, auth: auth, location: '/auth/sign-up');
    await enter(t, 'sign_up_email', 'ayse@example.com');
    await enter(t, 'sign_up_password', 'parola123');
    await enter(t, 'sign_up_password2', 'parola123');
    await tapKey(t, 'sign_up_submit');
    await settleDb(t);
    expect(find.byKey(const Key('verify_check')), findsOneWidget);
    expect(auth.verificationEmailsSent, 1);

    // Henüz doğrulanmadı: dürüst hata.
    await tapKey(t, 'verify_check');
    expect(find.textContaining('henüz doğrulanmamış'), findsOneWidget);

    // Tekrar gönder: bekleme süresi başlar.
    await tapKey(t, 'verify_resend');
    expect(auth.verificationEmailsSent, 2);
    expect(find.text('Doğrulama e-postası gönderildi.'), findsOneWidget);

    auth.markVerified('ayse@example.com');
    await tapKey(t, 'verify_check');
    await settleDb(t);
    expect(find.byKey(const Key('verify_check')), findsNothing);
    await t.pump(const Duration(seconds: 61));
  });

  testWidgets('giriş: yanlış parola anlaşılır mesaj gösterir', (t) async {
    final auth = FakeAuthService()..seedUser('ali@example.com', 'dogru123');
    await pumpFeatureApp(t, auth: auth, location: '/auth/sign-in');
    await enter(t, 'sign_in_email', 'ali@example.com');
    await enter(t, 'sign_in_password', 'yanlis123');
    await tapKey(t, 'sign_in_submit');
    expect(find.byKey(const Key('auth_error')), findsOneWidget);
    expect(find.text('E-posta veya parola hatalı.'), findsOneWidget);
    expect(auth.currentUser, isNull);
  });

  testWidgets('giriş: çevrimdışı hata mesajı', (t) async {
    final auth = FakeAuthService(offline: true);
    await pumpFeatureApp(t, auth: auth, location: '/auth/sign-in');
    await enter(t, 'sign_in_email', 'ali@example.com');
    await enter(t, 'sign_in_password', 'dogru123');
    await tapKey(t, 'sign_in_submit');
    expect(find.byKey(const Key('auth_error')), findsOneWidget);
  });

  testWidgets('giriş başarılı: misafir verisi varsa aktarım sorulur ve taşınır',
      (t) async {
    final auth = FakeAuthService()..seedUser('ali@example.com', 'dogru123');
    final env = await pumpFeatureApp(t, auth: auth, location: '/auth/sign-in');
    await t.runAsync(() async {
      final r = WardrobeRepository(env.db, 'guest-test', DateTime.now);
      await r.ensureSeed();
      await r.create(const GarmentModel(
          id: '', wardrobeId: '', categoryId: 'cat.tops', noPhoto: true));
    });
    await enter(t, 'sign_in_email', 'ali@example.com');
    await enter(t, 'sign_in_password', 'dogru123');
    await tapAndWait(t, 'sign_in_submit');
    expect(find.byKey(const Key('migration_dialog')), findsOneWidget);
    await tapAndWait(t, 'migration_transfer');
    final moved = await t.runAsync(
        () => WardrobeRepository(env.db, 'uid-ali@example.com', DateTime.now).all());
    expect(moved, hasLength(1));
    expect(containerOf(t).read(ownerIdProvider), 'uid-ali@example.com');
  });

  testWidgets('parola sıfırlama gönderildi bilgisini gösterir', (t) async {
    final auth = FakeAuthService();
    await pumpFeatureApp(t, auth: auth, location: '/auth/reset');
    await enter(t, 'reset_email', 'ali@example.com');
    await tapKey(t, 'reset_submit');
    expect(find.byKey(const Key('reset_sent')), findsOneWidget);
    expect(auth.resetEmailsSent, 1);
  });
}

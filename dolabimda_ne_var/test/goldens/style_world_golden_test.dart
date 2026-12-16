// Stil Dünyası ve V3 marka/affiliate yer tutucuları için TEST-ONLY golden
// referanslar. Üretimde bu ekranlar ComingSoonScreen arkasındadır.
// Güncellemek için: flutter test test/goldens --update-goldens
import 'package:dolabimda_ne_var/core/design_system/app_theme.dart';
import 'package:dolabimda_ne_var/core/design_system/app_tokens.dart';
import 'package:dolabimda_ne_var/core/localization/l10n.dart';
import 'package:dolabimda_ne_var/features/style_world/data/social_repository.dart';
import 'package:dolabimda_ne_var/features/style_world/presentation/style_world_components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fixtures/style_world_fixtures.dart';

Widget _wrap(Widget child, {LookProfile look = LookProfile.neutral, Brightness b = Brightness.light, LookDensity d = LookDensity.detailed}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.build(profile: look, brightness: b, density: d),
    locale: const Locale('tr'),
    supportedLocales: supportedLocales,
    localizationsDelegates: const [L10n.delegate, ...GlobalMaterialLocalizations.delegates],
    home: child,
  );
}

Future<void> _size(WidgetTester t, [Size s = const Size(412, 915)]) async {
  t.view.physicalSize = s;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

void main() {
  testWidgets('Keşfet akışı + gönderi kartı (kadın/detaylı, açık)', (t) async {
    await _size(t, const Size(412, 1400));
    await t.pumpWidget(_wrap(
      ExploreFeedLayout(cards: [
        PostCard(post: fixturePostFull, author: fixtureAuthor),
        PostCard(post: fixturePostSparse, author: fixtureAuthor),
      ]),
      look: LookProfile.feminine,
    ));
    await t.pumpAndSettle();
    await expectLater(find.byType(ExploreFeedLayout),
        matchesGoldenFile('style_world/explore_feminine_light.png'));
  });

  testWidgets('Gönderi kartı (erkek/sade, koyu)', (t) async {
    await _size(t, const Size(412, 1100));
    await t.pumpWidget(_wrap(
      Scaffold(body: SingleChildScrollView(child: Padding(
        padding: const EdgeInsets.all(16),
        child: PostCard(post: fixturePostSparse, author: fixtureAuthor),
      ))),
      look: LookProfile.masculine, b: Brightness.dark, d: LookDensity.simple,
    ));
    await t.pumpAndSettle();
    expect(find.text('Fiyat bilgisi paylaşılmadı'), findsWidgets);
    await expectLater(find.byType(PostCard),
        matchesGoldenFile('style_world/post_card_masculine_dark.png'));
  });

  testWidgets('Paylaşım düzenleyicisi', (t) async {
    await _size(t, const Size(412, 1100));
    await t.pumpWidget(_wrap(const PublishEditorLayout()));
    await t.pumpAndSettle();
    await expectLater(find.byType(PublishEditorLayout),
        matchesGoldenFile('style_world/publish_editor.png'));
  });

  testWidgets('V3 marka ve affiliate yer tutucuları', (t) async {
    await _size(t, const Size(412, 400));
    await t.pumpWidget(_wrap(const Scaffold(body: Padding(
      padding: EdgeInsets.all(16),
      child: Column(children: [
        BrandPlaceholderCard(),
        SizedBox(height: 16),
        AffiliateDisclosureCard(),
      ]),
    ))));
    await t.pumpAndSettle();
    await expectLater(find.byType(Scaffold),
        matchesGoldenFile('style_world/v3_brand_affiliate.png'));
  });

  test('V1 üretiminde sosyal API çağrısı yapılamaz', () async {
    const repo = DisabledSocialRepository();
    expect(() => repo.feed(), throwsA(isA<SocialDisabledException>()));
    expect(() => repo.like('x'), throwsA(isA<SocialDisabledException>()));
    expect(() => repo.publish(fixturePostFull), throwsA(isA<SocialDisabledException>()));
  });

  test('toplam fiyat yalnızca tüm fiyatlar biliniyorsa hesaplanır', () {
    expect(fixturePostFull.totalPrice!.minor, 219980);
    expect(fixturePostSparse.totalPrice, isNull);
  });
}

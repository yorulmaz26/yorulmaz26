import 'package:dolabimda_ne_var/core/persistence/device_prefs.dart';
import 'package:dolabimda_ne_var/features/profile/data/user_prefs_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../profile/feature_test_utils.dart';

void main() {
  testWidgets('boş tercihlerle tam akış: dil → tanıtım → misafir → stil atla → ana sayfa',
      (t) async {
    final env = await pumpFeatureApp(t, prefs: {});
    expect(find.byKey(const Key('language_screen')), findsOneWidget);
    await tapKey(t, 'lang_en');
    expect(find.byKey(const Key('onboarding_screen')), findsOneWidget);
    expect(find.text('Continue'), findsWidgets);
    await tapKey(t, 'onb_next');
    await tapKey(t, 'onb_next');
    await tapKey(t, 'onb_next');
    expect(find.byKey(const Key('auth_choice_screen')), findsOneWidget);
    await tapKey(t, 'choice_guest');
    expect(find.byKey(const Key('style_prefs_screen')), findsOneWidget);
    await tapKey(t, 'style_skip');
    expect(find.byKey(const Key('home_screen')), findsOneWidget);
    final s = containerOf(t).read(appSettingsProvider);
    expect(s.languageChosen, isTrue);
    expect(s.onboardingDone, isTrue);
    expect(s.authChoiceDone, isTrue);
    expect(s.stylePrefsDone, isTrue);
    // Atlanan stil tercihleri için sahte veri üretilmez.
    final rows = await t.runAsync(() => env.db.select(env.db.userPrefs).get());
    expect(rows, isEmpty);
  });

  testWidgets('tanıtım atlanabilir ve stil tercihleri kaydedilir', (t) async {
    await pumpFeatureApp(t, prefs: {'lang': 'tr', 'lang_chosen': true});
    expect(find.byKey(const Key('onboarding_screen')), findsOneWidget);
    await tapKey(t, 'onb_skip');
    await tapKey(t, 'choice_guest');
    await tapKey(t, 'gender_female');
    await tapKey(t, 'tag_casual');
    await tapKey(t, 'style_save');
    expect(find.byKey(const Key('home_screen')), findsOneWidget);
    final c = containerOf(t);
    final p = (await t.runAsync(() => c.read(userPrefsRepositoryProvider).get()))!;
    expect(p.genderPref, 'female');
    expect(p.styleTags, contains('casual'));
  });

  testWidgets('giriş seçimi giriş ekranını açar; tamamlanmış sayılmaz', (t) async {
    await pumpFeatureApp(t,
        prefs: {'lang': 'tr', 'lang_chosen': true, 'onboarding_done': true});
    expect(find.byKey(const Key('auth_choice_screen')), findsOneWidget);
    await tapKey(t, 'choice_sign_in');
    expect(find.byKey(const Key('sign_in_submit')), findsOneWidget);
    expect(containerOf(t).read(appSettingsProvider).authChoiceDone, isFalse);
  });
}

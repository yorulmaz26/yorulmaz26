import 'auth_strings.dart';
import 'calendar_strings.dart';
import 'core_strings.dart';
import 'home_strings.dart';
import 'notifications_strings.dart';
import 'onboarding_strings.dart';
import 'outfits_strings.dart';
import 'profile_strings.dart';
import 'shopping_strings.dart';
import 'stats_strings.dart';
import 'style_world_strings.dart';
import 'wardrobe_strings.dart';

/// Tüm metin tabloları (anahtar → [tr, en, de, fr, es, ar]).
/// Her özellik kendi dosyasına sahiptir; çakışan anahtar test ile yakalanır.
const stringTables = <String, Map<String, List<String>>>{
  'core': coreStrings,
  'wardrobe': wardrobeStrings,
  'outfits': outfitsStrings,
  'calendar': calendarStrings,
  'shopping': shoppingStrings,
  'stats': statsStrings,
  'profile': profileStrings,
  'auth': authStrings,
  'onboarding': onboardingStrings,
  'home': homeStrings,
  'notifications': notificationsStrings,
  'style_world': styleWorldStrings,
};

final Map<String, List<String>> allStrings = {
  for (final t in stringTables.values) ...t,
};

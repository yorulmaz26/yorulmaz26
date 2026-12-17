import '../../../app/screen_map.dart';
import 'couple_screen.dart';
import 'family_screen.dart';
import 'poll_screens.dart';
import 'sync_screen.dart';

/// V2 bulut ekranları (featureId → ekran). Kayıttaki `requires` yeteneği
/// sunucuda yoksa rota kapısı "geçici olarak kullanılamıyor" gösterir.
final Map<String, ScreenBuilder> cloudScreens = {
  'profile_sync': (c, s) => const SyncScreen(),
  'profile_family': (c, s) => FamilyScreen(initialInvite: s.uri.queryParameters['invite']),
  'outfits_couple': (c, s) => const CoupleScreen(),
  'outfits_poll': (c, s) => const PollScreen(),
};

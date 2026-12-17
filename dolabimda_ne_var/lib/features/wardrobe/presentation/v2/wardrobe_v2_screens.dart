import '../../../../app/screen_map.dart';
import '../../../color_analysis/presentation/color_analysis_screen.dart';
import '../../../sizes/presentation/sizes_screen.dart';
import '../../../stats/presentation/stats_advanced_screen.dart';
import 'archive_screen.dart';
import 'capsule_screen.dart';
import 'care_advanced_screen.dart';
import 'challenges_screen.dart';
import 'import_screen.dart';
import 'locations_screen.dart';
import 'optimize_screen.dart';

/// V2 ekranları (featureId → ekran). Kayıtta `implementedIn: _v2` olmadan
/// bu eşlemedeki ekranlar açılmaz; rota kapısı Yakında gösterir.
final Map<String, ScreenBuilder> wardrobeV2Screens = {
  'wardrobe_locations': (c, s) => const LocationsScreen(),
  'wardrobe_care_advanced': (c, s) => const CareAdvancedScreen(),
  'wardrobe_archive': (c, s) => const ArchiveScreen(),
  'wardrobe_capsule': (c, s) => const CapsuleScreen(),
  'wardrobe_optimize': (c, s) => const OptimizeScreen(),
  'wardrobe_import': (c, s) => const ImportScreen(),
  'wardrobe_challenges': (c, s) => const ChallengesScreen(),
  'profile_stats_advanced': (c, s) => const StatsAdvancedScreen(),
  'profile_sizes': (c, s) => const SizesScreen(),
  'profile_color_analysis': (c, s) => const ColorAnalysisScreen(),
};

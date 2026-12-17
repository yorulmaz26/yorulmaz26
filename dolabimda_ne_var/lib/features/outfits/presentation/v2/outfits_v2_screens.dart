import '../../../../app/screen_map.dart';
import '../../../calendar/presentation/calendar_v2_screens.dart';
import '../../../profile/presentation/v2/style_advanced_screen.dart';
import '../../domain/advanced_engine.dart';
import 'advanced_suggest_screen.dart';
import 'daily_style_screen.dart';
import 'outfit_tools_screens.dart';

/// V2 ekranları (featureId → ekran). Kayıtta `implementedIn: _v2` olmadan
/// bu eşlemedeki ekranlar açılmaz; rota kapısı Yakında gösterir.
final Map<String, ScreenBuilder> outfitsV2Screens = {
  'outfits_suggest_advanced': (c, s) => AdvancedSuggestScreen(
        lockedGarmentId: s.uri.queryParameters['garment'],
        event: SpecialEvent.parse(s.uri.queryParameters['event']),
        mood: Mood.parse(s.uri.queryParameters['mood']),
        dateKey: s.uri.queryParameters['date'],
      ),
  'outfits_one_five': (c, s) =>
      OneFiveScreen(garmentId: s.uri.queryParameters['garment']),
  'outfits_replace': (c, s) =>
      ReplacePieceScreen(outfitId: s.uri.queryParameters['outfit']),
  'outfits_refresh': (c, s) =>
      RefreshOutfitScreen(outfitId: s.uri.queryParameters['outfit']),
  'outfits_accessories': (c, s) =>
      AccessoriesScreen(outfitId: s.uri.queryParameters['outfit']),
  'outfits_mood': (c, s) => const MoodScreen(),
  'special_events': (c, s) => const SpecialEventsScreen(),
  'daily_style': (c, s) => const DailyStyleScreen(),
  'calendar_week_plan': (c, s) => const WeekPlanScreen(),
  'calendar_weather': (c, s) => const CalendarWeatherScreen(),
  'calendar_journal': (c, s) => const JournalScreen(),
  'profile_style_advanced': (c, s) => const StyleAdvancedScreen(),
};

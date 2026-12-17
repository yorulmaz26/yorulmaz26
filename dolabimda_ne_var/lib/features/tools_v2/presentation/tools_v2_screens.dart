import '../../../app/screen_map.dart';
import '../analyze/analyze_screen.dart';
import '../inspiration/inspiration_screens.dart';
import '../travel/travel_screens.dart';

/// V2 ekranları (featureId → ekran). Kayıtta `implementedIn: _v2` olmadan
/// bu eşlemedeki ekranlar açılmaz; rota kapısı Yakında gösterir.
final Map<String, ScreenBuilder> toolsV2Screens = {
  'shopping_analyze': (c, s) =>
      PurchaseAnalyzeScreen(itemId: s.uri.queryParameters['item']),
  'travel': (c, s) => const TravelScreen(),
  'inspiration': (c, s) => const InspirationScreen(),
};

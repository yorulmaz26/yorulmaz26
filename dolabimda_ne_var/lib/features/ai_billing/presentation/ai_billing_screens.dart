import '../../../app/screen_map.dart';
import 'premium_screen.dart';
import 'style_chat_screen.dart';
import 'try_on_screen.dart';

/// V2 AI ve abonelik ekranları (featureId → ekran). Kayıtta `requires`
/// yeteneği (ai / tryOn / billing) sunucuda kurulu değilse rota kapısı
/// "geçici olarak kullanılamıyor" gösterir.
final Map<String, ScreenBuilder> aiBillingScreens = {
  'style_chat': (c, s) => const StyleChatScreen(),
  'outfits_try_on': (c, s) => TryOnScreen(garmentId: s.uri.queryParameters['garment']),
  'profile_premium': (c, s) => const PremiumScreen(),
};

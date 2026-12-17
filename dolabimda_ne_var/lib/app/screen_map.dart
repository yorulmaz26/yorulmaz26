import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/ai_billing/presentation/ai_billing_screens.dart';
import '../features/auth/presentation/auth_screens.dart';
import '../features/calendar/presentation/calendar_screens.dart';
import '../features/cloud/presentation/cloud_screens.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/notifications/presentation/notifications_screen.dart';
import '../features/onboarding/presentation/onboarding_screens.dart';
import '../features/outfits/presentation/outfit_screens.dart';
import '../features/outfits/presentation/v2/outfits_v2_screens.dart';
import '../features/profile/presentation/profile_screens.dart';
import '../features/shopping/presentation/shopping_screens.dart';
import '../features/stats/presentation/stats_screen.dart';
import '../features/tools_v2/presentation/tools_v2_screens.dart';
import '../features/wardrobe/presentation/v2/wardrobe_v2_screens.dart';
import '../features/wardrobe/presentation/wardrobe_screens.dart';

typedef ScreenBuilder = Widget Function(BuildContext context, GoRouterState s);

/// Bu derlemede ÇALIŞAN ekranlar (featureId → ekran). Burada olmayan her
/// kayıtlı özellik, rota kapısında ComingSoonScreen'e düşer. V2'de yalnızca bu
/// eşlemeye ekleme yapılır; rotalar ve yerleşim değişmez.
final Map<String, ScreenBuilder> screenBuilders = {
  // Açılış
  'splash': (c, s) => const SplashScreen(),
  'welcome_language': (c, s) => const LanguageScreen(),
  'onboarding': (c, s) => const OnboardingScreen(),
  'welcome_auth': (c, s) => const AuthChoiceScreen(),
  'onboarding_style': (c, s) => const StylePrefsScreen(),
  // Hesap
  'auth_sign_in': (c, s) => const SignInScreen(),
  'auth_sign_up': (c, s) => const SignUpScreen(),
  'auth_verify': (c, s) => const VerifyEmailScreen(),
  'auth_reset': (c, s) =>
      ResetPasswordScreen(email: s.uri.queryParameters['email']),
  // Ana sayfa
  'home': (c, s) => const HomeScreen(),
  'notifications': (c, s) => const NotificationsScreen(),
  'shopping': (c, s) => const ShoppingScreen(),
  'shopping_add': (c, s) => const ShoppingEditScreen(),
  'shopping_item': (c, s) => ShoppingEditScreen(id: s.pathParameters['id']),
  // Dolabım
  'wardrobe': (c, s) => const WardrobeScreen(),
  'wardrobe_add': (c, s) => GarmentAddScreen(
        fromShoppingId: s.uri.queryParameters['fromShopping'],
        categoryId: s.uri.queryParameters['category'],
      ),
  'wardrobe_batch': (c, s) => const BatchAddScreen(),
  'wardrobe_item': (c, s) => GarmentDetailScreen(id: s.pathParameters['id']!),
  'wardrobe_item_edit': (c, s) =>
      GarmentEditScreen(id: s.pathParameters['id']!),
  'wardrobe_filter': (c, s) => const WardrobeFilterScreen(),
  'wardrobe_care_basic': (c, s) => const CareBasicScreen(),
  // Kombinler
  'outfits': (c, s) => const OutfitsScreen(),
  'outfits_create': (c, s) => OutfitEditorScreen(
        copyFromId: s.uri.queryParameters['copy'],
        withGarmentId: s.uri.queryParameters['garment'],
      ),
  'outfit_detail': (c, s) => OutfitDetailScreen(id: s.pathParameters['id']!),
  'outfit_edit': (c, s) => OutfitEditorScreen(id: s.pathParameters['id']),
  'outfits_suggest_basic': (c, s) =>
      SuggestBasicScreen(anchorGarmentId: s.uri.queryParameters['garment']),
  // Takvim
  'calendar': (c, s) => const CalendarScreen(),
  'calendar_day': (c, s) =>
      CalendarDayScreen(dateKey: s.pathParameters['date']!),
  // Profil
  'profile': (c, s) => const ProfileScreen(),
  'profile_settings': (c, s) => const SettingsScreen(),
  'profile_privacy': (c, s) => const PrivacyScreen(),
  'profile_style_basic': (c, s) => const StyleBasicScreen(),
  'profile_stats_basic': (c, s) => const StatsBasicScreen(),
  'profile_account': (c, s) => const AccountScreen(),
  'profile_permissions': (c, s) => const PermissionsScreen(),
  'profile_support': (c, s) => const SupportScreen(),
  'profile_appearance': (c, s) => const AppearanceScreen(),
  // V2 modülleri (her modül kendi eşlemesini sahiplenir)
  ...outfitsV2Screens,
  ...wardrobeV2Screens,
  ...toolsV2Screens,
  ...cloudScreens,
  ...aiBillingScreens,
};

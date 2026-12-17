/// Derleme zamanı ortam yapılandırması. Gizli anahtar İÇERMEZ.
/// Değerler `--dart-define-from-file=env/<ortam>.json` ile verilir
/// (bkz. env/*.example.json ve docs/firebase-setup.md).
///
/// Firebase istemci yapılandırması (apiKey, appId…) gizli değildir; erişim
/// güvenliği Firebase Güvenlik Kuralları ve App Check ile sağlanır. Yine de
/// depoya yalnızca örnek dosyalar konur.
abstract final class Env {
  /// dev / staging / prod
  static const appEnv = String.fromEnvironment('APP_ENV', defaultValue: 'dev');

  static const firebaseApiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const firebaseAppIdAndroid =
      String.fromEnvironment('FIREBASE_APP_ID_ANDROID');
  static const firebaseAppIdIos = String.fromEnvironment('FIREBASE_APP_ID_IOS');
  static const firebaseProjectId =
      String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const firebaseSenderId =
      String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
  static const firebaseStorageBucket =
      String.fromEnvironment('FIREBASE_STORAGE_BUCKET');
  static const iosBundleId = String.fromEnvironment('IOS_BUNDLE_ID');

  /// Google ile giriş için Web (sunucu) OAuth istemci kimliği.
  static const googleServerClientId =
      String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');
  static const googleIosClientId =
      String.fromEnvironment('GOOGLE_IOS_CLIENT_ID');

  /// Geliştirmede Firebase Auth Emulator kullanımı.
  static const useAuthEmulator =
      bool.fromEnvironment('USE_AUTH_EMULATOR', defaultValue: false);
  static const emulatorHost =
      String.fromEnvironment('EMULATOR_HOST', defaultValue: '10.0.2.2');
  static const authEmulatorPort =
      int.fromEnvironment('AUTH_EMULATOR_PORT', defaultValue: 9099);

  /// Yayıncının gerçek destek adresi (ortam dosyasından). Varsayılan YOK:
  /// uydurma adres gösterilmez; boşsa Destek ekranı dürüst not gösterir.
  static const supportEmail = String.fromEnvironment('SUPPORT_EMAIL');
  static const privacyUrl = String.fromEnvironment('PRIVACY_URL');

  /// Mağaza abonelik ürün kimlikleri (virgülle ayrılmış). Fiyat/deneme/
  /// yenileme bilgisi kodda tutulmaz; mağazadan okunur.
  static const premiumProductIdsRaw = String.fromEnvironment('PREMIUM_PRODUCT_IDS');
  static List<String> get premiumProductIds => [
        for (final s in premiumProductIdsRaw.split(','))
          if (s.trim().isNotEmpty) s.trim(),
      ];

  static bool get firebaseConfigured =>
      firebaseApiKey.isNotEmpty &&
      firebaseProjectId.isNotEmpty &&
      (firebaseAppIdAndroid.isNotEmpty || firebaseAppIdIos.isNotEmpty);

  static bool get googleConfigured => googleServerClientId.isNotEmpty;

  static bool get isProd => appEnv == 'prod';
}

/// Desteklenen altı dil (sözleşme: tr, en, it, de, fr, es).
const supportedLanguageCodes = ['tr', 'en', 'it', 'de', 'fr', 'es'];

/// Kayıtlı tercih değeri: cihaz dilini izle.
const systemLanguageCode = 'system';

/// Dilin kendi adıyla gösterimi (dil seçim ekranı için; çevrilmez).
const languageNativeNames = {
  'tr': 'Türkçe',
  'en': 'English',
  'it': 'Italiano',
  'de': 'Deutsch',
  'fr': 'Français',
  'es': 'Español',
};

/// Tek yerel ayar çözümleyicisi (LocaleController kuralı).
///
/// - Desteklenen bir dil kodu olduğu gibi kullanılır.
/// - `system`, boş veya artık desteklenmeyen bir kod (ör. eski sürümdeki
///   `ar`) cihaz diline [fallbackSystem] üzerinden düşer; cihaz dili de
///   desteklenmiyorsa İngilizce kullanılır.
String resolveLanguage(String? stored, {required String fallbackSystem}) {
  if (stored != null && supportedLanguageCodes.contains(stored)) return stored;
  return supportedLanguageCodes.contains(fallbackSystem) ? fallbackSystem : 'en';
}

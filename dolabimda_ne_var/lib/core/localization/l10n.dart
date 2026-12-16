import 'package:material_ui/material_ui.dart';

import 'strings/all_strings.dart';

/// Desteklenen altı dil. Sıra, her çeviri listesindeki sütun sırasıdır:
/// [tr, en, de, fr, es, ar].
const supportedLanguageCodes = ['tr', 'en', 'de', 'fr', 'es', 'ar'];

const supportedLocales = [
  Locale('tr'),
  Locale('en'),
  Locale('de'),
  Locale('fr'),
  Locale('es'),
  Locale('ar'),
];

/// Dilin kendi adıyla gösterimi (dil seçim ekranı için; çevrilmez).
const languageNativeNames = {
  'tr': 'Türkçe',
  'en': 'English',
  'de': 'Deutsch',
  'fr': 'Français',
  'es': 'Español',
  'ar': 'العربية',
};

/// Basit, kod tabanlı i18n. Anahtarlar sabittir (FeatureRegistry labelKey'leri
/// dahil); her anahtar altı dilde zorunludur ve test ile doğrulanır.
class L10n {
  L10n(this.languageCode)
      : _index = supportedLanguageCodes.indexOf(languageCode).clamp(0, 5);

  final String languageCode;
  final int _index;

  static const _fallbackIndex = 1; // en

  static L10n of(BuildContext context) =>
      Localizations.of<L10n>(context, L10n) ?? L10n('tr');

  bool has(String key) => allStrings.containsKey(key);

  /// Anahtarı çevirir; `{ad}` biçimindeki yer tutucuları [args] ile doldurur.
  String t(String key, [Map<String, Object?> args = const {}]) {
    final row = allStrings[key];
    var value = row == null
        ? key
        : (row[_index].isNotEmpty ? row[_index] : row[_fallbackIndex]);
    if (args.isNotEmpty) {
      args.forEach((k, v) => value = value.replaceAll('{$k}', '${v ?? ''}'));
    }
    return value;
  }

  static const LocalizationsDelegate<L10n> delegate = _L10nDelegate();
}

class _L10nDelegate extends LocalizationsDelegate<L10n> {
  const _L10nDelegate();
  @override
  bool isSupported(Locale locale) =>
      supportedLanguageCodes.contains(locale.languageCode);
  @override
  Future<L10n> load(Locale locale) async => L10n(locale.languageCode);
  @override
  bool shouldReload(covariant LocalizationsDelegate<L10n> old) => false;
}

extension L10nX on BuildContext {
  L10n get l10n => L10n.of(this);
  String tr(String key, [Map<String, Object?> args = const {}]) =>
      L10n.of(this).t(key, args);
}

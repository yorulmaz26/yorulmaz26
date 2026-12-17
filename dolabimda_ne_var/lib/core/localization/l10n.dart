import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'generated/l10n_lookup.dart';
import 'languages.dart';

export 'languages.dart';

/// Desteklenen yerel ayarlar (sıra: dil seçim listesi).
final supportedLocales = [for (final c in supportedLanguageCodes) Locale(c)];

/// Uygulama metinleri. Kaynak: `lib/l10n/app_<dil>.arb` (gen-l10n).
///
/// Ekranlar sabit (noktalı) anahtarlarla çalışır; anahtar → tipli
/// [AppLocalizations] erişimcisi eşlemesi `tool/gen_l10n_lookup.dart` ile
/// üretilir. Böylece FeatureRegistry'deki gibi veriye bağlı anahtarlar da
/// derleme zamanında üretilmiş çevirilere gider; eksik çeviri CI'da yakalanır.
class L10n {
  L10n(String languageCode)
      : languageCode = resolveLanguage(languageCode, fallbackSystem: 'en'),
        _l = lookupAppLocalizations(
            Locale(resolveLanguage(languageCode, fallbackSystem: 'en')));

  final String languageCode;
  final AppLocalizations _l;

  static L10n of(BuildContext context) =>
      Localizations.of<L10n>(context, L10n) ?? L10n('en');

  /// Bu anahtar tanımlı mı?
  static bool hasKey(String key) => l10nLookup.containsKey(key);

  /// Tanımlı bütün sabit anahtarlar.
  static Iterable<String> get keys => l10nLookup.keys;

  bool has(String key) => hasKey(key);

  /// Anahtarı çevirir; `{ad}` yer tutucuları [args] ile doldurulur.
  /// Bilinmeyen anahtar, hata ayıklamayı kolaylaştırmak için anahtarın
  /// kendisi olarak döner (testler tüm anahtarların tanımlı olduğunu denetler).
  String t(String key, [Map<String, Object?> args = const {}]) {
    final f = l10nLookup[key];
    return f == null ? key : f(_l, args);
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

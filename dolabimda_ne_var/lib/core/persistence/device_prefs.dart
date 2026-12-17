import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../design_system/app_tokens.dart';
import '../localization/languages.dart';

/// Cihaz düzeyindeki tercihler (hesaptan bağımsız): dil, tema, görünüm,
/// onboarding durumu, misafir kimliği, Yakında ilgi kayıtları.
/// Kişisel dolap verisi burada DEĞİL, Drift veritabanında tutulur.
class DevicePrefs {
  DevicePrefs(this._p);
  final SharedPreferences _p;

  static const _kLang = 'lang';
  static const _kLangChosen = 'lang_chosen';
  static const _kTheme = 'theme_mode';
  static const _kLook = 'look_profile';
  static const _kDensity = 'look_density';
  static const _kReducedMotion = 'reduced_motion';
  static const _kOnboarded = 'onboarding_done';
  static const _kAuthChoiceDone = 'auth_choice_done';
  static const _kStyleDone = 'style_prefs_done';
  static const _kGuestId = 'guest_id';
  static const _kInterest = 'interest_features';
  static const _kGender = 'gender_pref';

  String? get languageCode => _p.getString(_kLang);
  bool get languageChosen => _p.getBool(_kLangChosen) ?? false;
  ThemeMode get themeMode =>
      ThemeMode.values.asNameMap()[_p.getString(_kTheme)] ?? ThemeMode.light;
  LookProfile get look =>
      LookProfile.values.asNameMap()[_p.getString(_kLook)] ??
      LookProfile.neutral;
  LookDensity get density =>
      LookDensity.values.asNameMap()[_p.getString(_kDensity)] ??
      LookDensity.detailed;
  bool get reducedMotion => _p.getBool(_kReducedMotion) ?? false;
  bool get onboardingDone => _p.getBool(_kOnboarded) ?? false;
  bool get authChoiceDone => _p.getBool(_kAuthChoiceDone) ?? false;
  bool get stylePrefsDone => _p.getBool(_kStyleDone) ?? false;
  String? get genderPref => _p.getString(_kGender);

  /// Cihaza özgü kalıcı misafir sahiplik kimliği.
  String get guestOwnerId {
    var id = _p.getString(_kGuestId);
    if (id == null) {
      id = 'guest-${const Uuid().v4()}';
      _p.setString(_kGuestId, id);
    }
    return id;
  }

  Set<String> get interestFeatureIds =>
      (_p.getStringList(_kInterest) ?? const []).toSet();

  Future<void> setLanguage(String code) async {
    await _p.setString(_kLang, code);
    await _p.setBool(_kLangChosen, true);
  }

  Future<void> setThemeMode(ThemeMode m) => _p.setString(_kTheme, m.name);
  Future<void> setLook(LookProfile l) => _p.setString(_kLook, l.name);
  Future<void> setDensity(LookDensity d) => _p.setString(_kDensity, d.name);
  Future<void> setReducedMotion(bool v) => _p.setBool(_kReducedMotion, v);
  Future<void> setOnboardingDone(bool v) => _p.setBool(_kOnboarded, v);
  Future<void> setAuthChoiceDone(bool v) => _p.setBool(_kAuthChoiceDone, v);
  Future<void> setStylePrefsDone(bool v) => _p.setBool(_kStyleDone, v);
  Future<void> setGenderPref(String? g) =>
      g == null ? _p.remove(_kGender) : _p.setString(_kGender, g);
  Future<void> setInterest(Set<String> ids) =>
      _p.setStringList(_kInterest, ids.toList()..sort());

  /// "Yerel veriyi sil" için: tüm cihaz tercihlerini temizler (misafir kimliği
  /// yenilenir, böylece eski veriler hiçbir sahiplik kimliğine bağlanmaz).
  Future<void> clearAll() => _p.clear();
}

final devicePrefsProvider = Provider<DevicePrefs>(
  (ref) => throw UnimplementedError('main() içinde override edilmelidir'),
);

@immutable
class AppSettings {
  const AppSettings({
    required this.languageCode,
    this.languagePref = systemLanguageCode,
    required this.languageChosen,
    required this.themeMode,
    required this.look,
    required this.density,
    required this.reducedMotion,
    required this.onboardingDone,
    required this.authChoiceDone,
    required this.stylePrefsDone,
    required this.genderPref,
  });

  /// Etkin dil (her zaman desteklenen bir kod).
  final String languageCode;

  /// Kullanıcının seçimi: bir dil kodu veya [systemLanguageCode].
  final String languagePref;
  final bool languageChosen;
  final ThemeMode themeMode;
  final LookProfile look;
  final LookDensity density;
  final bool reducedMotion;
  final bool onboardingDone;
  final bool authChoiceDone;
  final bool stylePrefsDone;
  final String? genderPref;

  AppSettings copyWith({
    String? languageCode,
    String? languagePref,
    bool? languageChosen,
    ThemeMode? themeMode,
    LookProfile? look,
    LookDensity? density,
    bool? reducedMotion,
    bool? onboardingDone,
    bool? authChoiceDone,
    bool? stylePrefsDone,
    String? genderPref,
    bool clearGender = false,
  }) =>
      AppSettings(
        languageCode: languageCode ?? this.languageCode,
        languagePref: languagePref ?? this.languagePref,
        languageChosen: languageChosen ?? this.languageChosen,
        themeMode: themeMode ?? this.themeMode,
        look: look ?? this.look,
        density: density ?? this.density,
        reducedMotion: reducedMotion ?? this.reducedMotion,
        onboardingDone: onboardingDone ?? this.onboardingDone,
        authChoiceDone: authChoiceDone ?? this.authChoiceDone,
        stylePrefsDone: stylePrefsDone ?? this.stylePrefsDone,
        genderPref: clearGender ? null : (genderPref ?? this.genderPref),
      );
}

class AppSettingsNotifier extends Notifier<AppSettings> {
  DevicePrefs get _prefs => ref.read(devicePrefsProvider);

  @override
  AppSettings build() {
    final p = ref.watch(devicePrefsProvider);
    return AppSettings(
      languageCode:
          resolveLanguage(p.languageCode, fallbackSystem: _systemLanguage()),
      languagePref: supportedLanguageCodes.contains(p.languageCode)
          ? p.languageCode!
          : systemLanguageCode,
      languageChosen: p.languageChosen,
      themeMode: p.themeMode,
      look: p.look,
      density: p.density,
      reducedMotion: p.reducedMotion,
      onboardingDone: p.onboardingDone,
      authChoiceDone: p.authChoiceDone,
      stylePrefsDone: p.stylePrefsDone,
      genderPref: p.genderPref,
    );
  }

  static String _systemLanguage() =>
      WidgetsBinding.instance.platformDispatcher.locale.languageCode;

  /// [code]: desteklenen bir dil veya [systemLanguageCode] (cihaz dilini izle;
  /// desteklenmiyorsa İngilizce).
  Future<void> setLanguage(String code) async {
    await _prefs.setLanguage(code);
    state = state.copyWith(
      languageCode: resolveLanguage(code, fallbackSystem: _systemLanguage()),
      languagePref: code,
      languageChosen: true,
    );
  }

  Future<void> setThemeMode(ThemeMode m) async {
    await _prefs.setThemeMode(m);
    state = state.copyWith(themeMode: m);
  }

  Future<void> setLook(LookProfile l) async {
    await _prefs.setLook(l);
    state = state.copyWith(look: l);
  }

  Future<void> setDensity(LookDensity d) async {
    await _prefs.setDensity(d);
    state = state.copyWith(density: d);
  }

  Future<void> setReducedMotion(bool v) async {
    await _prefs.setReducedMotion(v);
    state = state.copyWith(reducedMotion: v);
  }

  Future<void> setOnboardingDone() async {
    await _prefs.setOnboardingDone(true);
    state = state.copyWith(onboardingDone: true);
  }

  Future<void> setAuthChoiceDone() async {
    await _prefs.setAuthChoiceDone(true);
    state = state.copyWith(authChoiceDone: true);
  }

  Future<void> setStylePrefsDone() async {
    await _prefs.setStylePrefsDone(true);
    state = state.copyWith(stylePrefsDone: true);
  }

  /// İsteğe bağlı cinsiyet tercihi. Görünüm profili varsayılanını önerir ama
  /// hiçbir kategoriyi kapatmaz; kullanıcı görünümü ayrıca değiştirebilir.
  Future<void> setGenderPref(String? g) async {
    await _prefs.setGenderPref(g);
    state = g == null
        ? state.copyWith(clearGender: true)
        : state.copyWith(genderPref: g);
  }
}

final appSettingsProvider =
    NotifierProvider<AppSettingsNotifier, AppSettings>(AppSettingsNotifier.new);

/// Yakında modüller için isteğe bağlı, yalnızca yerel ilgi kaydı.
class InterestNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => ref.watch(devicePrefsProvider).interestFeatureIds;

  Future<void> toggle(String featureId) async {
    final next = {...state};
    if (!next.remove(featureId)) next.add(featureId);
    await ref.read(devicePrefsProvider).setInterest(next);
    state = next;
  }
}

final interestProvider =
    NotifierProvider<InterestNotifier, Set<String>>(InterestNotifier.new);

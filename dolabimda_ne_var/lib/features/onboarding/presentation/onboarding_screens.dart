import 'dart:async' show Timer;
import 'dart:ui' show ImageFilter;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_providers.dart';
import '../../../core/design_system/brand.dart';
import '../../../core/design_system/components.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/persistence/device_prefs.dart';
import '../../profile/data/user_prefs_repository.dart';
import '../../profile/presentation/style_widgets.dart';

/// Marka ekranı. Kısa bir gösterimden sonra yönlendirici akışı belirler.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  bool _scheduled = false;
  bool _started = false;
  Timer? _timer;
  Timer? _fallback;

  /// Giriş animasyonu süresi ve sonrasında logonun durgun gösterimi.
  static const introDuration = Duration(milliseconds: 1800);
  static const holdAfterIntro = Duration(milliseconds: 700);

  /// Logo krem zeminden belirip belirgin biçimde büyüyerek yerine oturur
  /// (oran korunur, görsel değiştirilmez), üzerinden altın ışık geçer,
  /// slogan en son belirir. Görsel çözülmeden başlamaz; yoksa ilk kareler
  /// boş ekranda harcanır ve animasyon fark edilmez.
  late final AnimationController _intro =
      AnimationController(vsync: this, duration: introDuration);
  late final Animation<double> _bg = CurvedAnimation(
      parent: _intro, curve: const Interval(0, 0.35, curve: Curves.easeOut));
  late final Animation<double> _fade = CurvedAnimation(
      parent: _intro, curve: const Interval(0.05, 0.4, curve: Curves.easeOut));
  late final Animation<double> _scale = Tween(begin: 0.78, end: 1.0).animate(
      CurvedAnimation(
          parent: _intro,
          curve: const Interval(0.05, 0.6, curve: Curves.easeOutBack)));
  late final Animation<double> _sweep = CurvedAnimation(
      parent: _intro, curve: const Interval(0.5, 0.88, curve: Curves.easeInOut));
  late final Animation<double> _text = CurvedAnimation(
      parent: _intro, curve: const Interval(0.68, 1, curve: Curves.easeOut));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_scheduled) return;
    _scheduled = true;
    if (AppTokens.of(context).reducedMotion) {
      // Azaltılmış harekette animasyon ve bekleme yok.
      _intro.value = 1;
      _timer = Timer(Duration.zero, _leave);
      return;
    }
    precacheImage(const AssetImage(BrandAssets.splash), context)
        .whenComplete(_start);
    // Görsel çözülmesi gecikirse yine de başla.
    _fallback = Timer(const Duration(milliseconds: 400), _start);
  }

  void _start() {
    if (_started || !mounted) return;
    _started = true;
    _fallback?.cancel();
    _intro.forward();
    _timer = Timer(introDuration + holdAfterIntro, _leave);
  }

  void _leave() {
    if (mounted) context.go('/home');
  }

  @override
  void dispose() {
    _timer?.cancel();
    _fallback?.cancel();
    _intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    // Onaylı açılış görseli krem zeminlidir; tema ne olursa olsun metin antrasit.
    const ink = BrandColors.anthracite;
    return Scaffold(
      key: const Key('splash_screen'),
      backgroundColor: BrandColors.cream,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Ekran oranı görselden farklıysa boşluklar aynı görselin bulanık
          // kopyasıyla dolar; asıl görsel hiçbir zaman esnetilmez/kırpılmaz.
          ExcludeSemantics(
            child: FadeTransition(
              opacity: _bg,
              child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: Image.asset(BrandAssets.splash, fit: BoxFit.cover),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    label: context.tr('app.name'),
                    image: true,
                    child: FadeTransition(
                      opacity: _fade,
                      child: ScaleTransition(
                        scale: _scale,
                        child: AnimatedBuilder(
                          animation: _sweep,
                          builder: (context, child) {
                            final v = _sweep.value;
                            // Işık yalnızca süpürme sırasında; başta ve sonda yok.
                            if (v <= 0 || v >= 1) return child!;
                            return ShaderMask(
                              blendMode: BlendMode.srcATop,
                              shaderCallback: (r) => LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: const [
                                  Color(0x00FFF4DC),
                                  Color(0x99FFF4DC),
                                  Color(0x00FFF4DC),
                                ],
                                stops: [
                                  (v * 1.7 - 0.55).clamp(0.0, 1.0),
                                  (v * 1.7 - 0.35).clamp(0.0, 1.0),
                                  (v * 1.7 - 0.15).clamp(0.0, 1.0),
                                ],
                              ).createShader(r),
                              child: child,
                            );
                          },
                          child: Image.asset(BrandAssets.splash,
                              key: const Key('brand_logo'),
                              fit: BoxFit.contain,
                              excludeFromSemantics: true),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpacing.l, AppSpacing.s, AppSpacing.l, AppSpacing.l),
                  child: FadeTransition(
                    opacity: _text,
                    child: SlideTransition(
                      position: Tween(
                              begin: const Offset(0, 0.25), end: Offset.zero)
                          .animate(_text),
                      child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(context.tr('app.slogan'),
                          style: t.bodyMedium?.copyWith(color: ink),
                          textAlign: TextAlign.center),
                      const SizedBox(height: AppSpacing.xs),
                      Text(context.tr('app.company'),
                          style: t.bodySmall?.copyWith(color: ink),
                          textAlign: TextAlign.center),
                    ],
                  ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// İlk dil seçimi (altı dil). Seçim anında uygulanır.
class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appSettingsProvider);
    return Scaffold(
      key: const Key('language_screen'),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.m),
              children: [
                const SizedBox(height: AppSpacing.l),
                const BrandPhoto(BrandPhotos.onbLanguage,
                    aspectRatio: 1, maxHeightFactor: 0.24),
                const SizedBox(height: AppSpacing.m),
                Semantics(
                  header: true,
                  child: Text(context.tr('onb.language.title'),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall),
                ),
                const SizedBox(height: AppSpacing.s),
                Text(context.tr('onb.language.subtitle'),
                    textAlign: TextAlign.center),
                const SizedBox(height: AppSpacing.l),
                for (final code in supportedLanguageCodes)
                  AppCard(
                    key: Key('lang_$code'),
                    padding: EdgeInsets.zero,
                    onTap: () =>
                        ref.read(appSettingsProvider.notifier).setLanguage(code),
                    child: Semantics(
                      selected: s.languageCode == code && s.languageChosen,
                      child: ListTile(
                        minTileHeight: 56,
                        title: Text(languageNativeNames[code]!),
                        trailing: s.languageCode == code
                            ? const Icon(Icons.check_rounded)
                            : null,
                      ),
                    ),
                  ),
              ]
                  .expand((w) => [w, const SizedBox(height: AppSpacing.s)])
                  .toList(),
            ),
          ),
        ),
      ),
    );
  }
}

/// Üç sayfalık kısa tanıtım (atlanabilir).
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _ctrl = PageController();
  int _page = 0;

  static const _pages = [
    (BrandPhotos.onbPage1, 'onb.page1.title', 'onb.page1.body'),
    (BrandPhotos.onbPage2, 'onb.page2.title', 'onb.page2.body'),
    (BrandPhotos.onbPage3, 'onb.page3.title', 'onb.page3.body'),
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _finish() => ref.read(appSettingsProvider.notifier).setOnboardingDone();

  @override
  Widget build(BuildContext context) {
    final pal = AppTokens.of(context).palette;
    final t = Theme.of(context).textTheme;
    final last = _page == _pages.length - 1;
    return Scaffold(
      key: const Key('onboarding_screen'),
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                key: const Key('onb_skip'),
                onPressed: _finish,
                child: Text(context.tr('common.skip')),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _ctrl,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, i) {
                  final p = _pages[i];
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.l),
                    child: Column(
                      children: [
                        BrandPhoto(p.$1, aspectRatio: 4 / 5, maxHeightFactor: 0.42),
                        const SizedBox(height: AppSpacing.l),
                        Semantics(
                          header: true,
                          child: Text(context.tr(p.$2),
                              style: t.headlineSmall, textAlign: TextAlign.center),
                        ),
                        const SizedBox(height: AppSpacing.m),
                        Text(context.tr(p.$3),
                            style: t.bodyLarge, textAlign: TextAlign.center),
                      ],
                    ),
                  );
                },
              ),
            ),
            Semantics(
              label: context.tr('onb.page_of',
                  {'n': _page + 1, 'total': _pages.length}),
              excludeSemantics: true,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _pages.length; i++)
                    Container(
                      margin: const EdgeInsets.all(AppSpacing.xs),
                      width: i == _page ? 20 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _page ? pal.primary : pal.outline,
                        borderRadius: AppRadius.smAll,
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.m),
              child: AppButton(
                key: const Key('onb_next'),
                expand: true,
                label: context.tr(last ? 'onb.start' : 'common.continue'),
                onPressed: () {
                  if (last) {
                    _finish();
                  } else {
                    _ctrl.nextPage(
                        duration: AppTokens.of(context)
                            .motion(AppMotion.medium),
                        curve: Curves.easeOut);
                    if (AppTokens.of(context).reducedMotion) {
                      setState(() => _page++);
                    }
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Giriş / üye ol / misafir seçimi.
class AuthChoiceScreen extends ConsumerWidget {
  const AuthChoiceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authServiceProvider);
    final pal = AppTokens.of(context).palette;
    final t = Theme.of(context).textTheme;
    void done() => ref.read(appSettingsProvider.notifier).setAuthChoiceDone();
    return Scaffold(
      key: const Key('auth_choice_screen'),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.m),
              children: [
                const SizedBox(height: AppSpacing.m),
                const BrandPhoto(BrandPhotos.welcomeAuth,
                    aspectRatio: 4 / 5, maxHeightFactor: 0.3),
                const SizedBox(height: AppSpacing.m),
                Semantics(
                  header: true,
                  child: Text(context.tr('onb.auth.title'),
                      style: t.headlineSmall, textAlign: TextAlign.center),
                ),
                const SizedBox(height: AppSpacing.s),
                Text(context.tr('onb.auth.subtitle'),
                    style: t.bodyMedium, textAlign: TextAlign.center),
                const SizedBox(height: AppSpacing.xl),
                if (auth.isConfigured) ...[
                  AppButton(
                    key: const Key('choice_sign_up'),
                    expand: true,
                    icon: Icons.person_add_alt_outlined,
                    label: context.tr('feature.auth_sign_up'),
                    onPressed: () => context.push('/auth/sign-up'),
                  ),
                  const SizedBox(height: AppSpacing.s),
                  AppButton(
                    key: const Key('choice_sign_in'),
                    expand: true,
                    kind: AppButtonKind.secondary,
                    icon: Icons.login_rounded,
                    label: context.tr('feature.auth_sign_in'),
                    onPressed: () => context.push('/auth/sign-in'),
                  ),
                ] else
                  AppCard(
                    key: const Key('auth_not_configured'),
                    color: pal.surfaceVariant,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline_rounded, color: pal.textSecondary),
                        const SizedBox(width: AppSpacing.s),
                        Expanded(child: Text(context.tr('auth.error.notConfigured'))),
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpacing.s),
                AppButton(
                  key: const Key('choice_guest'),
                  expand: true,
                  kind: auth.isConfigured ? AppButtonKind.text : AppButtonKind.primary,
                  label: context.tr('onb.auth.guest'),
                  onPressed: done,
                ),
                const SizedBox(height: AppSpacing.s),
                Text(context.tr('onb.auth.guest_note'),
                    style: t.bodySmall, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// İsteğe bağlı stil tercihleri. Cinsiyet yalnızca varsayılan görünümü
/// önerir; hiçbir kategori kapatılmaz.
class StylePrefsScreen extends ConsumerStatefulWidget {
  const StylePrefsScreen({super.key});
  @override
  ConsumerState<StylePrefsScreen> createState() => _StylePrefsScreenState();
}

class _StylePrefsScreenState extends ConsumerState<StylePrefsScreen> {
  String? _gender;
  late LookProfile _look;
  late LookDensity _density;
  List<String> _tags = [];
  List<String> _colors = [];
  final _top = TextEditingController();
  final _bottom = TextEditingController();
  final _shoe = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final s = ref.read(appSettingsProvider);
    _look = s.look;
    _density = s.density;
    _gender = s.genderPref;
  }

  @override
  void dispose() {
    _top.dispose();
    _bottom.dispose();
    _shoe.dispose();
    super.dispose();
  }

  void _pickGender(String? g) {
    setState(() {
      _gender = g;
      // Varsayılan öneri; kullanıcı aşağıdan değiştirebilir.
      if (g == 'female') {
        _look = LookProfile.feminine;
        _density = LookDensity.detailed;
      } else if (g == 'male') {
        _look = LookProfile.masculine;
        _density = LookDensity.simple;
      } else if (g == 'neutral') {
        _look = LookProfile.neutral;
      }
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final n = ref.read(appSettingsProvider.notifier);
    await n.setGenderPref(_gender);
    await n.setLook(_look);
    await n.setDensity(_density);
    final repo = ref.read(userPrefsRepositoryProvider);
    final cur = await repo.get();
    await repo.save(cur.copyWith(
      genderPref: _gender,
      clearGender: _gender == null,
      lookProfile: _look.name,
      lookDensity: _density.name,
      styleTags: _tags,
      favoriteColors: _colors,
      topSize: _top.text,
      bottomSize: _bottom.text,
      shoeSize: _shoe.text,
    ));
    await n.setStylePrefsDone();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      key: const Key('style_prefs_screen'),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(context.tr('feature.onboarding_style')),
        actions: [
          TextButton(
            key: const Key('style_skip'),
            onPressed: () =>
                ref.read(appSettingsProvider.notifier).setStylePrefsDone(),
            child: Text(context.tr('common.skip')),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.m),
              children: [
                const BrandPhoto(BrandPhotos.onbStyle,
                    aspectRatio: 1, maxHeightFactor: 0.2),
                const SizedBox(height: AppSpacing.m),
                Text(context.tr('onb.style.intro'), style: t.bodyMedium),
                SectionHeader(context.tr('onb.style.gender')),
                Text(context.tr('onb.style.gender_note'), style: t.bodySmall),
                for (final g in const ['female', 'male', 'neutral', null])
                  ChoiceTile<String?>(
                    key: Key('gender_${g ?? 'none'}'),
                    value: g,
                    group: _gender,
                    label: context.tr('onb.gender.${g ?? 'none'}'),
                    onSelected: _pickGender,
                  ),
                SectionHeader(context.tr('settings.look')),
                for (final l in LookProfile.values)
                  ChoiceTile<LookProfile>(
                    value: l,
                    group: _look,
                    label: context.tr('settings.look.${l.name}'),
                    onSelected: (v) => setState(() => _look = v),
                  ),
                SectionHeader(context.tr('settings.density')),
                for (final d in LookDensity.values)
                  ChoiceTile<LookDensity>(
                    value: d,
                    group: _density,
                    label: context.tr('settings.density.${d.name}'),
                    subtitle: context.tr('settings.density.${d.name}.desc'),
                    onSelected: (v) => setState(() => _density = v),
                  ),
                SectionHeader(context.tr('profile.sizes')),
                AppTextField(label: context.tr('profile.size.top'), hint: context.tr('profile.size.top.hint'), helper: context.tr('profile.size.top.help'), controller: _top),
                AppTextField(
                    label: context.tr('profile.size.bottom'), hint: context.tr('profile.size.bottom.hint'), helper: context.tr('profile.size.bottom.help'), controller: _bottom),
                AppTextField(label: context.tr('profile.size.shoe'), hint: context.tr('profile.size.shoe.hint'), helper: context.tr('profile.size.shoe.help'), controller: _shoe),
                SectionHeader(context.tr('profile.style_tags')),
                StyleTagWrap(
                    selected: _tags, onChanged: (v) => setState(() => _tags = v)),
                SectionHeader(context.tr('profile.favorite_colors')),
                ColorChoiceWrap(
                    selected: _colors,
                    onChanged: (v) => setState(() => _colors = v)),
                const SizedBox(height: AppSpacing.l),
                AppButton(
                  key: const Key('style_save'),
                  expand: true,
                  loading: _saving,
                  label: context.tr('common.continue'),
                  onPressed: _save,
                ),
                const SizedBox(height: AppSpacing.l),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/design_system/app_theme.dart';
import '../core/localization/l10n.dart';
import '../core/persistence/device_prefs.dart';
import '../core/routing/app_router.dart';

class DolabimdaNeVarApp extends ConsumerWidget {
  const DolabimdaNeVarApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appSettingsProvider);
    final router = ref.watch(routerProvider);
    // Sistem "animasyonları kaldır" ayarı da azaltılmış hareketi açar.
    final systemReduced = MediaQueryData.fromView(View.of(context))
        .disableAnimations;
    final reduced = s.reducedMotion || systemReduced;

    ThemeData theme(Brightness b) => AppTheme.build(
          profile: s.look,
          brightness: b,
          density: s.density,
          reducedMotion: reduced,
        );

    return MaterialApp.router(
      onGenerateTitle: (ctx) => ctx.tr('app.name'),
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      theme: theme(Brightness.light),
      darkTheme: theme(Brightness.dark),
      themeMode: s.themeMode,
      locale: Locale(s.languageCode),
      supportedLocales: supportedLocales,
      localizationsDelegates: const [
        L10n.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../entitlements/entitlements.dart';
import '../flags/capabilities.dart';
import '../flags/feature_registry.dart';
import '../localization/l10n.dart';
import '../persistence/device_prefs.dart';
import 'components.dart';

/// Henüz kullanıma açılmamış modüller için ortak ekran. Aynı uygulama
/// çerçevesinde açılır: modül ikonu, adı, kısa fayda açıklaması, "Yakında
/// geliyor" etiketi, sabit bilgilendirme metni, geri dön ve isteğe bağlı yerel
/// ilgi kaydı. Form, sahte sonuç, ödeme veya tarih vaadi YOKTUR.
class ComingSoonScreen extends ConsumerStatefulWidget {
  const ComingSoonScreen({super.key, required this.feature});
  final FeatureDef feature;

  @override
  ConsumerState<ComingSoonScreen> createState() => _ComingSoonScreenState();
}

class _ComingSoonScreenState extends ConsumerState<ComingSoonScreen> {
  bool _announced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_announced) {
      _announced = true;
      final msg =
          '${context.tr(widget.feature.labelKey)}. ${context.tr('coming_soon.label')}';
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) announce(context, msg);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.feature;
    final p = AppTokens.of(context).palette;
    final t = Theme.of(context).textTheme;
    final interested = ref.watch(interestProvider).contains(f.featureId);
    final canPop = GoRouter.of(context).canPop();
    final name = context.tr(f.labelKey);

    return AppScaffold(
      title: name,
      showBack: canPop,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
          child: Column(
            key: const Key('coming_soon_screen'),
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                excludeSemantics: true,
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: p.surfaceVariant,
                    borderRadius: AppRadius.lgAll,
                  ),
                  child: Icon(AppIcon.of(f.iconToken),
                      size: AppSizes.iconXl, color: p.primary),
                ),
              ),
              const SizedBox(height: AppSpacing.l),
              Semantics(
                header: true,
                child: Text(name, style: t.headlineSmall, textAlign: TextAlign.center),
              ),
              const SizedBox(height: AppSpacing.s),
              const ComingSoonBadge(),
              if (f.descKey != null) ...[
                const SizedBox(height: AppSpacing.m),
                Text(context.tr(f.descKey!),
                    style: t.bodyLarge, textAlign: TextAlign.center),
              ],
              const SizedBox(height: AppSpacing.m),
              Text(
                context.tr('coming_soon.body'),
                style: t.bodyMedium?.copyWith(color: p.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                key: const Key('coming_soon_interest'),
                kind: AppButtonKind.secondary,
                icon: interested
                    ? Icons.notifications_active_outlined
                    : Icons.notifications_none_rounded,
                label: interested
                    ? context.tr('coming_soon.interest_saved')
                    : context.tr('coming_soon.interest'),
                onPressed: () async {
                  await ref.read(interestProvider.notifier).toggle(f.featureId);
                  if (!context.mounted) return;
                  showAppSnack(
                    context,
                    context.tr(interested
                        ? 'coming_soon.interest_removed_snack'
                        : 'coming_soon.interest_snack'),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.s),
              Text(
                context.tr('coming_soon.interest_hint'),
                style: t.bodySmall,
                textAlign: TextAlign.center,
              ),
              if (canPop) ...[
                const SizedBox(height: AppSpacing.l),
                AppButton(
                  kind: AppButtonKind.text,
                  icon: Icons.arrow_back_rounded,
                  label: context.tr('common.back'),
                  onPressed: () => context.pop(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

final featureRegistryProvider = Provider<FeatureRegistry>(
  (ref) => FeatureRegistry(
    capabilities: ref.watch(capabilitiesProvider),
    hasPremium: ref.watch(hasPremiumProvider).value ?? false,
  ),
);

/// Rota kapısı: özellik kullanılabilir değilse aktif ekran yerine durumuna
/// uygun ekranı gösterir. V1'de V2/V3 rotaları burada ComingSoonScreen'e düşer.
class FeatureGate extends ConsumerWidget {
  const FeatureGate({super.key, required this.featureId, this.builder});
  final String featureId;
  final WidgetBuilder? builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reg = ref.watch(featureRegistryProvider);
    final def = reg.byId(featureId);
    final availability = reg.availabilityOf(featureId);
    switch (availability) {
      case FeatureAvailability.available:
        if (builder != null) return builder!(context);
        return ComingSoonScreen(feature: def);
      case FeatureAvailability.comingSoon:
        return ComingSoonScreen(feature: def);
      case FeatureAvailability.temporarilyUnavailable:
        return AppScaffold(
          title: context.tr(def.labelKey),
          body: const TemporarilyUnavailableState(key: Key('temporarily_unavailable')),
        );
      case FeatureAvailability.premiumRequired:
        // V1'de Premium kapalıdır; abonelik SATILMAZ. Bu durum V2'de aktifleşir.
        return ComingSoonScreen(feature: reg.byId('profile_premium'));
    }
  }
}

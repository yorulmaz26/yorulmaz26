import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/app_providers.dart';
import '../../../core/cloud/cloud_backend.dart';
import '../../../core/design_system/brand.dart';
import '../../../core/design_system/components.dart';
import '../../../core/entitlements/entitlements.dart';
import '../../../core/localization/l10n.dart';
import '../data/billing.dart';
import '../domain/ai_models.dart';
import 'ai_widgets.dart';

/// /profile/premium — abonelik. Fiyat/deneme/yenileme yalnız mağazadan;
/// Premium yalnız sunucu doğrulamasından sonra açılır. Reklam yoktur.
class PremiumScreen extends ConsumerStatefulWidget {
  const PremiumScreen({super.key, this.productIds});

  /// Test için; varsayılan `PREMIUM_PRODUCT_IDS` derleme ayarı.
  final List<String>? productIds;

  @override
  ConsumerState<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends ConsumerState<PremiumScreen> {
  late final PremiumController _c;
  PremiumState _s = const PremiumState();

  @override
  void initState() {
    super.initState();
    _c = PremiumController(
      gateway: ref.read(billingGatewayProvider),
      backend: ref.read(cloudBackendProvider),
      entitlements: ref.read(entitlementRepositoryProvider),
      productIds: widget.productIds ?? configuredProductIds(),
      isGuest: ref.read(sessionProvider).isGuest,
      now: ref.read(clockProvider),
      onState: (s) {
        if (mounted) setState(() => _s = s);
      },
    );
    _c.init();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _manage() async {
    final ios = defaultTargetPlatform == TargetPlatform.iOS;
    final id = _s.products.firstOrNull?.id;
    await launchUrl(manageSubscriptionUri(id, ios: ios), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(entitlementCloudSyncProvider);
    final premium = ref.watch(hasPremiumProvider).value ?? false;
    final guest = ref.watch(sessionProvider).isGuest;
    final theme = Theme.of(context);

    return AppScaffold(
      title: context.tr('feature.profile_premium'),
      body: ListView(
        children: [
          const BrandPhoto(BrandPhotos.profilePremium,
              aspectRatio: 2.2, maxHeightFactor: 0.22),
          const SizedBox(height: AppSpacing.m),
          AppCard(
            key: const Key('premium_status'),
            child: Row(
              children: [
                Icon(premium ? Icons.workspace_premium_rounded : Icons.person_outline_rounded),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(context.tr(premium ? 'premium.status.active' : 'premium.status.free'),
                      style: theme.textTheme.titleMedium),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          NoteCard(text: context.tr('premium.free_forever')),
          const SizedBox(height: 12),
          _ComparisonTable(),
          const SizedBox(height: 12),
          if (guest) const SignInRequired(messageKey: 'premium.sign_in'),
          if (_s.loading)
            const LoadingState()
          else if (!_s.storeAvailable || _s.products.isEmpty)
            NoteCard(
              key: const Key('premium_store_unavailable'),
              text: context.tr('premium.store_unavailable'),
            )
          else
            for (final p in _s.products)
              AppCard(
                key: Key('premium_product_${p.id}'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.title, style: theme.textTheme.titleSmall),
                    if (p.description.isNotEmpty) Text(p.description),
                    const SizedBox(height: 4),
                    Text(p.price, style: theme.textTheme.titleMedium),
                    Text(context.tr('premium.store_terms'), style: theme.textTheme.bodySmall),
                    const SizedBox(height: 8),
                    AppButton(
                      key: Key('premium_buy_${p.id}'),
                      label: context.tr('premium.buy'),
                      loading: _s.busy,
                      onPressed: guest || premium ? null : () => _c.buy(p),
                    ),
                  ],
                ),
              ),
          if (_s.pending)
            NoteCard(key: const Key('premium_pending'), text: context.tr('premium.pending')),
          if (_s.error != null)
            NoteCard(key: const Key('premium_error'), warning: true, text: context.tr(_s.error!)),
          if (_s.message != null) NoteCard(text: context.tr(_s.message!)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              TextButton(
                key: const Key('premium_restore'),
                onPressed: guest || _s.busy ? null : _c.restore,
                child: Text(context.tr('premium.restore')),
              ),
              TextButton(
                key: const Key('premium_manage'),
                onPressed: _manage,
                child: Text(context.tr('premium.manage')),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(context.tr('premium.note.data'), style: theme.textTheme.bodySmall),
          Text(context.tr('premium.note.adult'), style: theme.textTheme.bodySmall),
          Text(context.tr('premium.note.no_ads'), style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _ComparisonTable extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    String cell(String tier, String f) {
      final l = defaultQuotaTable[tier]![f]!;
      return context.tr('premium.table.limits', {'d': l.daily, 'm': l.monthly});
    }

    TableRow row(String label, String free, String prem, {bool head = false}) => TableRow(
          children: [
            for (final t in [label, free, prem])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                child: Text(t, style: head ? theme.textTheme.labelLarge : theme.textTheme.bodySmall),
              ),
          ],
        );

    return AppCard(
      key: const Key('premium_table'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Table(
            columnWidths: const {0: FlexColumnWidth(1.4)},
            children: [
              row('', context.tr('premium.table.free'), context.tr('premium.table.premium'), head: true),
              row(context.tr('premium.table.local'), context.tr('premium.table.unlimited_local'),
                  context.tr('premium.table.unlimited_local')),
              row(context.tr('premium.table.chat'), cell('free', 'chat'), cell('premium', 'chat')),
              row(context.tr('premium.table.try_on'), cell('free', 'tryOn'), cell('premium', 'tryOn')),
              row(context.tr('premium.table.recognition'), cell('free', 'recognition'),
                  cell('premium', 'recognition')),
            ],
          ),
          const SizedBox(height: 4),
          Text(context.tr('premium.table.note'), style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

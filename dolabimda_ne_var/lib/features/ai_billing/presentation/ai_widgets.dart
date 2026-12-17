import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/components.dart';
import '../../../core/entitlements/entitlements.dart';
import '../../../core/localization/l10n.dart';
import '../domain/ai_models.dart';

String _date(BuildContext context, DateTime? d) => d == null
    ? '—'
    : DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format(d.toLocal());

/// Kalan sunucu hakkı ve yenilenme tarihi. Değerler sunucudan gelir;
/// istemci tahmin etmez.
class QuotaBadge extends StatelessWidget {
  const QuotaBadge({super.key, required this.quota});

  /// Yerel önbellekteki [QuotaStatus]'tan rozet.
  QuotaBadge.fromStatus(QuotaStatus s, {Key? key})
      : this(
          key: key,
          quota: QuotaInfo(remainingMonth: s.remaining, monthReset: s.resetsAt),
        );

  final QuotaInfo? quota;

  @override
  Widget build(BuildContext context) {
    final q = quota;
    final theme = Theme.of(context);
    final text = q == null
        ? context.tr('quota.unknown')
        : [
            if (q.remainingDay != null)
              context.tr('quota.day', {'n': q.remainingDay}),
            if (q.remainingMonth != null)
              context.tr('quota.month', {'n': q.remainingMonth}),
            if (q.nextReset != null)
              context.tr('quota.reset', {'date': _date(context, q.nextReset)}),
          ].join(' · ');
    return Semantics(
      container: true,
      child: Container(
        key: const Key('quota_badge'),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s, vertical: AppSpacing.xs),
        decoration: BoxDecoration(
          color: q != null && q.exhausted
              ? theme.colorScheme.errorContainer
              : theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.data_usage_rounded, size: 16, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: AppSpacing.xs),
            Flexible(child: Text(text, style: theme.textTheme.labelMedium)),
          ],
        ),
      ),
    );
  }
}

/// Açık rıza kartı: ne gönderildiği/saklandığı açıkça yazılır; anahtar
/// kapalıyken ilgili sunucu işlemi başlatılmaz.
class ConsentCard extends StatelessWidget {
  const ConsentCard({
    super.key,
    required this.switchKey,
    required this.titleKey,
    required this.pointKeys,
    required this.granted,
    required this.onChanged,
  });

  final Key switchKey;
  final String titleKey;
  final List<String> pointKeys;
  final bool granted;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchListTile(
            key: switchKey,
            contentPadding: EdgeInsets.zero,
            value: granted,
            onChanged: onChanged,
            title: Text(context.tr(titleKey), style: theme.textTheme.titleSmall),
            subtitle: Text(context.tr(granted ? 'consent.on' : 'consent.off')),
          ),
          for (final k in pointKeys)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, size: 16, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(width: AppSpacing.s),
                  Expanded(child: Text(context.tr(k), style: theme.textTheme.bodySmall)),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.s),
            child: Text(context.tr('consent.revoke_note'), style: theme.textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}

/// Bilgi notu (dürüst sınırlama açıklamaları için).
class NoteCard extends StatelessWidget {
  const NoteCard({super.key, required this.text, this.icon = Icons.info_outline_rounded, this.warning = false});
  final String text;
  final IconData icon;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AppCard(
      color: warning ? cs.errorContainer : cs.surfaceContainerHighest,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: warning ? cs.onErrorContainer : cs.onSurfaceVariant),
          const SizedBox(width: AppSpacing.s),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

/// Hesap gerektiren bulut özelliklerinde misafir durumu.
class SignInRequired extends StatelessWidget {
  const SignInRequired({super.key, required this.messageKey});
  final String messageKey;

  @override
  Widget build(BuildContext context) => EmptyState(
        key: const Key('cloud_sign_in_required'),
        icon: Icons.lock_person_outlined,
        title: context.tr('consent.sign_in.title'),
        message: context.tr(messageKey),
        actionLabel: context.tr('consent.sign_in.action'),
        onAction: () => context.push('/auth/sign-in'),
      );
}

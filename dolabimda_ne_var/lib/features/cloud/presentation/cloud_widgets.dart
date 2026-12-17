import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/components.dart';
import '../../../core/localization/l10n.dart';
import '../data/cloud_common.dart';

/// Bulut özelliği bu oturumda kullanılamıyorsa dürüst açıklama.
class CloudBlockedView extends StatelessWidget {
  const CloudBlockedView({super.key, required this.messageKey});
  final String messageKey;
  @override
  Widget build(BuildContext context) => EmptyState(
        key: const Key('cloud_blocked'),
        icon: Icons.cloud_off_outlined,
        title: context.tr('cloud.unavailable.title'),
        message: context.tr(messageKey),
      );
}

class InfoLine extends StatelessWidget {
  const InfoLine(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) {
    final pal = AppTokens.of(context).palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 18, color: pal.textSecondary),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(text,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: pal.textSecondary)),
          ),
        ],
      ),
    );
  }
}

String formatWhen(BuildContext context, DateTime utc) {
  final l = utc.toLocal();
  final m = MaterialLocalizations.of(context);
  return '${m.formatMediumDate(l)} ${m.formatTimeOfDay(TimeOfDay.fromDateTime(l), alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context))}';
}

/// Bulut işlemini çalıştırır; hatayı yerelleştirilmiş mesajla gösterir.
Future<T?> runCloudAction<T>(BuildContext context, Future<T> Function() action,
    {String? successKey}) async {
  try {
    final r = await action();
    if (context.mounted && successKey != null) showAppSnack(context, context.tr(successKey));
    return r;
  } catch (e) {
    if (context.mounted) showAppSnack(context, context.tr(cloudErrorKey(e)));
    return null;
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/brand.dart';
import '../../../core/design_system/components.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/util/ids_and_dates.dart';
import '../data/inbox_repository.dart';

/// Uygulama içi bildirim merkezi. Kayıtlar yalnızca cihazdadır; sistem
/// bildirimi kullanıcı izin vermeden gönderilmez.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(inboxProvider);
    final repo = ref.read(inboxRepositoryProvider);
    final hasItems = items.value?.isNotEmpty ?? false;
    final lang = context.l10n.languageCode;
    return AppScaffold(
      title: context.tr('feature.notifications'),
      actions: [
        if (hasItems)
          PopupMenuButton<String>(
            key: const Key('notif_menu'),
            tooltip: context.tr('notif.menu'),
            onSelected: (v) async {
              if (v == 'read') await repo.markAllRead();
              if (v == 'clear' && context.mounted) {
                final ok = await confirmDialog(context,
                    title: context.tr('notif.clear'),
                    message: context.tr('notif.clear.confirm'),
                    confirmLabel: context.tr('notif.clear'),
                    destructive: true);
                if (ok) await repo.clearAll();
              }
            },
            itemBuilder: (ctx) => [
              PopupMenuItem(value: 'read', child: Text(ctx.tr('notif.mark_all_read'))),
              PopupMenuItem(value: 'clear', child: Text(ctx.tr('notif.clear'))),
            ],
          ),
      ],
      body: items.when(
        loading: () => const LoadingState(),
        error: (_, _) => ErrorState(onRetry: () => ref.invalidate(inboxProvider)),
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(
              key: const Key('notif_empty'),
              photo: BrandPhotos.homeNotifications,
              icon: Icons.notifications_none_rounded,
              title: context.tr('notif.empty.title'),
              message: context.tr('notif.empty.body'),
              actionLabel: context.tr('notif.reminder_settings'),
              onAction: () => context.go('/profile/settings'),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
            itemCount: list.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final n = list[i];
              final args = decodeMap(n.args);
              final unread = n.readAt == null;
              return ListTile(
                key: Key('notif_${n.id}'),
                minTileHeight: 64,
                leading: Icon(unread
                    ? Icons.circle_notifications_rounded
                    : Icons.notifications_none_rounded),
                title: Text(context.tr(n.titleKey, args),
                    style: unread
                        ? const TextStyle(fontWeight: FontWeight.w600)
                        : null),
                subtitle: Text(
                    '${context.tr(n.bodyKey, args)}\n${DateFormat.yMMMd(lang).add_Hm().format(n.createdAt.toLocal())}'),
                isThreeLine: true,
                onTap: () async {
                  await repo.markRead(n.id);
                  if (n.route != null && context.mounted) context.go(n.route!);
                },
              );
            },
          );
        },
      ),
    );
  }
}

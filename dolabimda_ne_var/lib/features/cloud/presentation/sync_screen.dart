import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/components.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/persistence/database.dart';
import '../../../core/privacy/consents.dart';
import '../data/sync_controller.dart';
import 'cloud_widgets.dart';

String formatBytes(int b) {
  if (b < 1024) return '$b B';
  if (b < 1024 * 1024) return '${(b / 1024).toStringAsFixed(1)} KB';
  return '${(b / (1024 * 1024)).toStringAsFixed(1)} MB';
}

/// Profil › Bulut yedekleme ve senkron.
class SyncScreen extends ConsumerWidget {
  const SyncScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(syncControllerProvider);
    final ctrl = ref.read(syncControllerProvider.notifier);
    final consent = ref.watch(consentsProvider).value?[ConsentKind.cloudBackup] ?? false;
    final counts = ref.watch(syncQueueCountsProvider).value;
    final conflicts = ref.watch(openConflictsProvider).value ?? const <SyncConflict>[];

    if (s.gate == SyncGate.notConfigured || s.gate == SyncGate.guest) {
      return AppScaffold(
        title: context.tr('feature.profile_sync'),
        body: CloudBlockedView(
            messageKey: s.gate == SyncGate.guest ? 'cloud.need_account' : 'cloud.error.not_configured'),
      );
    }

    return AppScaffold(
      title: context.tr('feature.profile_sync'),
      body: ListView(
        key: const Key('sync_list'),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.tr('sync.consent.title'),
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(context.tr('sync.consent.body')),
                SwitchListTile(
                  key: const Key('sync_consent'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.tr('sync.consent.toggle')),
                  value: consent,
                  onChanged: (v) => ctrl.setBackupConsent(v),
                ),
                SwitchListTile(
                  key: const Key('sync_wifi_only'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.tr('sync.wifi_only')),
                  value: s.wifiOnly,
                  onChanged: (v) => ctrl.setWifiOnly(v),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.m),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.lastSyncAt == null
                      ? context.tr('sync.never')
                      : context.tr('sync.last', {'time': formatWhen(context, s.lastSyncAt!)}),
                  key: const Key('sync_last'),
                ),
                if (counts != null)
                  Text(context.tr('sync.queue', {
                    'pending': counts.pending,
                    'failed': counts.failed + counts.dead,
                  })),
                Text(context.tr('sync.bytes', {'size': formatBytes(s.totalBytesUp)})),
                if (s.lastReport != null)
                  Text(context.tr('sync.report', {
                    'pushed': s.lastReport!.pushed,
                    'pulled': s.lastReport!.pulled,
                    'merged': s.lastReport!.merged,
                    'conflicts': s.lastReport!.conflicts,
                  })),
                if (s.gate == SyncGate.noCapability)
                  Text(context.tr('cloud.error.not_configured')),
                if (s.lastErrorKey != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Text(context.tr(s.lastErrorKey!),
                        key: const Key('sync_error'),
                        style: TextStyle(color: AppTokens.of(context).palette.error)),
                  ),
                const SizedBox(height: AppSpacing.s),
                Wrap(
                  spacing: AppSpacing.s,
                  runSpacing: AppSpacing.s,
                  children: [
                    AppButton(
                      key: const Key('sync_now'),
                      label: context.tr('sync.now'),
                      icon: Icons.sync_rounded,
                      loading: s.running,
                      onPressed: s.gate == SyncGate.ready ? () => ctrl.syncNow() : null,
                    ),
                    if (s.running)
                      AppButton(
                        key: const Key('sync_cancel'),
                        label: context.tr('common.cancel'),
                        kind: AppButtonKind.secondary,
                        onPressed: ctrl.cancel,
                      ),
                  ],
                ),
                if (s.gate == SyncGate.noConsent)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Text(context.tr('sync.gate.no_consent')),
                  ),
              ],
            ),
          ),
          if (conflicts.isNotEmpty) ...[
            SectionHeader(context.tr('sync.conflicts.title')),
            for (final c in conflicts) _ConflictCard(conflict: c),
          ],
          const SizedBox(height: AppSpacing.m),
          InfoLine(context.tr('sync.note.photos')),
          InfoLine(context.tr('sync.note.off_keeps_local')),
          InfoLine(context.tr('sync.note.fair_use')),
          const SizedBox(height: AppSpacing.l),
        ],
      ),
    );
  }
}

class _ConflictCard extends ConsumerStatefulWidget {
  const _ConflictCard({required this.conflict});
  final SyncConflict conflict;
  @override
  ConsumerState<_ConflictCard> createState() => _ConflictCardState();
}

class _ConflictCardState extends ConsumerState<_ConflictCard> {
  final choice = <String, String>{};
  bool busy = false;

  String _show(Object? v) {
    if (v == null) return '—';
    final t = v.toString();
    return t.length > 60 ? '${t.substring(0, 60)}…' : t;
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.conflict;
    final local = (jsonDecode(c.localJson) as Map).cast<String, Object?>();
    final remote = (jsonDecode(c.remoteJson) as Map).cast<String, Object?>();
    final fields = (jsonDecode(c.fields) as List).cast<String>();
    final name = (local['name'] ?? remote['name'] ?? c.entityId).toString();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s),
      child: AppCard(
        key: Key('conflict_${c.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('sync.conflict.item', {'name': name}),
                style: Theme.of(context).textTheme.titleSmall),
            for (final f in fields) ...[
              const SizedBox(height: AppSpacing.s),
              Text(f == 'deleted_at' ? context.tr('sync.conflict.deleted') : f,
                  style: Theme.of(context).textTheme.labelLarge),
              SegmentedButton<String>(
                key: Key('conflict_${c.id}_$f'),
                emptySelectionAllowed: true,
                segments: [
                  ButtonSegment(
                      value: 'local',
                      label: Text(context.tr('sync.conflict.device', {'v': _show(local[f])}))),
                  ButtonSegment(
                      value: 'remote',
                      label: Text(context.tr('sync.conflict.cloud', {'v': _show(remote[f])}))),
                ],
                selected: {if (choice[f] != null) choice[f]!},
                onSelectionChanged: (v) => setState(() {
                  if (v.isEmpty) {
                    choice.remove(f);
                  } else {
                    choice[f] = v.first;
                  }
                }),
              ),
            ],
            const SizedBox(height: AppSpacing.s),
            AppButton(
              key: Key('conflict_${c.id}_apply'),
              label: context.tr('sync.conflict.apply'),
              loading: busy,
              onPressed: fields.every(choice.containsKey)
                  ? () async {
                      setState(() => busy = true);
                      try {
                        await ref.read(syncControllerProvider.notifier).resolve(c.id, choice);
                      } finally {
                        if (mounted) setState(() => busy = false);
                      }
                    }
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

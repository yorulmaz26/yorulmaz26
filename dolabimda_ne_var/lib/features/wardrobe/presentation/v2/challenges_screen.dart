import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_providers.dart';
import '../../../../core/design_system/components.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/persistence/database.dart';
import '../../../../core/util/ids_and_dates.dart';
import '../../data/wardrobe_repository.dart';
import '../../data/wardrobe_v2_repository.dart';
import '../../domain/wardrobe_v2_models.dart';
import 'care_advanced_screen.dart' show InfoNote;
import 'garment_picker.dart';

/// /wardrobe/challenges — isteğe bağlı keşif görevleri. İlerleme yalnızca
/// gerçek giyilme kayıtlarından hesaplanır; harcamaya teşvik yoktur.
class ChallengesScreen extends ConsumerStatefulWidget {
  const ChallengesScreen({super.key});
  @override
  ConsumerState<ChallengesScreen> createState() => _ChallengesState();
}

class _ChallengesState extends ConsumerState<ChallengesScreen> {
  @override
  void initState() {
    super.initState();
    // Açılışta ilerlemeyi gerçek kayıtlardan yenile.
    Future.microtask(() => ref.read(wardrobeV2RepositoryProvider).refreshChallenges());
  }

  Future<void> _start(ChallengeTemplate t) async {
    final repo = ref.read(wardrobeV2RepositoryProvider);
    var candidates = <String>[];
    if (t == ChallengeTemplate.forgotten) {
      final all = await ref.read(wardrobeRepositoryProvider).all();
      final rep = unusedReport(all, await repo.wears(),
          thresholdDays: 90, today: ref.read(clockProvider)());
      candidates = [for (final u in rep.items) u.garment.id];
      if (candidates.isEmpty) {
        if (mounted) showAppSnack(context, context.tr('challenge.forgotten.none'));
        return;
      }
    } else if (t == ChallengeTemplate.fewPieces) {
      if (!mounted) return;
      final picked = await pickGarments(context,
          title: context.tr('challenge.few_pieces.pick'), max: 10);
      if (picked == null || picked.length < 3) {
        if (mounted && picked != null) {
          showAppSnack(context, context.tr('challenge.few_pieces.min'));
        }
        return;
      }
      candidates = picked.toList();
    }
    await repo.startChallenge(t, candidateIds: candidates);
    await repo.refreshChallenges();
    if (mounted) showAppSnack(context, context.tr('challenge.started'));
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(challengesProvider);
    // Yeni giyilme kaydı geldiğinde ilerlemeyi güncelle.
    ref.listen(wearRecordsProvider, (_, _) {
      ref.read(wardrobeV2RepositoryProvider).refreshChallenges();
    });
    final t = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return AppScaffold(
      title: context.tr('feature.wardrobe_challenges'),
      body: async.when(
        loading: () => const LoadingState(),
        error: (e, _) => ErrorState(onRetry: () => ref.invalidate(challengesProvider)),
        data: (list) {
          final active = list.where((c) => c.status == 'active').toList();
          final past = list.where((c) => c.status != 'active').toList();
          String range(Challenge c) =>
              '${DateFormat.MMMd(locale).format(parseLocalDateKey(c.startDate))} – '
              '${DateFormat.MMMd(locale).format(parseLocalDateKey(c.endDate))}';
          return ListView(
            key: const Key('challenges_list'),
            padding: const EdgeInsets.only(bottom: AppSpacing.xl),
            children: [
              const SizedBox(height: AppSpacing.s),
              Text(context.tr('challenge.intro'), style: t.bodyMedium),
              if (active.isNotEmpty) SectionHeader(context.tr('challenge.active')),
              for (final c in active)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s),
                  child: AppCard(
                    key: Key('challenge_${c.templateKey}'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(context.tr('challenge.${c.templateKey}.title'),
                            style: t.titleMedium),
                        Text(range(c), style: t.bodySmall),
                        const SizedBox(height: AppSpacing.xs),
                        LinearProgressIndicator(value: c.progress / c.target),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          context.tr('challenge.progress',
                              {'progress': c.progress, 'target': c.target}),
                          key: Key('challenge_progress_${c.templateKey}'),
                        ),
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: TextButton(
                            key: Key('challenge_abandon_${c.templateKey}'),
                            onPressed: () => ref
                                .read(wardrobeV2RepositoryProvider)
                                .abandonChallenge(c.id),
                            child: Text(context.tr('challenge.abandon')),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              SectionHeader(context.tr('challenge.available')),
              for (final tpl in ChallengeTemplate.values)
                if (!active.any((c) => c.templateKey == tpl.key))
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.s),
                    child: AppCard(
                      key: Key('challenge_tpl_${tpl.key}'),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(context.tr(tpl.titleKey), style: t.titleMedium),
                          Text(context.tr(tpl.descKey), style: t.bodySmall),
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: FilledButton.tonal(
                              key: Key('challenge_start_${tpl.key}'),
                              onPressed: () => _start(tpl),
                              child: Text(context.tr('challenge.start')),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              if (past.isNotEmpty) SectionHeader(context.tr('challenge.history')),
              for (final c in past.take(30))
                ListTile(
                  key: Key('challenge_hist_${c.id}'),
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(c.status == 'completed'
                      ? Icons.emoji_events_outlined
                      : Icons.flag_outlined),
                  title: Text(context.tr('challenge.${c.templateKey}.title')),
                  subtitle: Text(
                      '${context.tr('challenge.state.${c.status}')} · ${range(c)} · '
                      '${c.progress}/${c.target}'),
                ),
              const SizedBox(height: AppSpacing.s),
              InfoNote(context.tr('challenge.note')),
            ],
          );
        },
      ),
    );
  }
}

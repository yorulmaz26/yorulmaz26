import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/components.dart';
import '../../../core/localization/l10n.dart';
import '../../outfits/data/outfit_repository.dart';
import '../../outfits/domain/outfit_models.dart';
import '../data/cloud_common.dart';
import '../data/family_repository.dart';
import '../data/poll_repository.dart';
import 'cloud_widgets.dart';

final _myPollsProvider = StreamProvider<List<PollInfo>>((ref) {
  final r = ref.watch(pollRepositoryProvider);
  return r == null ? Stream.value(const []) : r.watchMine();
});
final _invitedPollsProvider = StreamProvider<List<PollInfo>>((ref) {
  final r = ref.watch(pollRepositoryProvider);
  return r == null ? Stream.value(const []) : r.watchInvited();
});

/// Kombinler › "Hangisini giysem?" oylaması.
class PollScreen extends ConsumerWidget {
  const PollScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(pollRepositoryProvider);
    final title = context.tr('feature.outfits_poll');
    if (repo == null) {
      return AppScaffold(title: title, body: const CloudBlockedView(messageKey: 'cloud.need_account'));
    }
    final mine = ref.watch(_myPollsProvider);
    final invited = ref.watch(_invitedPollsProvider);
    Widget list(AsyncValue<List<PollInfo>> v, String emptyKey) => v.when(
          loading: () => const Padding(padding: EdgeInsets.all(AppSpacing.m), child: LoadingState()),
          error: (e, _) => Text(context.tr(cloudErrorKey(e))),
          data: (ps) => ps.isEmpty
              ? Text(context.tr(emptyKey))
              : Column(children: [for (final p in ps) _PollTile(poll: p)]),
        );
    return AppScaffold(
      title: title,
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('poll_new'),
        onPressed: () => Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => const PollCreateScreen())),
        icon: const Icon(Icons.add_rounded),
        label: Text(context.tr('poll.new')),
      ),
      body: ListView(key: const Key('poll_list'), children: [
        InfoLine(context.tr('poll.intro')),
        SectionHeader(context.tr('poll.mine')),
        list(mine, 'poll.mine.empty'),
        SectionHeader(context.tr('poll.invited')),
        list(invited, 'poll.invited.empty'),
        const SizedBox(height: 96),
      ]),
    );
  }
}

class _PollTile extends StatelessWidget {
  const _PollTile({required this.poll});
  final PollInfo poll;
  @override
  Widget build(BuildContext context) {
    final open = poll.isOpenAt(DateTime.now().toUtc());
    return ListTile(
      key: Key('poll_${poll.id}'),
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.how_to_vote_outlined),
      title: Text(poll.title),
      subtitle: Text(open
          ? context.tr('poll.open_until', {'time': formatWhen(context, poll.expiresAt!)})
          : context.tr('poll.closed')),
      onTap: () => Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => PollDetailScreen(pollId: poll.id))),
    );
  }
}

class PollCreateScreen extends ConsumerStatefulWidget {
  const PollCreateScreen({super.key});
  @override
  ConsumerState<PollCreateScreen> createState() => _PollCreateScreenState();
}

class _PollCreateScreenState extends ConsumerState<PollCreateScreen> {
  final _title = TextEditingController();
  final _outfits = <String>{};
  final _invitees = <String>{};
  bool _anonymous = true;
  int _days = 1;
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(pollRepositoryProvider);
    final famRepo = ref.watch(familyRepositoryProvider).value;
    final outfits = ref.watch(outfitsProvider).value ?? const <OutfitView>[];
    final families = ref.watch(myFamiliesProvider).value ?? const <FamilyInfo>[];
    final people = <String>{
      for (final f in families)
        for (final u in f.members.keys)
          if (u != repo?.uid) u,
    }.toList()
      ..sort();
    return AppScaffold(
      title: context.tr('poll.new'),
      body: ListView(key: const Key('poll_create_list'), children: [
        AppTextField(
            fieldKey: const Key('poll_title'), controller: _title, label: context.tr('poll.title')),
        SectionHeader(context.tr('poll.pick_outfits')),
        if (outfits.length < 2) Text(context.tr('poll.need_outfits')),
        for (final o in outfits)
          CheckboxListTile(
            key: Key('poll_outfit_${o.id}'),
            contentPadding: EdgeInsets.zero,
            title: Text(o.name.isEmpty ? '—' : o.name),
            subtitle: Text(o.items.map((i) => i.name).join(', '), maxLines: 1, overflow: TextOverflow.ellipsis),
            value: _outfits.contains(o.id),
            onChanged: (v) => setState(() {
              if (v == true && _outfits.length < 4) _outfits.add(o.id);
              if (v != true) _outfits.remove(o.id);
            }),
          ),
        SectionHeader(context.tr('poll.invitees')),
        if (people.isEmpty) Text(context.tr('poll.no_people')),
        for (final u in people)
          CheckboxListTile(
            key: Key('poll_invitee_$u'),
            contentPadding: EdgeInsets.zero,
            title: Text(famRepo?.memberLabel(u) ?? context.tr('family.member_anon', {'id': shortUid(u)})),
            value: _invitees.contains(u),
            onChanged: (v) => setState(() => v == true ? _invitees.add(u) : _invitees.remove(u)),
          ),
        SwitchListTile(
          key: const Key('poll_anonymous'),
          contentPadding: EdgeInsets.zero,
          title: Text(context.tr('poll.anonymous')),
          subtitle: Text(context.tr('poll.anonymous.help')),
          value: _anonymous,
          onChanged: (v) => setState(() => _anonymous = v),
        ),
        Text(context.tr('poll.duration')),
        Wrap(spacing: AppSpacing.s, children: [
          for (final d in const [1, 3, 7])
            ChoiceChip(
              key: Key('poll_days_$d'),
              label: Text(context.tr('poll.days', {'n': d})),
              selected: _days == d,
              onSelected: (_) => setState(() => _days = d),
            ),
        ]),
        const SizedBox(height: AppSpacing.s),
        InfoLine(context.tr('poll.no_photos')),
        const SizedBox(height: AppSpacing.m),
        AppButton(
          key: const Key('poll_create'),
          label: context.tr('poll.create'),
          loading: _busy,
          expand: true,
          onPressed: repo == null
              ? null
              : () async {
                  final err = validatePollDraft(
                      title: _title.text,
                      optionCount: _outfits.length,
                      invitees: _invitees.toList(),
                      ownerUid: repo.uid,
                      duration: Duration(days: _days));
                  if (err != null) {
                    showAppSnack(context, context.tr(err));
                    return;
                  }
                  setState(() => _busy = true);
                  final ctx = context;
                  final id = await runCloudAction(
                      ctx,
                      () => repo.create(
                            title: _title.text,
                            outfits: [for (final o in outfits) if (_outfits.contains(o.id)) o],
                            invitees: _invitees.toList(),
                            anonymous: _anonymous,
                            duration: Duration(days: _days),
                          ),
                      successKey: 'poll.created');
                  if (!mounted) return;
                  setState(() => _busy = false);
                  if (id != null && context.mounted) Navigator.of(context).pop();
                },
        ),
        const SizedBox(height: AppSpacing.l),
      ]),
    );
  }
}

class PollDetailScreen extends ConsumerWidget {
  const PollDetailScreen({super.key, required this.pollId});
  final String pollId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(pollRepositoryProvider);
    if (repo == null) {
      return AppScaffold(
          title: context.tr('feature.outfits_poll'),
          body: const CloudBlockedView(messageKey: 'cloud.need_account'));
    }
    return StreamBuilder<PollInfo?>(
      stream: repo.watch(pollId),
      builder: (context, snap) {
        final p = snap.data;
        if (snap.hasError) {
          return AppScaffold(
              title: context.tr('feature.outfits_poll'),
              body: Text(context.tr(cloudErrorKey(snap.error!))));
        }
        if (p == null) {
          return AppScaffold(title: context.tr('feature.outfits_poll'), body: const LoadingState());
        }
        final isOwner = p.ownerId == repo.uid;
        final open = p.isOpenAt(DateTime.now().toUtc());
        return AppScaffold(
          title: p.title,
          body: StreamBuilder<int?>(
            stream: isOwner ? Stream.value(null) : repo.watchMyVote(pollId),
            builder: (context, voteSnap) {
              final myVote = voteSnap.data;
              return StreamBuilder<PollResults?>(
                stream: repo.watchResults(pollId),
                builder: (context, resSnap) {
                  final res = resSnap.data;
                  return ListView(key: const Key('poll_detail'), children: [
                    Text(open
                        ? context.tr('poll.open_until', {'time': formatWhen(context, p.expiresAt!)})
                        : context.tr('poll.closed')),
                    if (p.anonymous) InfoLine(context.tr('poll.anonymous.on')),
                    for (final (i, o) in p.options.indexed)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.s),
                        child: AppCard(
                          key: Key('poll_option_$i'),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(o['label']?.toString() ?? '—',
                                style: Theme.of(context).textTheme.titleMedium),
                            Text([
                              for (final pc in (o['pieces'] as List?) ?? const [])
                                if (pc is Map) pc['name']?.toString() ?? '',
                            ].where((s) => s.isNotEmpty).join(', ')),
                            if (res != null && i < res.counts.length)
                              Text(context.tr('poll.votes', {'n': res.counts[i]}),
                                  key: Key('poll_count_$i')),
                            if (!isOwner && open && myVote == null)
                              AppButton(
                                key: Key('poll_vote_$i'),
                                label: context.tr('poll.vote'),
                                onPressed: () => runCloudAction(context, () => repo.vote(pollId, i),
                                    successKey: 'poll.voted'),
                              ),
                            if (myVote == i)
                              Text(context.tr('poll.your_vote'), key: const Key('poll_my_vote')),
                          ]),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.m),
                    if (res == null)
                      InfoLine(context.tr('poll.results.pending'))
                    else
                      Text(context.tr('poll.results.total', {'n': res.total}),
                          key: const Key('poll_total')),
                    if (isOwner && open)
                      AppButton(
                        key: const Key('poll_close'),
                        label: context.tr('poll.close'),
                        kind: AppButtonKind.secondary,
                        onPressed: () => runCloudAction(context, () => repo.close(pollId)),
                      ),
                    if (isOwner)
                      AppButton(
                        key: const Key('poll_delete'),
                        label: context.tr('poll.delete'),
                        kind: AppButtonKind.text,
                        onPressed: () async {
                          final yes = await confirmDialog(context,
                              title: context.tr('poll.delete'),
                              message: context.tr('poll.delete.body'),
                              confirmLabel: context.tr('poll.delete'),
                              destructive: true);
                          if (!yes || !context.mounted) return;
                          final ok = await runCloudAction(context, () async {
                            await repo.delete(pollId);
                            return true;
                          });
                          if (ok == true && context.mounted) Navigator.of(context).pop();
                        },
                      ),
                  ]);
                },
              );
            },
          ),
        );
      },
    );
  }
}

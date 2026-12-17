import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/app_providers.dart';
import '../../../core/design_system/components.dart';
import '../../../core/localization/l10n.dart';
import '../../outfits/data/outfit_repository.dart';
import '../../outfits/domain/suggestion_engine.dart';
import '../../wardrobe/data/wardrobe_repository.dart';
import '../../wardrobe/domain/wardrobe_models.dart';
import '../data/couple_repository.dart';
import '../data/family_repository.dart';
import 'cloud_widgets.dart';

final _sharedProvider = StreamProvider.family<List<SharedGarment>, String>((ref, fid) {
  final repo = ref.watch(coupleShareRepositoryProvider);
  if (repo == null) return Stream.value(const []);
  return repo.watch(fid);
});

/// Kombinler › Çift kombini.
class CoupleScreen extends ConsumerStatefulWidget {
  const CoupleScreen({super.key});
  @override
  ConsumerState<CoupleScreen> createState() => _CoupleScreenState();
}

class _CoupleScreenState extends ConsumerState<CoupleScreen> {
  final _join = TextEditingController();
  bool _busy = false;
  List<CouplePair>? _pairs;

  @override
  void dispose() {
    _join.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() f, {String? ok}) async {
    setState(() => _busy = true);
    await runCloudAction(context, f, successKey: ok);
    if (mounted) {
      refreshFamilies(ref);
      setState(() => _busy = false);
    }
  }

  Future<void> _invite(FamilyRepository repo, String fid) async {
    final res = await runCloudAction(context, () => repo.invite(fid));
    if (res == null || !mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.tr('couple.invite.title')),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(ctx.tr('family.invite.body')),
          const SizedBox(height: AppSpacing.s),
          SelectableText(res.link, key: const Key('couple_invite_link')),
        ]),
        actions: [
          TextButton(
              onPressed: () => Clipboard.setData(ClipboardData(text: res.link)),
              child: Text(ctx.tr('family.invite.copy'))),
          FilledButton(
              onPressed: () => SharePlus.instance.share(
                  ShareParams(text: ctx.tr('family.invite.share_text', {'link': res.link}))),
              child: Text(ctx.tr('family.invite.share'))),
        ],
      ),
    );
  }

  void _suggest(List<GarmentModel> mine, List<SharedGarment> partnerShared) {
    final slotMap = ref.read(slotMapProvider);
    final season = Season.ofMonth(ref.read(clockProvider)().month);
    const engine = SuggestionEngine();
    final my = engine.suggest(SuggestionRequest(
        garments: mine, slotOfCategory: slotMap, season: season, maxCandidates: 5));
    final partner = engine.suggest(SuggestionRequest(
        garments: [for (final s in partnerShared) s.toModel()],
        slotOfCategory: partnerSlotMap,
        season: season,
        maxCandidates: 5));
    setState(() => _pairs = pairCoupleOutfits(my.candidates, partner.candidates));
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(familyRepositoryProvider).value;
    final title = context.tr('feature.outfits_couple');
    if (repo == null) {
      return AppScaffold(title: title, body: const CloudBlockedView(messageKey: 'cloud.need_account'));
    }
    final couple = (ref.watch(myFamiliesProvider).value ?? const <FamilyInfo>[])
        .where((f) => f.isCouple)
        .firstOrNull;

    if (couple == null) {
      return AppScaffold(
        title: title,
        body: ListView(key: const Key('couple_list'), children: [
          Text(context.tr('couple.intro')),
          const SizedBox(height: AppSpacing.m),
          AppButton(
            key: const Key('couple_create'),
            label: context.tr('couple.create'),
            icon: Icons.favorite_border_rounded,
            loading: _busy,
            onPressed: () => _run(() => repo.create('couple'), ok: 'couple.created'),
          ),
          SectionHeader(context.tr('family.join.title')),
          AppTextField(
              fieldKey: const Key('couple_join_field'),
              controller: _join,
              label: context.tr('family.join.field'),
              hint: context.tr('family.join.hint')),
          const SizedBox(height: AppSpacing.s),
          AppButton(
            key: const Key('couple_join'),
            label: context.tr('family.join.action'),
            kind: AppButtonKind.secondary,
            onPressed: () => _run(() => repo.accept(_join.text), ok: 'family.joined'),
          ),
          const SizedBox(height: AppSpacing.m),
          InfoLine(context.tr('couple.note.adults')),
        ]),
      );
    }

    final me = repo.uid;
    final partnerUid = couple.members.keys.where((u) => u != me).firstOrNull;
    final myConsent = couple.consents[me] == true;
    final partnerConsent = partnerUid != null && couple.consents[partnerUid] == true;
    final shared = couple.coupleOpen
        ? (ref.watch(_sharedProvider(couple.id)).value ?? const <SharedGarment>[])
        : const <SharedGarment>[];
    final mySharedIds = {for (final s in shared) if (s.ownerId == me) s.refId};
    final partnerShared = [for (final s in shared) if (s.ownerId != me) s];
    final garments = (ref.watch(garmentsProvider).value ?? const <GarmentModel>[])
        .where((g) => !g.archived)
        .toList();
    final shareRepo = ref.watch(coupleShareRepositoryProvider);
    final slotMap = ref.watch(slotMapProvider);

    return AppScaffold(
      title: title,
      body: ListView(
        key: const Key('couple_list'),
        children: [
          AppCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                  partnerUid == null
                      ? context.tr('couple.waiting_partner')
                      : context.tr(couple.coupleOpen ? 'couple.status.open' : 'couple.status.closed'),
                  key: const Key('couple_status'),
                  style: Theme.of(context).textTheme.titleMedium),
              SwitchListTile(
                key: const Key('couple_consent'),
                contentPadding: EdgeInsets.zero,
                title: Text(context.tr('couple.my_consent')),
                subtitle: Text(context.tr('couple.my_consent.help')),
                value: myConsent,
                onChanged: _busy ? null : (v) => _run(() => repo.setCoupleConsent(couple.id, v)),
              ),
              if (partnerUid != null)
                Text(context.tr(partnerConsent ? 'couple.partner_consent.yes' : 'couple.partner_consent.no')),
              if (partnerUid == null && couple.roleOf(me) == 'owner')
                AppButton(
                  key: const Key('couple_invite'),
                  label: context.tr('couple.invite.action'),
                  icon: Icons.link_rounded,
                  onPressed: _busy ? null : () => _invite(repo, couple.id),
                ),
            ]),
          ),
          if (couple.coupleOpen && shareRepo != null) ...[
            SectionHeader(context.tr('couple.share.title')),
            InfoLine(context.tr('couple.share.what')),
            for (final g in garments)
              CheckboxListTile(
                key: Key('couple_share_${g.id}'),
                contentPadding: EdgeInsets.zero,
                title: Text(g.name.isEmpty ? context.tr('couple.unnamed') : g.name),
                value: mySharedIds.contains(g.id),
                onChanged: _busy
                    ? null
                    : (v) => _run(() => v == true
                        ? shareRepo.share(couple.id, g, slotOfGarment(g, slotMap))
                        : shareRepo.unshare(couple.id, g.id)),
              ),
            if (garments.isEmpty) Text(context.tr('couple.share.empty')),
            SectionHeader(context.tr('couple.suggest.title')),
            Text(context.tr('couple.partner_shared', {'n': partnerShared.length})),
            const SizedBox(height: AppSpacing.s),
            AppButton(
              key: const Key('couple_suggest'),
              label: context.tr('couple.suggest.action'),
              icon: Icons.auto_awesome_outlined,
              onPressed: partnerShared.isEmpty
                  ? null
                  : () => _suggest(garments, partnerShared),
            ),
            if (_pairs != null && _pairs!.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.s),
                child: Text(context.tr('couple.suggest.none'), key: const Key('couple_none')),
              ),
            for (final (i, p) in (_pairs ?? const <CouplePair>[]).indexed)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.s),
                child: AppCard(
                  key: Key('couple_pair_$i'),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(context.tr('couple.pair.mine', {
                      'items': p.mine.pieces.map((e) => e.garment.name).join(', ')
                    })),
                    Text(context.tr('couple.pair.partner', {
                      'items': p.partner.pieces.map((e) => e.garment.name).join(', ')
                    })),
                    Text(context.tr(p.colorReasonKey),
                        style: Theme.of(context).textTheme.bodySmall),
                  ]),
                ),
              ),
          ],
          const SizedBox(height: AppSpacing.m),
          InfoLine(context.tr('couple.note.revoke')),
          AppButton(
            key: const Key('couple_leave'),
            label: context.tr('couple.leave'),
            kind: AppButtonKind.text,
            onPressed: _busy
                ? null
                : () async {
                    if (await confirmDialog(context,
                        title: context.tr('couple.leave'),
                        message: context.tr('couple.leave.body'),
                        confirmLabel: context.tr('couple.leave'),
                        destructive: true)) {
                      await _run(() => repo.leave(couple.id), ok: 'family.left');
                    }
                  },
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/design_system/components.dart';
import '../../../core/localization/l10n.dart';
import '../data/cloud_common.dart';
import '../data/family_repository.dart';
import 'cloud_widgets.dart';

/// Profil › Aile gardırobu.
class FamilyScreen extends ConsumerStatefulWidget {
  const FamilyScreen({super.key, this.initialInvite});
  final String? initialInvite;
  @override
  ConsumerState<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends ConsumerState<FamilyScreen> {
  late final _join = TextEditingController(text: widget.initialInvite ?? '');
  bool _busy = false;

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

  @override
  Widget build(BuildContext context) {
    final repoAsync = ref.watch(familyRepositoryProvider);
    final repo = repoAsync.value;
    if (repoAsync.isLoading) {
      return AppScaffold(title: context.tr('feature.profile_family'), body: const LoadingState());
    }
    if (repo == null) {
      return AppScaffold(
          title: context.tr('feature.profile_family'),
          body: const CloudBlockedView(messageKey: 'cloud.need_account'));
    }
    final families =
        (ref.watch(myFamiliesProvider).value ?? const <FamilyInfo>[]).where((f) => !f.isCouple).toList();
    return AppScaffold(
      title: context.tr('feature.profile_family'),
      body: ListView(
        key: const Key('family_list'),
        children: [
          InfoLine(context.tr('family.ownership')),
          for (final f in families) _FamilyCard(family: f, repo: repo, busy: _busy, run: _run),
          if (families.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
              child: Text(context.tr('family.empty')),
            ),
          AppButton(
            key: const Key('family_create'),
            label: context.tr('family.create'),
            icon: Icons.group_add_outlined,
            loading: _busy,
            onPressed: () => _run(() => repo.create('family'), ok: 'family.created'),
          ),
          SectionHeader(context.tr('family.join.title')),
          AppTextField(
            fieldKey: const Key('family_join_field'),
            controller: _join,
            label: context.tr('family.join.field'),
            hint: context.tr('family.join.hint'),
          ),
          const SizedBox(height: AppSpacing.s),
          AppButton(
            key: const Key('family_join'),
            label: context.tr('family.join.action'),
            kind: AppButtonKind.secondary,
            loading: _busy,
            onPressed: () {
              if (FamilyRepository.tokenFrom(_join.text) == null) {
                showAppSnack(context, context.tr('cloud.error.invitation_invalid'));
                return;
              }
              _run(() => repo.accept(_join.text), ok: 'family.joined');
            },
          ),
          const SizedBox(height: AppSpacing.m),
          InfoLine(context.tr('family.children')),
          InfoLine(context.tr('family.no_contacts')),
          const SizedBox(height: AppSpacing.l),
        ],
      ),
    );
  }
}

class _FamilyCard extends StatelessWidget {
  const _FamilyCard({required this.family, required this.repo, required this.busy, required this.run});
  final FamilyInfo family;
  final FamilyRepository repo;
  final bool busy;
  final Future<void> Function(Future<void> Function() f, {String? ok}) run;

  String _name(BuildContext context, String uid) => uid == repo.uid
      ? context.tr('family.you')
      : (repo.memberLabel(uid) ?? context.tr('family.member_anon', {'id': shortUid(uid)}));

  Future<void> _invite(BuildContext context, String role) async {
    final res = await runCloudAction(context, () => repo.invite(family.id, role: role));
    if (res == null || !context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.tr('family.invite.title')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(ctx.tr('family.invite.body')),
            const SizedBox(height: AppSpacing.s),
            SelectableText(res.link, key: const Key('family_invite_link')),
            if (res.expiresAt != null)
              Text(ctx.tr('family.invite.expires', {'time': formatWhen(ctx, res.expiresAt!)})),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => run(() => repo.revokeInvite(res.inviteId), ok: 'family.invite.revoked')
                .then((_) => ctx.mounted ? Navigator.of(ctx).pop() : null),
            child: Text(ctx.tr('family.invite.revoke')),
          ),
          TextButton(
            onPressed: () => Clipboard.setData(ClipboardData(text: res.link)),
            child: Text(ctx.tr('family.invite.copy')),
          ),
          FilledButton(
            onPressed: () => SharePlus.instance.share(
                ShareParams(text: ctx.tr('family.invite.share_text', {'link': res.link}))),
            child: Text(ctx.tr('family.invite.share')),
          ),
        ],
      ),
    );
  }

  Future<void> _label(BuildContext context, String uid) async {
    final c = TextEditingController(text: repo.memberLabel(uid) ?? '');
    final v = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.tr('family.label.title')),
        content: TextField(controller: c, maxLength: 40),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(ctx.tr('common.cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, c.text), child: Text(ctx.tr('common.save'))),
        ],
      ),
    );
    c.dispose();
    if (v != null) await run(() => repo.setMemberLabel(uid, v));
  }

  @override
  Widget build(BuildContext context) {
    final me = family.roleOf(repo.uid);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s),
      child: AppCard(
        key: Key('family_${family.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('family.card.title', {'n': family.members.length}),
                style: Theme.of(context).textTheme.titleMedium),
            Text(context.tr('family.my_role', {'role': context.tr('family.role.${me ?? 'viewer'}')})),
            for (final e in family.members.entries)
              ListTile(
                key: Key('family_member_${e.key}'),
                contentPadding: EdgeInsets.zero,
                title: Text(_name(context, e.key)),
                subtitle: Text(context.tr('family.role.${e.value}')),
                trailing: e.key == repo.uid
                    ? null
                    : PopupMenuButton<String>(
                        onSelected: (a) async {
                          switch (a) {
                            case 'label':
                              await _label(context, e.key);
                            case 'remove':
                              if (await confirmDialog(context,
                                  title: context.tr('family.remove.title'),
                                  message: context.tr('family.remove.body'),
                                  confirmLabel: context.tr('family.remove.action'),
                                  destructive: true)) {
                                await run(() => repo.remove(family.id, e.key), ok: 'family.removed');
                              }
                            case 'transfer':
                              if (await confirmDialog(context,
                                  title: context.tr('family.transfer.title'),
                                  message: context.tr('family.transfer.body'),
                                  confirmLabel: context.tr('family.transfer.action'))) {
                                await run(() => repo.transfer(family.id, e.key));
                              }
                          }
                        },
                        itemBuilder: (ctx) => [
                          PopupMenuItem(value: 'label', child: Text(ctx.tr('family.label.title'))),
                          if (canRemoveMember(me, e.value))
                            PopupMenuItem(value: 'remove', child: Text(ctx.tr('family.remove.action'))),
                          if (me == 'owner')
                            PopupMenuItem(value: 'transfer', child: Text(ctx.tr('family.transfer.action'))),
                        ],
                      ),
              ),
            Wrap(
              spacing: AppSpacing.s,
              runSpacing: AppSpacing.s,
              children: [
                if (canInviteRole(me, 'member', family.kind))
                  AppButton(
                    key: Key('family_invite_${family.id}'),
                    label: context.tr('family.invite.action'),
                    icon: Icons.link_rounded,
                    onPressed: busy ? null : () => _invite(context, 'member'),
                  ),
                if (canInviteRole(me, 'viewer', family.kind))
                  AppButton(
                    label: context.tr('family.invite.viewer'),
                    kind: AppButtonKind.secondary,
                    onPressed: busy ? null : () => _invite(context, 'viewer'),
                  ),
                AppButton(
                  key: Key('family_leave_${family.id}'),
                  label: context.tr('family.leave'),
                  kind: AppButtonKind.text,
                  onPressed: busy
                      ? null
                      : () async {
                          if (await confirmDialog(context,
                              title: context.tr('family.leave'),
                              message: context.tr(me == 'owner' && family.members.length == 1
                                  ? 'family.leave.delete_body'
                                  : 'family.leave.body'),
                              confirmLabel: context.tr('family.leave'),
                              destructive: true)) {
                            await run(() => repo.leave(family.id), ok: 'family.left');
                          }
                        },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

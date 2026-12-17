import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/app_providers.dart';
import '../../../core/auth/auth_service.dart';
import '../../../core/config/env.dart';
import '../../ai_billing/presentation/ai_widgets.dart' show NoteCard;
import '../../../core/design_system/brand.dart';
import '../../../core/design_system/coming_soon_screen.dart';
import '../../../core/design_system/components.dart';
import '../../../core/flags/feature_registry.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/notifications/local_notifications.dart';
import '../../../core/persistence/device_prefs.dart';
import '../../../core/util/ids_and_dates.dart';
import '../../auth/presentation/auth_flow.dart';
import '../data/local_data_service.dart';
import '../data/notification_prefs_repository.dart';
import '../data/user_prefs_repository.dart';
import 'style_widgets.dart';

/// Kayıttan gelen özellik satırı (rota ve etiket tek kaynaktan).
class FeatureTile extends ConsumerWidget {
  const FeatureTile(this.featureId, {super.key});
  final String featureId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reg = ref.watch(featureRegistryProvider);
    final d = reg.byId(featureId);
    final soon = !reg.isAvailable(featureId);
    final label = context.tr(d.labelKey);
    final avail = reg.availabilityOf(featureId);
    return Semantics(
      button: true,
      label: soon ? '$label, ${availabilityBadgeText(context, avail)}' : label,
      excludeSemantics: true,
      child: ListTile(
        key: Key('tile_$featureId'),
        minTileHeight: 56,
        leading: switch (BrandPhotos.byFeature[featureId]) {
          final photo? when !soon =>
            BrandThumb(photo, size: 40, radius: AppRadius.sm),
          _ => Icon(AppIcon.of(d.iconToken)),
        },
        title: Text(label),
        trailing: soon
            ? ComingSoonBadge(availability: avail)
            : const Icon(Icons.chevron_right_rounded),
        onTap: () {
          if (d.tab == AppTab.profile && d.inShell) {
            context.push(d.route);
          } else {
            context.go(d.route);
          }
        },
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.titleKey, this.ids);
  final String titleKey;
  final List<String> ids;
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(context.tr(titleKey)),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(children: [for (final id in ids) FeatureTile(id)]),
          ),
        ],
      );
}

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    return AppScaffold(
      title: context.tr('tab.profile'),
      showBack: false,
      body: ListView(
        key: const Key('profile_list'),
        padding: const EdgeInsets.only(top: AppSpacing.s, bottom: AppSpacing.xl),
        children: [
          const BrandPhoto(BrandPhotos.profile,
              aspectRatio: 2.6, maxHeightFactor: 0.2),
          const SizedBox(height: AppSpacing.s),
          _AccountHeader(session: session),
          const _Section('profile.section.account', ['profile_account']),
          const _Section('profile.section.style', [
            'profile_style_basic',
            'profile_style_advanced',
            'profile_color_analysis',
            'profile_sizes',
          ]),
          const _Section('profile.section.family', ['profile_family']),
          const _Section('profile.section.analysis',
              ['profile_stats_basic', 'profile_stats_advanced']),
          const _Section('profile.section.premium', ['profile_premium']),
          const _Section('profile.section.settings',
              ['profile_settings', 'profile_appearance', 'profile_sync']),
          const _Section('profile.section.privacy',
              ['profile_privacy', 'profile_permissions']),
          const _Section('profile.section.support', ['profile_support']),
          if (!session.isGuest) ...[
            const SizedBox(height: AppSpacing.l),
            AppButton(
              key: const Key('profile_sign_out'),
              kind: AppButtonKind.secondary,
              icon: Icons.logout_rounded,
              label: context.tr('account.sign_out'),
              onPressed: () => signOutFlow(context, ref),
            ),
          ],
        ],
      ),
    );
  }
}

class _AccountHeader extends ConsumerWidget {
  const _AccountHeader({required this.session});
  final Session session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authServiceProvider);
    final pal = AppTokens.of(context).palette;
    final t = Theme.of(context).textTheme;
    final u = session.user;
    return AppCard(
      key: const Key('profile_header'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: pal.primaryContainer,
                foregroundColor: pal.onPrimaryContainer,
                child: const Icon(Icons.person_outline_rounded),
              ),
              const SizedBox(width: AppSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      u == null
                          ? context.tr('profile.guest')
                          : (u.displayName?.isNotEmpty ?? false)
                              ? u.displayName!
                              : (u.email ?? ''),
                      style: t.titleMedium,
                    ),
                    Text(
                      u == null
                          ? context.tr('profile.guest_note')
                          : u.needsVerification
                              ? context.tr('profile.not_verified')
                              : context.tr('profile.signed_in'),
                      style: t.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (u != null && u.needsVerification) ...[
            const SizedBox(height: AppSpacing.s),
            AppButton(
              key: const Key('profile_verify'),
              kind: AppButtonKind.secondary,
              label: context.tr('feature.auth_verify'),
              onPressed: () => context.push('/auth/verify'),
            ),
          ],
          if (u == null) ...[
            const SizedBox(height: AppSpacing.m),
            if (auth.isConfigured)
              Wrap(
                spacing: AppSpacing.s,
                runSpacing: AppSpacing.s,
                children: [
                  AppButton(
                    key: const Key('profile_sign_in'),
                    label: context.tr('feature.auth_sign_in'),
                    onPressed: () => context.push('/auth/sign-in'),
                  ),
                  AppButton(
                    key: const Key('profile_sign_up'),
                    kind: AppButtonKind.secondary,
                    label: context.tr('feature.auth_sign_up'),
                    onPressed: () => context.push('/auth/sign-up'),
                  ),
                ],
              )
            else
              Text(context.tr('auth.error.notConfigured'), style: t.bodySmall),
          ],
        ],
      ),
    );
  }
}

// ───────────────────────── Ayarlar ─────────────────────────

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appSettingsProvider);
    final n = ref.read(appSettingsProvider.notifier);
    final reminder = ref.watch(reminderPrefProvider).value ?? ReminderPref.defaults;
    final prefs = ref.watch(stylePrefsProvider).value ?? const StylePrefs();
    return AppScaffold(
      title: context.tr('feature.profile_settings'),
      body: ListView(
        key: const Key('settings_list'),
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: [
          SectionHeader(context.tr('settings.language')),
          for (final code in [systemLanguageCode, ...supportedLanguageCodes])
            ChoiceTile<String>(
              key: Key('settings_lang_$code'),
              value: code,
              group: s.languagePref,
              label: code == systemLanguageCode
                  ? context.tr('settings.language.system')
                  : languageNativeNames[code]!,
              onSelected: n.setLanguage,
            ),
          SectionHeader(context.tr('settings.theme')),
          for (final m in const [ThemeMode.system, ThemeMode.light, ThemeMode.dark])
            ChoiceTile<ThemeMode>(
              key: Key('settings_theme_${m.name}'),
              value: m,
              group: s.themeMode,
              label: context.tr('settings.theme.${m.name}'),
              onSelected: n.setThemeMode,
            ),
          const SizedBox(height: AppSpacing.s),
          AppCard(padding: EdgeInsets.zero, child: const FeatureTile('profile_appearance')),
          SwitchListTile(
            key: const Key('settings_reduced_motion'),
            contentPadding: EdgeInsets.zero,
            title: Text(context.tr('settings.reduced_motion')),
            subtitle: Text(context.tr('settings.reduced_motion.desc')),
            value: s.reducedMotion,
            onChanged: n.setReducedMotion,
          ),
          SectionHeader(context.tr('settings.reminders')),
          SwitchListTile(
            key: const Key('settings_reminder'),
            contentPadding: EdgeInsets.zero,
            title: Text(context.tr('settings.reminder.enable')),
            subtitle: Text(context.tr('settings.reminder.desc')),
            value: reminder.enabled,
            onChanged: (v) async {
              final repo = ref.read(notificationPrefsRepositoryProvider);
              if (v) {
                final notif = ref.read(localNotificationsProvider);
                final ok = await notif.isPermitted() || await notif.requestPermission();
                if (!ok) {
                  if (context.mounted) {
                    showAppSnack(context, context.tr('settings.reminder.denied'));
                  }
                  return;
                }
              }
              await repo.save(ReminderPref(enabled: v, minuteOfDay: reminder.minuteOfDay));
            },
          ),
          ListTile(
            key: const Key('settings_reminder_time'),
            contentPadding: EdgeInsets.zero,
            minTileHeight: AppSizes.minTouchTarget,
            enabled: reminder.enabled,
            title: Text(context.tr('settings.reminder.time')),
            trailing: Text(TimeOfDay(
                    hour: reminder.minuteOfDay ~/ 60,
                    minute: reminder.minuteOfDay % 60)
                .format(context)),
            onTap: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: TimeOfDay(
                    hour: reminder.minuteOfDay ~/ 60,
                    minute: reminder.minuteOfDay % 60),
              );
              if (picked == null) return;
              await ref.read(notificationPrefsRepositoryProvider).save(ReminderPref(
                  enabled: reminder.enabled,
                  minuteOfDay: picked.hour * 60 + picked.minute));
            },
          ),
          SectionHeader(context.tr('settings.currency')),
          DropdownButtonFormField<String>(
            key: const Key('settings_currency'),
            initialValue: prefs.currency,
            isExpanded: true,
            decoration: InputDecoration(labelText: context.tr('settings.currency.default')),
            items: [
              for (final c in {...supportedCurrencies, prefs.currency})
                DropdownMenuItem(value: c, child: Text(c)),
            ],
            onChanged: (v) async {
              if (v == null) return;
              final repo = ref.read(userPrefsRepositoryProvider);
              await repo.save((await repo.get()).copyWith(currency: v));
            },
          ),
        ],
      ),
    );
  }
}

class AppearanceScreen extends ConsumerWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appSettingsProvider);
    final n = ref.read(appSettingsProvider.notifier);
    final pal = AppTokens.of(context).palette;
    return AppScaffold(
      title: context.tr('feature.profile_appearance'),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: [
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.m),
            child: Text(context.tr('settings.look.note')),
          ),
          SectionHeader(context.tr('settings.look')),
          for (final l in LookProfile.values)
            ChoiceTile<LookProfile>(
              key: Key('look_${l.name}'),
              value: l,
              group: s.look,
              label: context.tr('settings.look.${l.name}'),
              onSelected: n.setLook,
            ),
          SectionHeader(context.tr('settings.density')),
          for (final d in LookDensity.values)
            ChoiceTile<LookDensity>(
              key: Key('density_${d.name}'),
              value: d,
              group: s.density,
              label: context.tr('settings.density.${d.name}'),
              subtitle: context.tr('settings.density.${d.name}.desc'),
              onSelected: n.setDensity,
            ),
          SectionHeader(context.tr('settings.preview')),
          AppCard(
            key: const Key('appearance_preview'),
            color: pal.background,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FeatureCard(
                  icon: AppIcon.of('smart'),
                  label: context.tr('feature.outfits_suggest_basic'),
                  description: context.tr('feature.outfits_suggest_basic.desc'),
                  onTap: () {},
                ),
                const SizedBox(height: AppSpacing.s),
                Wrap(spacing: AppSpacing.s, children: [
                  FilterChip(
                      label: Text(context.tr('cat.tops')),
                      selected: true,
                      onSelected: (_) {}),
                  FilterChip(
                      label: Text(context.tr('cat.shoes')),
                      selected: false,
                      onSelected: (_) {}),
                ]),
                const SizedBox(height: AppSpacing.s),
                AppButton(label: context.tr('common.save'), onPressed: () {}),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── Stil profili ─────────────────────────

class StyleBasicScreen extends ConsumerStatefulWidget {
  const StyleBasicScreen({super.key});
  @override
  ConsumerState<StyleBasicScreen> createState() => _StyleBasicScreenState();
}

class _StyleBasicScreenState extends ConsumerState<StyleBasicScreen> {
  StylePrefs? _p;
  final _top = TextEditingController();
  final _bottom = TextEditingController();
  final _shoe = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    ref.read(userPrefsRepositoryProvider).get().then((p) {
      if (!mounted) return;
      _top.text = p.topSize ?? '';
      _bottom.text = p.bottomSize ?? '';
      _shoe.text = p.shoeSize ?? '';
      setState(() => _p = p);
    });
  }

  @override
  void dispose() {
    _top.dispose();
    _bottom.dispose();
    _shoe.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await ref.read(userPrefsRepositoryProvider).save(_p!.copyWith(
        topSize: _top.text, bottomSize: _bottom.text, shoeSize: _shoe.text));
    await ref.read(appSettingsProvider.notifier).setGenderPref(_p!.genderPref);
    if (!mounted) return;
    setState(() => _saving = false);
    showAppSnack(context, context.tr('common.saved'));
  }

  @override
  Widget build(BuildContext context) {
    final p = _p;
    return AppScaffold(
      title: context.tr('feature.profile_style_basic'),
      body: p == null
          ? const LoadingState()
          : ListView(
              padding: const EdgeInsets.only(bottom: AppSpacing.xl),
              children: [
                SectionHeader(context.tr('onb.style.gender')),
                Text(context.tr('onb.style.gender_note'),
                    style: Theme.of(context).textTheme.bodySmall),
                for (final g in const ['female', 'male', 'neutral', null])
                  ChoiceTile<String?>(
                    value: g,
                    group: p.genderPref,
                    label: context.tr('onb.gender.${g ?? 'none'}'),
                    onSelected: (v) => setState(() =>
                        _p = p.copyWith(genderPref: v, clearGender: v == null)),
                  ),
                SectionHeader(context.tr('profile.sizes')),
                AppTextField(label: context.tr('profile.size.top'), hint: context.tr('profile.size.top.hint'), helper: context.tr('profile.size.top.help'), controller: _top),
                AppTextField(label: context.tr('profile.size.bottom'), hint: context.tr('profile.size.bottom.hint'), helper: context.tr('profile.size.bottom.help'), controller: _bottom),
                AppTextField(label: context.tr('profile.size.shoe'), hint: context.tr('profile.size.shoe.hint'), helper: context.tr('profile.size.shoe.help'), controller: _shoe),
                SectionHeader(context.tr('profile.style_tags')),
                StyleTagWrap(
                    selected: p.styleTags,
                    onChanged: (v) => setState(() => _p = p.copyWith(styleTags: v))),
                SectionHeader(context.tr('profile.favorite_colors')),
                ColorChoiceWrap(
                    selected: p.favoriteColors,
                    onChanged: (v) =>
                        setState(() => _p = p.copyWith(favoriteColors: v))),
                const SizedBox(height: AppSpacing.l),
                AppButton(
                  key: const Key('style_basic_save'),
                  expand: true,
                  loading: _saving,
                  label: context.tr('common.save'),
                  onPressed: _save,
                ),
              ],
            ),
    );
  }
}

// ───────────────────────── Gizlilik ─────────────────────────

class PrivacyScreen extends ConsumerStatefulWidget {
  const PrivacyScreen({super.key});
  @override
  ConsumerState<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends ConsumerState<PrivacyScreen> {
  bool _includePhotos = false;
  bool _busy = false;

  Future<void> _export() async {
    setState(() => _busy = true);
    try {
      final svc = ref.read(localDataServiceProvider);
      final owner = ref.read(ownerIdProvider);
      final file = await svc.writeExportFile(owner);
      final files = [XFile(file.path)];
      if (_includePhotos) {
        files.addAll((await svc.photoFiles(owner)).map((f) => XFile(f.path)));
      }
      if (!mounted) return;
      showAppSnack(context, context.tr('privacy.export.ready'));
      await SharePlus.instance.share(ShareParams(
        files: files,
        subject: context.tr('privacy.export.subject'),
      ));
    } catch (_) {
      if (mounted) showAppSnack(context, context.tr('privacy.export.failed'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deleteLocal() async {
    final ok = await confirmDialog(context,
        title: context.tr('privacy.delete_local'),
        message: context.tr('privacy.delete_local.confirm'),
        confirmLabel: context.tr('common.delete'),
        destructive: true);
    if (!ok) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(localDataServiceProvider)
          .deleteLocalData(ref.read(ownerIdProvider));
      if (mounted) showAppSnack(context, context.tr('privacy.delete_local.done'));
    } catch (_) {
      if (mounted) showAppSnack(context, context.tr('state.error.message'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final sections = [
      ('privacy.where.title', 'privacy.where.body'),
      ('privacy.photos.title', 'privacy.photos.body'),
      ('privacy.ai.title', 'privacy.ai.body'),
      ('privacy.account.title', 'privacy.account.body'),
      ('privacy.rights.title', 'privacy.rights.body'),
    ];
    return AppScaffold(
      title: context.tr('feature.profile_privacy'),
      body: ListView(
        key: const Key('privacy_list'),
        padding: const EdgeInsets.only(top: AppSpacing.m, bottom: AppSpacing.xl),
        children: [
          for (final s in sections) ...[
            Semantics(header: true, child: Text(context.tr(s.$1), style: t.titleMedium)),
            const SizedBox(height: AppSpacing.xs),
            Text(context.tr(s.$2)),
            const SizedBox(height: AppSpacing.m),
          ],
          if (Env.privacyUrl.isNotEmpty)
            AppButton(
              kind: AppButtonKind.text,
              icon: Icons.open_in_new_rounded,
              label: context.tr('privacy.full_policy'),
              onPressed: () => launchUrl(Uri.parse(Env.privacyUrl)),
            ),
          SectionHeader(context.tr('privacy.export')),
          Text(context.tr('privacy.export.body')),
          CheckboxListTile(
            key: const Key('privacy_include_photos'),
            contentPadding: EdgeInsets.zero,
            value: _includePhotos,
            onChanged: (v) => setState(() => _includePhotos = v ?? false),
            title: Text(context.tr('privacy.export.photos')),
          ),
          AppButton(
            key: const Key('privacy_export'),
            kind: AppButtonKind.secondary,
            icon: Icons.ios_share_rounded,
            loading: _busy,
            label: context.tr('privacy.export'),
            onPressed: _export,
          ),
          SectionHeader(context.tr('privacy.delete_local')),
          Text(context.tr('privacy.delete_local.body')),
          const SizedBox(height: AppSpacing.s),
          AppButton(
            key: const Key('privacy_delete_local'),
            kind: AppButtonKind.secondary,
            icon: Icons.delete_outline_rounded,
            loading: _busy,
            label: context.tr('privacy.delete_local'),
            onPressed: _deleteLocal,
          ),
          const SizedBox(height: AppSpacing.s),
          AppCard(padding: EdgeInsets.zero, child: const FeatureTile('profile_account')),
        ],
      ),
    );
  }
}

// ───────────────────────── Hesap ─────────────────────────

class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});
  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  bool _busy = false;
  String? _error;

  Future<void> _run(Future<void> Function() body) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await body();
    } catch (e) {
      if (mounted) setState(() => _error = authErrorMessage(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<String?> _askPassword() => showDialog<String>(
        context: context,
        builder: (ctx) => const _ReauthDialog(),
      );

  Future<void> _delete(AuthUser u) async {
    final ok = await confirmDialog(context,
        title: context.tr('account.delete'),
        message: context.tr('account.delete.confirm'),
        confirmLabel: context.tr('account.delete'),
        destructive: true);
    if (!ok || !mounted) return;
    final auth = ref.read(authServiceProvider);
    final uid = u.uid;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      try {
        await auth.deleteAccount();
      } on AuthFailure catch (e) {
        if (e.code != AuthErrorCode.requiresRecentLogin) rethrow;
        if (!u.isPasswordUser) {
          throw const AuthFailure(AuthErrorCode.requiresRecentLogin);
        }
        final pw = await _askPassword();
        if (pw == null || pw.isEmpty) return;
        await auth.reauthenticateWithPassword(pw);
        await auth.deleteAccount();
      }
      if (!mounted) return;
      final wipe = await confirmDialog(context,
          title: context.tr('account.deleted'),
          message: context.tr('account.deleted.local_question'),
          confirmLabel: context.tr('common.delete'),
          destructive: true);
      if (wipe) await ref.read(localDataServiceProvider).deleteLocalData(uid);
      if (mounted) {
        showAppSnack(context, context.tr('account.deleted'));
        context.go('/home');
      }
    } catch (e) {
      if (mounted) setState(() => _error = authErrorMessage(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final auth = ref.watch(authServiceProvider);
    final u = session.user;
    final t = Theme.of(context).textTheme;
    final pal = AppTokens.of(context).palette;
    return AppScaffold(
      title: context.tr('feature.profile_account'),
      body: ListView(
        key: const Key('account_list'),
        padding: const EdgeInsets.only(top: AppSpacing.m, bottom: AppSpacing.xl),
        children: [
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.m),
              child: Semantics(
                liveRegion: true,
                child: Text(_error!,
                    key: const Key('account_error'),
                    style: t.bodyMedium?.copyWith(color: pal.error)),
              ),
            ),
          if (u == null) ...[
            Text(context.tr('account.guest.body')),
            const SizedBox(height: AppSpacing.m),
            if (auth.isConfigured) ...[
              AppButton(
                expand: true,
                label: context.tr('feature.auth_sign_in'),
                onPressed: () => context.push('/auth/sign-in'),
              ),
              const SizedBox(height: AppSpacing.s),
              AppButton(
                expand: true,
                kind: AppButtonKind.secondary,
                label: context.tr('feature.auth_sign_up'),
                onPressed: () => context.push('/auth/sign-up'),
              ),
            ] else
              Text(context.tr('auth.error.notConfigured')),
          ] else ...[
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.mail_outline_rounded),
              title: Text(u.email ?? '-'),
              subtitle: Text(context.tr(u.needsVerification
                  ? 'profile.not_verified'
                  : 'account.verified')),
            ),
            if (u.needsVerification)
              AppButton(
                kind: AppButtonKind.secondary,
                label: context.tr('feature.auth_verify'),
                onPressed: () => context.push('/auth/verify'),
              ),
            if (u.isPasswordUser && u.email != null) ...[
              const SizedBox(height: AppSpacing.s),
              AppButton(
                key: const Key('account_reset'),
                kind: AppButtonKind.secondary,
                icon: Icons.key_outlined,
                loading: _busy,
                label: context.tr('account.reset_password'),
                onPressed: () => _run(() async {
                  await auth.sendPasswordReset(u.email!);
                  if (mounted) {
                    showAppSnack(this.context, this.context.tr('auth.reset.sent'));
                  }
                }),
              ),
            ],
            SectionHeader(context.tr('account.sign_out')),
            Text(context.tr('account.sign_out.body')),
            const SizedBox(height: AppSpacing.s),
            AppButton(
              key: const Key('account_sign_out'),
              kind: AppButtonKind.secondary,
              icon: Icons.logout_rounded,
              label: context.tr('account.sign_out'),
              onPressed: () => signOutFlow(context, ref),
            ),
            SectionHeader(context.tr('account.delete')),
            Text(context.tr('account.delete.body')),
            const SizedBox(height: AppSpacing.s),
            AppButton(
              key: const Key('account_delete'),
              kind: AppButtonKind.secondary,
              icon: Icons.person_remove_outlined,
              loading: _busy,
              label: context.tr('account.delete'),
              onPressed: () => _delete(u),
            ),
          ],
        ],
      ),
    );
  }
}

// ───────────────────────── İzinler ─────────────────────────

final notificationPermissionProvider = FutureProvider.autoDispose<bool>(
    (ref) => ref.watch(localNotificationsProvider).isPermitted());

class PermissionsScreen extends ConsumerWidget {
  const PermissionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notif = ref.watch(notificationPermissionProvider);
    final t = Theme.of(context).textTheme;
    Widget item(IconData icon, String title, String body, {Widget? trailing}) =>
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.s),
          child: AppCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon),
                const SizedBox(width: AppSpacing.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.tr(title), style: t.titleSmall),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(context.tr(body)),
                      ?trailing,
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
    return AppScaffold(
      title: context.tr('feature.profile_permissions'),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
        children: [
          const BrandPhoto(BrandPhotos.statePermission,
              aspectRatio: 2.6, maxHeightFactor: 0.18),
          const SizedBox(height: AppSpacing.m),
          Text(context.tr('perm.intro')),
          const SizedBox(height: AppSpacing.m),
          item(Icons.photo_camera_outlined, 'perm.camera', 'perm.camera.body'),
          item(Icons.photo_library_outlined, 'perm.photos', 'perm.photos.body'),
          item(
            Icons.notifications_none_rounded,
            'perm.notifications',
            'perm.notifications.body',
            trailing: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.s),
              child: notif.when(
                loading: () => const LinearProgressIndicator(),
                error: (_, _) => Text(context.tr('common.unknown')),
                data: (granted) => Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.s,
                  runSpacing: AppSpacing.s,
                  children: [
                    Text(
                      context.tr(granted ? 'perm.granted' : 'perm.not_granted'),
                      key: const Key('perm_notif_status'),
                    ),
                    if (!granted)
                      AppButton(
                        key: const Key('perm_notif_request'),
                        kind: AppButtonKind.secondary,
                        label: context.tr('state.permission.allow'),
                        onPressed: () async {
                          await ref.read(localNotificationsProvider).requestPermission();
                          ref.invalidate(notificationPermissionProvider);
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
          item(Icons.location_off_outlined, 'perm.location', 'perm.location.body'),
        ],
      ),
    );
  }
}

// ───────────────────────── Destek ─────────────────────────

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return AppScaffold(
      title: context.tr('feature.profile_support'),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.m),
            child: ClipRRect(
              borderRadius: AppRadius.lgAll,
              child: AspectRatio(
                aspectRatio: BrandAssets.logoAspectRatio,
                child: Image.asset(BrandAssets.logo,
                    key: const Key('support_brand_logo'),
                    fit: BoxFit.contain,
                    semanticLabel: context.tr('app.name')),
              ),
            ),
          ),
          if (Env.supportEmail.isNotEmpty) ...[
            Text(context.tr('support.intro')),
            const SizedBox(height: AppSpacing.m),
          ],
          if (Env.supportEmail.isEmpty)
            NoteCard(
                key: const Key('support_not_configured'),
                text: context.tr('support.not_configured'))
          else
            AppButton(
              key: const Key('support_email'),
              icon: Icons.mail_outline_rounded,
              label: Env.supportEmail,
              onPressed: () async {
                final ok = await launchUrl(Uri(
                  scheme: 'mailto',
                  path: Env.supportEmail,
                  queryParameters: {'subject': context.tr('app.name')},
                ));
                if (!ok && context.mounted) {
                  showAppSnack(context, context.tr('support.no_mail_app'));
                }
              },
            ),
          SectionHeader(context.tr('support.faq')),
          for (var i = 1; i <= 4; i++)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(context.tr('support.faq.q$i')),
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.m),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(context.tr('support.faq.a$i')),
                  ),
                ),
              ],
            ),
          const SizedBox(height: AppSpacing.l),
          Text(
            context.tr('support.version', {'v': 'V$kCurrentProductVersion'}),
            style: t.bodySmall,
          ),
          Text(context.tr('app.company'), style: t.bodySmall),
        ],
      ),
    );
  }
}

/// Yeniden kimlik doğrulama diyaloğu. Denetleyici diyaloğun kendi ömrüne
/// bağlıdır (kapanış animasyonu sırasında atılmış denetleyici kullanılmaz).
class _ReauthDialog extends StatefulWidget {
  const _ReauthDialog();
  @override
  State<_ReauthDialog> createState() => _ReauthDialogState();
}

class _ReauthDialogState extends State<_ReauthDialog> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        key: const Key('reauth_dialog'),
        title: Text(context.tr('account.reauth.title')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(context.tr('account.reauth.body')),
              const SizedBox(height: AppSpacing.m),
              TextField(
                key: const Key('reauth_password'),
                controller: _ctrl,
                obscureText: true,
                autofocus: true,
                decoration:
                    InputDecoration(labelText: context.tr('auth.password')),
                onSubmitted: (v) => Navigator.of(context).pop(v),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(context.tr('common.cancel'))),
          FilledButton(
              key: const Key('reauth_confirm'),
              onPressed: () => Navigator.of(context).pop(_ctrl.text),
              child: Text(context.tr('common.continue'))),
        ],
      );
}

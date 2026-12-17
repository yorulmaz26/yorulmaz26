import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_providers.dart';
import '../../../core/auth/auth_service.dart';
import '../../../core/design_system/brand.dart';
import '../../../core/design_system/components.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/persistence/device_prefs.dart';
import 'auth_flow.dart';

/// Hesap ekranları için ortak çerçeve.
class _AuthScaffold extends StatelessWidget {
  const _AuthScaffold(
      {required this.title, required this.children, this.photo, this.photoAspect = 16 / 9, super.key});
  final String title;
  final List<Widget> children;
  final String? photo;
  final double photoAspect;

  @override
  Widget build(BuildContext context) {
    final canPop = GoRouter.of(context).canPop();
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: canPop
            ? null
            : IconButton(
                tooltip: context.tr('common.back'),
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => context.go('/home'),
              ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.m),
              children: [
                if (photo != null) ...[
                  BrandPhoto(photo!, aspectRatio: photoAspect, maxHeightFactor: 0.22),
                  const SizedBox(height: AppSpacing.m),
                ],
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner(this.message);
  final String message;
  @override
  Widget build(BuildContext context) {
    final p = AppTokens.of(context).palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.m),
      child: Semantics(
        liveRegion: true,
        child: Container(
          key: const Key('auth_error'),
          padding: const EdgeInsets.all(AppSpacing.m),
          decoration: BoxDecoration(
            color: p.error.withValues(alpha: 0.08),
            borderRadius: AppRadius.smAll,
            border: Border.all(color: p.error),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.error_outline_rounded, color: p.error),
              const SizedBox(width: AppSpacing.s),
              Expanded(child: Text(message)),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner(this.message, {super.key});
  final String message;
  @override
  Widget build(BuildContext context) {
    final p = AppTokens.of(context).palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.m),
      child: Semantics(
        liveRegion: true,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.m),
          decoration: BoxDecoration(
            color: p.surfaceVariant,
            borderRadius: AppRadius.smAll,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline_rounded, color: p.textSecondary),
              const SizedBox(width: AppSpacing.s),
              Expanded(child: Text(message)),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoogleButton extends ConsumerWidget {
  const _GoogleButton({required this.onError, required this.busy, required this.setBusy});
  final ValueChanged<Object> onError;
  final bool busy;
  final ValueChanged<bool> setBusy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authServiceProvider);
    if (!auth.googleAvailable) return const SizedBox.shrink();
    return Column(
      children: [
        Row(children: [
          const Expanded(child: Divider()),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
            child: Text(context.tr('auth.or')),
          ),
          const Expanded(child: Divider()),
        ]),
        const SizedBox(height: AppSpacing.m),
        AppButton(
          key: const Key('google_sign_in'),
          expand: true,
          kind: AppButtonKind.secondary,
          icon: Icons.account_circle_outlined,
          label: context.tr('auth.google'),
          onPressed: busy
              ? null
              : () async {
                  setBusy(true);
                  try {
                    final u = await auth.signInWithGoogle();
                    if (context.mounted) await afterAuthSuccess(context, ref, u);
                  } catch (e) {
                    // İptal sessizce geçilir; diğer hatalar gösterilir.
                    if (!(e is AuthFailure && e.code == AuthErrorCode.cancelled)) {
                      onError(e);
                    }
                  } finally {
                    if (context.mounted) setBusy(false);
                  }
                },
        ),
      ],
    );
  }
}

class _NotConfigured extends StatelessWidget {
  const _NotConfigured();
  @override
  Widget build(BuildContext context) => Column(
        children: [
          _InfoBanner(context.tr('auth.error.notConfigured'),
              key: const Key('auth_not_configured')),
          AppButton(
            expand: true,
            label: context.tr('onb.auth.guest'),
            onPressed: () => context.go('/home'),
          ),
        ],
      );
}

// ───────────────────────── Giriş ─────────────────────────

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});
  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pw = TextEditingController();
  bool _busy = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _pw.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final u = await ref
          .read(authServiceProvider)
          .signInWithEmail(_email.text.trim(), _pw.text);
      if (mounted) await afterAuthSuccess(context, ref, u);
    } catch (e) {
      if (mounted) setState(() => _error = authErrorMessage(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authServiceProvider);
    return _AuthScaffold(
      key: const Key('sign_in_screen'),
      photo: BrandPhotos.authSignIn,
      title: context.tr('feature.auth_sign_in'),
      children: [
        if (!auth.isConfigured)
          const _NotConfigured()
        else
          Form(
            key: _form,
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_error != null) _ErrorBanner(_error!),
                  AppTextField(
                    fieldKey: const Key('sign_in_email'),
                    label: context.tr('auth.email'),
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    textInputAction: TextInputAction.next,
                    prefixIcon: Icons.mail_outline_rounded,
                    validator: (v) => AuthValidators.isEmail(v ?? '')
                        ? null
                        : context.tr('auth.error.invalidEmail'),
                  ),
                  AppTextField(
                    fieldKey: const Key('sign_in_password'),
                    label: context.tr('auth.password'),
                    controller: _pw,
                    obscure: _obscure,
                    autofillHints: const [AutofillHints.password],
                    prefixIcon: Icons.lock_outline_rounded,
                    suffix: IconButton(
                      tooltip: context.tr(_obscure ? 'auth.show_password' : 'auth.hide_password'),
                      icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                    validator: (v) => (v ?? '').isEmpty
                        ? context.tr('common.required')
                        : null,
                  ),
                  AppButton(
                    key: const Key('sign_in_submit'),
                    expand: true,
                    loading: _busy,
                    label: context.tr('feature.auth_sign_in'),
                    onPressed: _submit,
                  ),
                  const SizedBox(height: AppSpacing.s),
                  AppButton(
                    key: const Key('to_reset'),
                    kind: AppButtonKind.text,
                    label: context.tr('auth.forgot'),
                    onPressed: () => context.push(Uri(
                        path: '/auth/reset',
                        queryParameters: _email.text.trim().isEmpty
                            ? null
                            : {'email': _email.text.trim()}).toString()),
                  ),
                  const SizedBox(height: AppSpacing.m),
                  _GoogleButton(
                    busy: _busy,
                    setBusy: (b) => setState(() => _busy = b),
                    onError: (e) =>
                        setState(() => _error = authErrorMessage(context, e)),
                  ),
                  const SizedBox(height: AppSpacing.m),
                  AppButton(
                    key: const Key('to_sign_up'),
                    kind: AppButtonKind.text,
                    label: context.tr('auth.no_account'),
                    onPressed: () => context.pushReplacement('/auth/sign-up'),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

// ───────────────────────── Kayıt ─────────────────────────

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});
  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pw = TextEditingController();
  final _pw2 = TextEditingController();
  bool _busy = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    for (final c in [_name, _email, _pw, _pw2]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final u = await ref.read(authServiceProvider).signUpWithEmail(
          _email.text.trim(), _pw.text,
          displayName: _name.text.trim());
      if (mounted) await afterAuthSuccess(context, ref, u);
    } catch (e) {
      if (mounted) setState(() => _error = authErrorMessage(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authServiceProvider);
    return _AuthScaffold(
      key: const Key('sign_up_screen'),
      photo: BrandPhotos.authSignUp,
      title: context.tr('feature.auth_sign_up'),
      children: [
        if (!auth.isConfigured)
          const _NotConfigured()
        else
          Form(
            key: _form,
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_error != null) _ErrorBanner(_error!),
                  AppTextField(
                    fieldKey: const Key('sign_up_name'),
                    label: '${context.tr('auth.name')} (${context.tr('common.optional')})',
                    controller: _name,
                    autofillHints: const [AutofillHints.name],
                    textInputAction: TextInputAction.next,
                  ),
                  AppTextField(
                    fieldKey: const Key('sign_up_email'),
                    label: context.tr('auth.email'),
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    textInputAction: TextInputAction.next,
                    validator: (v) => AuthValidators.isEmail(v ?? '')
                        ? null
                        : context.tr('auth.error.invalidEmail'),
                  ),
                  AppTextField(
                    fieldKey: const Key('sign_up_password'),
                    label: context.tr('auth.password'),
                    helper: context.tr('auth.password_rule'),
                    controller: _pw,
                    obscure: _obscure,
                    autofillHints: const [AutofillHints.newPassword],
                    suffix: IconButton(
                      tooltip: context.tr(_obscure ? 'auth.show_password' : 'auth.hide_password'),
                      icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                    validator: (v) => AuthValidators.isStrongPassword(v ?? '')
                        ? null
                        : context.tr('auth.error.weakPassword'),
                  ),
                  AppTextField(
                    fieldKey: const Key('sign_up_password2'),
                    label: context.tr('auth.password_confirm'),
                    controller: _pw2,
                    obscure: _obscure,
                    validator: (v) => v == _pw.text
                        ? null
                        : context.tr('auth.password_mismatch'),
                  ),
                  Text(context.tr('auth.sign_up.privacy_note'),
                      style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: AppSpacing.m),
                  AppButton(
                    key: const Key('sign_up_submit'),
                    expand: true,
                    loading: _busy,
                    label: context.tr('feature.auth_sign_up'),
                    onPressed: _submit,
                  ),
                  const SizedBox(height: AppSpacing.m),
                  _GoogleButton(
                    busy: _busy,
                    setBusy: (b) => setState(() => _busy = b),
                    onError: (e) =>
                        setState(() => _error = authErrorMessage(context, e)),
                  ),
                  const SizedBox(height: AppSpacing.m),
                  AppButton(
                    key: const Key('to_sign_in'),
                    kind: AppButtonKind.text,
                    label: context.tr('auth.have_account'),
                    onPressed: () => context.pushReplacement('/auth/sign-in'),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

// ───────────────────────── E-posta doğrulama ─────────────────────────

class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key});
  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  static const cooldownSeconds = 60;
  int _cooldown = 0;
  Timer? _timer;
  bool _busy = false;
  String? _error;
  String? _info;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startCooldown() {
    _timer?.cancel();
    setState(() => _cooldown = cooldownSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => _cooldown--);
      if (_cooldown <= 0) t.cancel();
    });
  }

  Future<void> _resend() async {
    setState(() => _error = null);
    try {
      await ref.read(authServiceProvider).sendEmailVerification();
      if (!mounted) return;
      setState(() => _info = context.tr('auth.verify.sent'));
      _startCooldown();
    } catch (e) {
      if (mounted) setState(() => _error = authErrorMessage(context, e));
    }
  }

  Future<void> _check() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final u = await ref.read(authServiceProvider).reloadUser();
      if (!mounted) return;
      if (u != null && !u.needsVerification) {
        showAppSnack(context, context.tr('auth.verify.ok'));
        final done = ref.read(appSettingsProvider).stylePrefsDone;
        context.go(done ? '/profile' : '/home');
      } else {
        setState(() => _error = context.tr('auth.error.notVerified'));
      }
    } catch (e) {
      if (mounted) setState(() => _error = authErrorMessage(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(sessionProvider).user;
    final t = Theme.of(context).textTheme;
    return _AuthScaffold(
      key: const Key('verify_screen'),
      photo: BrandPhotos.authVerify,
      photoAspect: 1,
      title: context.tr('feature.auth_verify'),
      children: [
        Text(
          context.tr('auth.verify.body', {'email': user?.email ?? ''}),
          style: t.bodyLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.l),
        if (_error != null) _ErrorBanner(_error!),
        if (_info != null) _InfoBanner(_info!),
        AppButton(
          key: const Key('verify_check'),
          expand: true,
          loading: _busy,
          label: context.tr('auth.verify.check'),
          onPressed: user == null ? null : _check,
        ),
        const SizedBox(height: AppSpacing.s),
        AppButton(
          key: const Key('verify_resend'),
          expand: true,
          kind: AppButtonKind.secondary,
          label: _cooldown > 0
              ? context.tr('auth.verify.resend_wait', {'s': _cooldown})
              : context.tr('auth.verify.resend'),
          onPressed: (_cooldown > 0 || user == null) ? null : _resend,
        ),
        const SizedBox(height: AppSpacing.s),
        AppButton(
          key: const Key('verify_later'),
          kind: AppButtonKind.text,
          label: context.tr('auth.verify.later'),
          onPressed: () {
            final done = ref.read(appSettingsProvider).stylePrefsDone;
            context.go(done ? '/profile' : '/home');
          },
        ),
        Text(context.tr('auth.verify.later_note'),
            style: t.bodySmall, textAlign: TextAlign.center),
      ],
    );
  }
}

// ───────────────────────── Parola sıfırlama ─────────────────────────

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key, this.email});
  final String? email;
  @override
  ConsumerState<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.email ?? '');
  bool _busy = false;
  bool _sent = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authServiceProvider).sendPasswordReset(_email.text.trim());
      if (mounted) setState(() => _sent = true);
    } on AuthFailure catch (e) {
      // Hesabın var olup olmadığı açığa çıkarılmaz.
      if (e.code == AuthErrorCode.userNotFound) {
        if (mounted) setState(() => _sent = true);
      } else if (mounted) {
        setState(() => _error = authErrorMessage(context, e));
      }
    } catch (e) {
      if (mounted) setState(() => _error = authErrorMessage(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authServiceProvider);
    return _AuthScaffold(
      key: const Key('reset_screen'),
      photo: BrandPhotos.authReset,
      photoAspect: 1,
      title: context.tr('feature.auth_reset'),
      children: [
        if (!auth.isConfigured)
          const _NotConfigured()
        else
          Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(context.tr('auth.reset.body')),
                const SizedBox(height: AppSpacing.m),
                if (_error != null) _ErrorBanner(_error!),
                if (_sent)
                  _InfoBanner(context.tr('auth.reset.sent'),
                      key: const Key('reset_sent')),
                AppTextField(
                  fieldKey: const Key('reset_email'),
                  label: context.tr('auth.email'),
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) => AuthValidators.isEmail(v ?? '')
                      ? null
                      : context.tr('auth.error.invalidEmail'),
                ),
                AppButton(
                  key: const Key('reset_submit'),
                  expand: true,
                  loading: _busy,
                  label: context.tr('auth.reset.send'),
                  onPressed: _submit,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

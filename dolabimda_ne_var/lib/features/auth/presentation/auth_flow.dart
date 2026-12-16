import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_providers.dart';
import '../../../core/auth/auth_service.dart';
import '../../../core/design_system/components.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/persistence/device_prefs.dart';
import '../../profile/data/local_data_service.dart';
import '../data/guest_migration_service.dart';

/// Hata → yerelleştirilmiş mesaj.
String authErrorMessage(BuildContext context, Object e) {
  if (e is AuthFailure) return context.tr(e.messageKey);
  return context.tr('auth.error.unknown');
}

/// Başarılı giriş/kayıt sonrası ortak akış: açılış adımını tamamla, misafir
/// verisi varsa aktarımı sor, doğrulama gerekiyorsa doğrulama ekranına git.
Future<void> afterAuthSuccess(
    BuildContext context, WidgetRef ref, AuthUser user) async {
  final settings = ref.read(appSettingsProvider.notifier);
  await settings.setAuthChoiceDone();
  final guestId = ref.read(devicePrefsProvider).guestOwnerId;
  final migration = ref.read(guestMigrationServiceProvider);
  if (guestId != user.uid && await migration.hasGuestData(guestId)) {
    if (!context.mounted) return;
    final transfer = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        key: const Key('migration_dialog'),
        title: Text(ctx.tr('auth.migrate.title')),
        content: Text(ctx.tr('auth.migrate.body')),
        actions: [
          TextButton(
            key: const Key('migration_keep'),
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(ctx.tr('auth.migrate.keep')),
          ),
          FilledButton(
            key: const Key('migration_transfer'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(ctx.tr('auth.migrate.transfer')),
          ),
        ],
      ),
    );
    if (transfer == true) {
      try {
        final r = await migration.migrate(from: guestId, to: user.uid);
        if (context.mounted) {
          showAppSnack(context,
              context.tr('auth.migrate.done', {'count': r.movedGarments}));
        }
      } catch (_) {
        if (context.mounted) showAppSnack(context, context.tr('auth.migrate.failed'));
      }
    }
  }
  if (!context.mounted) return;
  if (user.needsVerification) {
    context.go('/auth/verify');
  } else {
    final done = ref.read(appSettingsProvider).stylePrefsDone;
    context.go(done ? '/profile' : '/home');
  }
}

/// Çıkış: dolabın cihazda hesaba bağlı kaldığını açıklar; isteğe bağlı olarak
/// bu hesabın yerel verisini siler.
Future<bool> signOutFlow(BuildContext context, WidgetRef ref) async {
  var deleteLocal = false;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        key: const Key('sign_out_dialog'),
        title: Text(ctx.tr('account.sign_out')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(ctx.tr('account.sign_out.body')),
              const SizedBox(height: AppSpacing.s),
              CheckboxListTile(
                key: const Key('sign_out_delete_local'),
                contentPadding: EdgeInsets.zero,
                value: deleteLocal,
                onChanged: (v) => setState(() => deleteLocal = v ?? false),
                title: Text(ctx.tr('account.sign_out.delete_local')),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(ctx.tr('common.cancel')),
          ),
          FilledButton(
            key: const Key('sign_out_confirm'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(ctx.tr('account.sign_out')),
          ),
        ],
      ),
    ),
  );
  if (ok != true) return false;
  final ownerId = ref.read(ownerIdProvider);
  if (deleteLocal) {
    await ref.read(localDataServiceProvider).deleteLocalData(ownerId);
  }
  await ref.read(authServiceProvider).signOut();
  if (context.mounted) showAppSnack(context, context.tr('account.signed_out'));
  return true;
}

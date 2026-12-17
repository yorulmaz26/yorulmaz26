import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_providers.dart';
import '../../../core/cloud/cloud_backend.dart';
import '../../../core/design_system/components.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/privacy/consents.dart';
import '../../wardrobe/data/image_services.dart';
import '../../wardrobe/data/wardrobe_repository.dart';
import '../../wardrobe/domain/wardrobe_models.dart';
import '../../wardrobe/presentation/wardrobe_common.dart';
import '../data/ai_services.dart';
import '../domain/ai_models.dart';
import 'ai_widgets.dart';

/// /outfits/try-on — kullanıcının KENDİ fotoğrafı ve seçtiği kıyafetle
/// sağlayıcı üzerinden görsel simülasyon. Sağlayıcı yoksa iş oluşturulmaz.
class TryOnScreen extends ConsumerStatefulWidget {
  const TryOnScreen({super.key, this.garmentId});
  final String? garmentId;

  @override
  ConsumerState<TryOnScreen> createState() => _TryOnScreenState();
}

class _TryOnScreenState extends ConsumerState<TryOnScreen> {
  String? _photo;
  String? _garmentId;
  bool _ownPhotoConfirmed = false;
  bool _busy = false;
  TryOnRefused? _refused;
  TryOnStarted? _started;

  @override
  void initState() {
    super.initState();
    _garmentId = widget.garmentId;
  }

  Future<void> _pickPhoto() async {
    final p = await ref.read(imageSourceServiceProvider).pickSingle(PhotoSource.gallery);
    if (p != null && mounted) setState(() => _photo = p);
  }

  Future<void> _start() async {
    if (_photo == null || _garmentId == null) return;
    setState(() {
      _busy = true;
      _refused = null;
    });
    final r = await ref
        .read(tryOnServiceProvider)
        .start(garmentId: _garmentId!, photoPath: _photo!);
    if (!mounted) return;
    setState(() {
      _busy = false;
      switch (r) {
        case TryOnStarted():
          _started = r;
        case TryOnRefused():
          _refused = r;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final consents = ref.watch(consentsProvider).value ?? const {};
    final on = consents[ConsentKind.tryOn] ?? false;
    final garments = (ref.watch(garmentsProvider).value ?? const <GarmentModel>[])
        .where((g) => !g.archived)
        .toList();
    final cats = ref.watch(categoriesProvider).value ?? const <CategoryInfo>[];
    final theme = Theme.of(context);

    return AppScaffold(
      title: context.tr('feature.outfits_try_on'),
      body: ListView(
        children: [
          NoteCard(
            key: const Key('tryon_warnings'),
            icon: Icons.privacy_tip_outlined,
            text: [
              context.tr('tryon.warn.own_photo'),
              context.tr('tryon.warn.child'),
              context.tr('tryon.warn.simulation'),
              context.tr('tryon.warn.no_score'),
              context.tr('tryon.warn.retention'),
            ].join('\n\n'),
          ),
          const SizedBox(height: 12),
          if (session.isGuest)
            const SignInRequired(messageKey: 'tryon.sign_in')
          else ...[
            ConsentCard(
              switchKey: const Key('tryon_consent_switch'),
              titleKey: 'tryon.consent.title',
              pointKeys: const ['tryon.consent.upload', 'tryon.consent.delete', 'tryon.consent.training'],
              granted: on,
              onChanged: (v) =>
                  ref.read(cloudConsentControllerProvider).set(ConsentKind.tryOn, v),
            ),
            const SizedBox(height: 12),
            NoteCard(text: context.tr('tryon.cost')),
            const SizedBox(height: 12),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.tr('tryon.photo.title'), style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  if (_photo != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(File(_photo!), height: 180, fit: BoxFit.cover, cacheHeight: 540,
                          errorBuilder: (_, _, _) => const SizedBox(height: 40)),
                    ),
                  AppButton(
                    key: const Key('tryon_pick_photo'),
                    label: context.tr(_photo == null ? 'tryon.photo.pick' : 'tryon.photo.change'),
                    icon: Icons.photo_outlined,
                    kind: AppButtonKind.secondary,
                    onPressed: on ? _pickPhoto : null,
                  ),
                  CheckboxListTile(
                    key: const Key('tryon_own_photo'),
                    contentPadding: EdgeInsets.zero,
                    value: _ownPhotoConfirmed,
                    onChanged: (v) => setState(() => _ownPhotoConfirmed = v ?? false),
                    title: Text(context.tr('tryon.photo.own_confirm')),
                  ),
                  const SizedBox(height: 8),
                  Text(context.tr('tryon.garment.title'), style: theme.textTheme.titleSmall),
                  DropdownButton<String>(
                    key: const Key('tryon_garment'),
                    isExpanded: true,
                    value: garments.any((g) => g.id == _garmentId) ? _garmentId : null,
                    hint: Text(context.tr('tryon.garment.pick')),
                    items: [
                      for (final g in garments)
                        DropdownMenuItem(value: g.id, child: Text(garmentTitle(context, g, cats))),
                    ],
                    onChanged: (v) => setState(() => _garmentId = v),
                  ),
                  Text(context.tr('tryon.garment.cloud_note'), style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(height: 12),
            AppButton(
              key: const Key('tryon_start'),
              label: context.tr('tryon.start'),
              icon: Icons.auto_awesome_outlined,
              expand: true,
              loading: _busy,
              onPressed: on && _photo != null && _garmentId != null && _ownPhotoConfirmed && _started == null
                  ? _start
                  : null,
            ),
            if (_refused != null) ...[
              const SizedBox(height: 12),
              NoteCard(
                key: const Key('tryon_error'),
                warning: !_refused!.notConfigured,
                text: context.tr(_refused!.labelKey),
              ),
              if (_refused!.quota != null) QuotaBadge(quota: _refused!.quota),
            ],
            if (_started != null) ...[
              const SizedBox(height: 12),
              _JobCard(
                started: _started!,
                onReset: () => setState(() => _started = null),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _JobCard extends ConsumerWidget {
  const _JobCard({required this.started, required this.onReset});
  final TryOnStarted started;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final svc = ref.watch(tryOnServiceProvider);
    return StreamBuilder<TryOnJobView?>(
      stream: svc.watch(started.jobId),
      builder: (context, snap) {
        final job = snap.data;
        final status = job?.status ?? TryOnStatus.queued;
        return AppCard(
          key: const Key('tryon_job'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.tr(status.labelKey), style: Theme.of(context).textTheme.titleSmall),
              if (status.active) const LinearProgressIndicator(),
              if (started.remainingMonth != null)
                QuotaBadge(
                  quota: QuotaInfo(remainingMonth: started.remainingMonth, monthReset: started.monthReset),
                ),
              if (started.retentionDays != null)
                Text(context.tr('tryon.retention_days', {'n': started.retentionDays})),
              if (job?.refunded == true) Text(context.tr('tryon.refunded')),
              if (status == TryOnStatus.failed) Text(context.tr('tryon.failed_note')),
              if (status == TryOnStatus.done && ref.watch(cloudBackendProvider).available)
                _ResultImage(ownerId: ref.watch(ownerIdProvider), jobId: started.jobId),
              if (status == TryOnStatus.done)
                Text(context.tr('tryon.warn.simulation'),
                    style: Theme.of(context).textTheme.bodySmall),
              Wrap(
                spacing: 8,
                children: [
                  if (status.active)
                    TextButton(
                      key: const Key('tryon_cancel'),
                      onPressed: () => svc.cancel(started.jobId),
                      child: Text(context.tr('tryon.cancel')),
                    ),
                  if (!status.active)
                    TextButton(
                      key: const Key('tryon_delete'),
                      onPressed: () async {
                        await svc.deleteResult(started.jobId);
                        onReset();
                      },
                      child: Text(context.tr('tryon.delete')),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ResultImage extends StatelessWidget {
  const _ResultImage({required this.ownerId, required this.jobId});
  final String ownerId;
  final String jobId;

  @override
  Widget build(BuildContext context) => FutureBuilder<String>(
        future: FirebaseStorage.instance
            .ref('users/$ownerId/tryon/$jobId/result.jpg')
            .getDownloadURL(),
        builder: (context, s) => s.hasData
            ? Image.network(s.data!, height: 320, fit: BoxFit.contain)
            : const SizedBox(height: 48, child: Center(child: CircularProgressIndicator())),
      );
}

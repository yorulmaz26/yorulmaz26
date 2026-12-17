import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/brand.dart';
import '../../../core/design_system/components.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/persistence/device_prefs.dart';
import '../data/batch_queue.dart';
import '../data/image_services.dart';
import '../data/wardrobe_repository.dart';
import '../domain/color_rules.dart';
import '../domain/wardrobe_models.dart';
import 'wardrobe_common.dart';
import 'widgets/garment_image.dart';

/// Toplu ekleme: her fotoğraf ayrı öğe; sırayla (tek tek) işlenir, her öğe
/// düzenlenebilir/atlanabilir. Kuyruk veritabanında olduğundan uygulama
/// kapansa da kalınan yerden devam edilir.
class BatchAddScreen extends ConsumerStatefulWidget {
  const BatchAddScreen({super.key});
  @override
  ConsumerState<BatchAddScreen> createState() => _BatchAddScreenState();
}

class _BatchAddScreenState extends ConsumerState<BatchAddScreen> {
  bool _running = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    // Önceki oturumdan kalan bekleyen öğeleri işlemeye devam et.
    WidgetsBinding.instance.addPostFrameCallback((_) => _runQueue());
  }

  Future<void> _runQueue() async {
    if (_running || !mounted) return;
    setState(() => _running = true);
    final q = ref.read(batchQueueProvider);
    try {
      while (mounted && await q.processNext()) {}
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  Future<void> _pick() async {
    List<String> paths;
    try {
      paths = await ref.read(imageSourceServiceProvider).pickMultiple();
    } catch (_) {
      if (mounted) {
        showAppSnack(context, context.tr('wardrobe.photo.pick_failed'));
      }
      return;
    }
    if (paths.isEmpty) return;
    await ref.read(batchQueueProvider).enqueue(paths);
    await _runQueue();
  }

  Future<void> _saveReady(List<QueueItem> items) async {
    final ready = items
        .where((i) => i.status == QueueStatus.ready && i.draft.canSave)
        .toList();
    if (ready.isEmpty) return;
    setState(() => _saving = true);
    final q = ref.read(batchQueueProvider);
    var saved = 0, failed = 0;
    for (final i in ready) {
      try {
        await q.save(i);
        saved++;
      } catch (_) {
        failed++;
      }
    }
    if (!mounted) return;
    setState(() => _saving = false);
    showAppSnack(
      context,
      context.tr('wardrobe.batch.saved', {'count': saved, 'failed': failed}),
    );
  }

  Future<void> _cancelAll() async {
    final ok = await confirmDialog(
      context,
      title: context.tr('wardrobe.batch.cancel_all'),
      message: context.tr('wardrobe.batch.cancel_all_message'),
      confirmLabel: context.tr('wardrobe.batch.cancel_all'),
      destructive: true,
    );
    if (ok) await ref.read(batchQueueProvider).cancelAll();
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(batchQueueItemsProvider);
    final cats = ref.watch(categoriesProvider).value ?? const <CategoryInfo>[];
    final t = Theme.of(context).textTheme;
    return AppScaffold(
      title: context.tr('feature.wardrobe_batch'),
      body: async.when(
        loading: () => const LoadingState(),
        error: (e, _) =>
            ErrorState(onRetry: () => ref.invalidate(batchQueueItemsProvider)),
        data: (items) {
          final total = items.length;
          final done = items
              .where((i) => i.status != QueueStatus.pending)
              .length;
          final readyCount = items
              .where((i) => i.status == QueueStatus.ready && i.draft.canSave)
              .length;
          final needsCategory = items
              .where((i) => i.status == QueueStatus.ready && !i.draft.canSave)
              .length;
          final hasOpen = items.any(
            (i) =>
                i.status == QueueStatus.pending ||
                i.status == QueueStatus.ready ||
                i.status == QueueStatus.failed,
          );
          final hasFinished = items.any(
            (i) =>
                i.status == QueueStatus.saved ||
                i.status == QueueStatus.skipped,
          );
          return ListView(
            key: const Key('batch_list'),
            padding: const EdgeInsets.only(bottom: AppSpacing.xl),
            children: [
              const SizedBox(height: AppSpacing.s),
              Text(context.tr('wardrobe.batch.intro'), style: t.bodyMedium),
              const SizedBox(height: AppSpacing.m),
              AppButton(
                key: const Key('batch_pick'),
                expand: true,
                icon: Icons.photo_library_outlined,
                label: context.tr('wardrobe.batch.pick'),
                onPressed: _running ? null : _pick,
              ),
              if (total > 0) ...[
                const SizedBox(height: AppSpacing.m),
                Semantics(
                  liveRegion: true,
                  label: context.tr('wardrobe.batch.progress', {
                    'done': done,
                    'total': total,
                  }),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      LinearProgressIndicator(
                        value: total == 0 ? 0 : done / total,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        context.tr('wardrobe.batch.progress', {
                          'done': done,
                          'total': total,
                        }),
                        style: t.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (needsCategory > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.s),
                    child: Text(
                      context.tr('wardrobe.batch.needs_category', {
                        'count': needsCategory,
                      }),
                      style: t.bodySmall,
                    ),
                  ),
                const SizedBox(height: AppSpacing.m),
                for (final i in items)
                  _QueueTile(
                    item: i,
                    categories: cats,
                    onEdit: () => _edit(i, cats),
                    onSkip: () => ref.read(batchQueueProvider).skip(i),
                    onRetry: () async {
                      await ref.read(batchQueueProvider).retry(i);
                      await _runQueue();
                    },
                  ),
                const SizedBox(height: AppSpacing.m),
                AppButton(
                  key: const Key('batch_save_ready'),
                  expand: true,
                  loading: _saving,
                  icon: Icons.check_rounded,
                  label: context.tr('wardrobe.batch.save_ready', {
                    'count': readyCount,
                  }),
                  onPressed: readyCount == 0 ? null : () => _saveReady(items),
                ),
                const SizedBox(height: AppSpacing.s),
                if (hasOpen)
                  AppButton(
                    key: const Key('batch_cancel_all'),
                    expand: true,
                    kind: AppButtonKind.secondary,
                    label: context.tr('wardrobe.batch.cancel_all'),
                    onPressed: _cancelAll,
                  ),
                if (hasFinished)
                  AppButton(
                    key: const Key('batch_clear'),
                    expand: true,
                    kind: AppButtonKind.text,
                    label: context.tr('wardrobe.batch.clear_finished'),
                    onPressed: () =>
                        ref.read(batchQueueProvider).clearFinished(),
                  ),
              ] else
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.l),
                  child: EmptyState(
                    icon: Icons.photo_library_outlined,
                    title: context.tr('wardrobe.batch.empty'),
                    message: context.tr('wardrobe.add.privacy_note'),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _edit(QueueItem item, List<CategoryInfo> cats) async {
    final look = ref.read(appSettingsProvider).look;
    final result = await showModalBottomSheet<BatchDraft>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => _DraftEditor(item: item, categories: cats, look: look),
    );
    if (result != null) {
      await ref.read(batchQueueProvider).updateDraft(item.id, result);
    }
  }
}

class _QueueTile extends StatelessWidget {
  const _QueueTile({
    required this.item,
    required this.categories,
    required this.onEdit,
    required this.onSkip,
    required this.onRetry,
  });
  final QueueItem item;
  final List<CategoryInfo> categories;
  final VoidCallback onEdit;
  final VoidCallback onSkip;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final d = item.draft;
    final t = Theme.of(context).textTheme;
    final p = AppTokens.of(context).palette;
    final statusText = switch (item.status) {
      QueueStatus.pending => context.tr('wardrobe.batch.status.pending'),
      QueueStatus.ready =>
        d.canSave
            ? context.tr('wardrobe.batch.status.ready')
            : context.tr('wardrobe.batch.status.needs_category'),
      QueueStatus.saved => context.tr('wardrobe.batch.status.saved'),
      QueueStatus.skipped =>
        item.error == 'duplicate'
            ? context.tr('wardrobe.batch.status.duplicate')
            : context.tr('wardrobe.batch.status.skipped'),
      QueueStatus.failed => context.tr('wardrobe.batch.status.failed'),
    };
    final cat = d.subcategoryId ?? d.categoryId;
    return Padding(
      key: Key('queue_item_${item.id}'),
      padding: const EdgeInsets.only(bottom: AppSpacing.s),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.s),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 72,
              child: item.status == QueueStatus.pending
                  ? AspectRatio(
                      aspectRatio: AppSizes.garmentAspect,
                      child: ColoredBox(
                        color: p.surfaceVariant,
                        child: const Center(
                          child: SizedBox.square(
                            dimension: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      ),
                    )
                  : GarmentImage(
                      relativePath: d.photo?.thumbPath,
                      slot: cat == null
                          ? OutfitSlot.top
                          : slotOf(categories, cat),
                      semanticLabel: statusText,
                    ),
            ),
            const SizedBox(width: AppSpacing.s),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cat == null
                        ? context.tr('wardrobe.batch.no_category')
                        : (d.name.isNotEmpty
                              ? d.name
                              : categoryLabelById(context, categories, cat)),
                    style: t.titleSmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(statusText, style: t.bodySmall),
                  if (d.colors.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xs),
                      child: Wrap(
                        spacing: AppSpacing.xs,
                        children: [
                          for (final h in d.colors) ColorDot(h, size: 16),
                        ],
                      ),
                    ),
                  Wrap(
                    spacing: AppSpacing.xs,
                    children: [
                      if (item.status == QueueStatus.ready)
                        TextButton(
                          key: Key('queue_edit_${item.id}'),
                          onPressed: onEdit,
                          child: Text(context.tr('common.edit')),
                        ),
                      if (item.status == QueueStatus.failed)
                        TextButton(
                          key: Key('queue_retry_${item.id}'),
                          onPressed: onRetry,
                          child: Text(context.tr('common.retry')),
                        ),
                      if (item.status == QueueStatus.ready ||
                          item.status == QueueStatus.failed)
                        TextButton(
                          key: Key('queue_skip_${item.id}'),
                          onPressed: onSkip,
                          child: Text(context.tr('common.skip')),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DraftEditor extends StatefulWidget {
  const _DraftEditor({
    required this.item,
    required this.categories,
    required this.look,
  });
  final QueueItem item;
  final List<CategoryInfo> categories;
  final LookProfile look;

  @override
  State<_DraftEditor> createState() => _DraftEditorState();
}

class _DraftEditorState extends State<_DraftEditor> {
  late BatchDraft _d = widget.item.draft;
  late final _name = TextEditingController(text: widget.item.draft.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ordered = orderCategoriesFor(widget.categories, widget.look);
    final tops = ordered.where((c) => c.isTopLevel).toList();
    final subs = ordered.where((c) => c.parentId == _d.categoryId).toList();
    final colorOptions = {
      ..._d.suggestedColors,
      ...namedColors.values,
    }.toList();
    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.m,
        right: AppSpacing.m,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.m,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.tr('common.edit'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.m),
            if (_d.suggestedCategoryId != null)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s),
                child: ActionChip(
                  avatar: const Icon(Icons.auto_fix_high_outlined, size: 18),
                  label: Text(
                    categoryLabelById(
                      context,
                      widget.categories,
                      _d.suggestedCategoryId,
                    ),
                  ),
                  onPressed: () {
                    final b = builtinById(_d.suggestedCategoryId!);
                    setState(
                      () => _d = b?.parent != null
                          ? _d.copyWith(
                              categoryId: b!.parent,
                              subcategoryId: b.id,
                            )
                          : _d.copyWith(
                              categoryId: _d.suggestedCategoryId,
                              clearSub: true,
                            ),
                    );
                  },
                ),
              ),
            DropdownButtonFormField<String>(
              key: const Key('draft_category'),
              initialValue: tops.any((c) => c.id == _d.categoryId)
                  ? _d.categoryId
                  : null,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: '${context.tr('wardrobe.form.category')} *',
              ),
              items: [
                for (final c in tops)
                  DropdownMenuItem(
                    value: c.id,
                    child: Row(
                      children: [
                        if (BrandPhotos.byCategory[c.id] case final photo?) ...[
                          BrandThumb(photo, size: 28, radius: 6),
                          const SizedBox(width: AppSpacing.s),
                        ],
                        Expanded(
                          child: Text(categoryLabel(context, c),
                              overflow: TextOverflow.ellipsis),
                        ),
                      ],
                    ),
                  ),
              ],
              onChanged: (v) => setState(
                () => _d = _d.copyWith(categoryId: v, clearSub: true),
              ),
            ),
            if (subs.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.m),
              DropdownButtonFormField<String?>(
                key: ValueKey('draft_sub_${_d.categoryId}'),
                initialValue: subs.any((c) => c.id == _d.subcategoryId)
                    ? _d.subcategoryId
                    : null,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: context.tr('wardrobe.form.subcategory'),
                ),
                items: [
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(context.tr('common.none')),
                  ),
                  for (final c in subs)
                    DropdownMenuItem<String?>(
                      value: c.id,
                      child: Text(categoryLabel(context, c)),
                    ),
                ],
                onChanged: (v) => setState(
                  () => _d = v == null
                      ? _d.copyWith(clearSub: true)
                      : _d.copyWith(subcategoryId: v),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.m),
            AppTextField(
              label: context.tr('wardrobe.form.name'),
              controller: _name,
            ),
            Text(
              context.tr('wardrobe.form.colors'),
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.s,
              runSpacing: AppSpacing.xs,
              children: [
                for (final h in colorOptions)
                  FilterChip(
                    avatar: ColorDot(h, size: 18, label: ''),
                    label: Text(context.tr('color.${nearestNamedColor(h)}')),
                    selected: _d.colors.contains(h),
                    onSelected: (on) => setState(
                      () => _d = _d.copyWith(
                        colors: on
                            ? [..._d.colors, h]
                            : (_d.colors.where((c) => c != h).toList()),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.m),
            AppButton(
              key: const Key('draft_done'),
              label: context.tr('common.done'),
              onPressed: () =>
                  Navigator.pop(context, _d.copyWith(name: _name.text.trim())),
            ),
          ],
        ),
      ),
    );
  }
}

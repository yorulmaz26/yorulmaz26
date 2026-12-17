import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/brand.dart';
import '../../../core/design_system/components.dart';
import '../../../core/localization/l10n.dart';
import '../../outfits/data/outfit_repository.dart';
import '../../shopping/data/shopping_repository.dart';
import '../../shopping/domain/shopping_models.dart';
import '../../wardrobe/data/photo_pipeline.dart';
import '../../wardrobe/data/wardrobe_repository.dart';
import '../../wardrobe/domain/color_rules.dart';
import '../../wardrobe/domain/wardrobe_models.dart';
import '../../wardrobe/presentation/wardrobe_common.dart';
import '../../wardrobe/presentation/widgets/garment_image.dart';
import '../common/garment_match.dart';
import '../common/tools_widgets.dart';
import 'inspiration_repository.dart';

String pieceLabel(BuildContext context, PieceSpec p, List<CategoryInfo> cats) {
  final cat = categoryLabelById(context, cats, p.categoryId);
  final parts = [
    if (p.color != null) context.tr('color.${nearestNamedColor(p.color!)}'),
    cat.isEmpty ? context.tr('wardrobe.category.unknown') : cat,
    if (p.pattern != null && p.pattern != GarmentPattern.solid)
      context.tr(p.pattern!.labelKey),
  ];
  return parts.join(' · ');
}

/// /inspiration — İlham panosu.
class InspirationScreen extends ConsumerWidget {
  const InspirationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(inspirationsProvider);
    final garments = ref.watch(garmentsProvider).value ?? const <GarmentModel>[];
    final slotMap = ref.watch(slotMapProvider);
    final topLevelOf = ref.watch(topLevelOfProvider);
    return AppScaffold(
      title: context.tr('feature.inspiration'),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('inspo_new'),
        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => const InspirationEditorPage())),
        icon: const Icon(Icons.add_rounded),
        label: Text(context.tr('inspo.new')),
      ),
      body: list.when(
        loading: () => const LoadingState(),
        error: (_, _) => ErrorState(onRetry: () => ref.invalidate(inspirationsProvider)),
        data: (items) {
          if (items.isEmpty) {
            return EmptyState(
              key: const Key('inspo_empty'),
              photo: BrandPhotos.homeInspiration,
              icon: Icons.auto_awesome_outlined,
              title: context.tr('inspo.empty.title'),
              message: context.tr('inspo.empty.body'),
            );
          }
          return GridView.builder(
            key: const Key('inspo_grid'),
            padding: const EdgeInsets.only(top: AppSpacing.s, bottom: 96),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              mainAxisSpacing: AppSpacing.s,
              crossAxisSpacing: AppSpacing.s,
              childAspectRatio: 0.62,
            ),
            itemCount: items.length,
            itemBuilder: (_, i) {
              final m = items[i];
              final match = matchLook(m.pieces, garments,
                  slotOfCategory: slotMap, topLevelOf: topLevelOf);
              return AppCard(
                key: Key('inspo_${m.id}'),
                padding: const EdgeInsets.all(AppSpacing.s),
                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => InspirationDetailPage(id: m.id))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: GarmentImage(
                        relativePath: m.thumbPath,
                        slot: OutfitSlot.onePiece,
                        aspectRatio: AppSizes.garmentAspect,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      (m.note ?? '').isEmpty ? context.tr('inspo.untitled') : m.note!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      m.pieces.isEmpty
                          ? context.tr('inspo.no_pieces')
                          : context.tr('inspo.have_count',
                              {'have': match.haveCount, 'total': m.pieces.length}),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// İlham ekle / düzenle. Parçaları kullanıcı işaretler (otomatik tanıma yok).
class InspirationEditorPage extends ConsumerStatefulWidget {
  const InspirationEditorPage({super.key, this.existing});
  final InspirationModel? existing;

  @override
  ConsumerState<InspirationEditorPage> createState() => _InspoEditorState();
}

class _InspoEditorState extends ConsumerState<InspirationEditorPage> {
  final _note = TextEditingController();
  final _link = TextEditingController();
  List<PieceSpec> _pieces = [];
  String? _photoPath;
  String? _thumbPath;
  StagedPhoto? _newPhoto; // kaydedilmezse silinir
  PhotoStore? _store;
  bool _saved = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _note.text = e.note ?? '';
      _link.text = e.sourceUrl ?? '';
      _pieces = [...e.pieces];
      _photoPath = e.photoPath;
      _thumbPath = e.thumbPath;
    }
  }

  @override
  void dispose() {
    final staged = _newPhoto;
    if (!_saved && staged != null) _store?.deleteRelative(staged.relativePaths);
    _note.dispose();
    _link.dispose();
    super.dispose();
  }

  bool get _linkValid => _link.text.trim().isEmpty || isSafeProductUrl(_link.text);

  Future<void> _pickPhoto() async {
    try {
      final store = ref.read(photoStoreProvider);
      _store = store;
      final staged = await pickAndStagePhoto(ref);
      if (staged == null || !mounted) return;
      final old = _newPhoto;
      if (old != null) await store.deleteRelative(old.relativePaths);
      setState(() {
        _newPhoto = staged;
        _photoPath = staged.photo.filePath;
        _thumbPath = staged.photo.thumbPath;
      });
    } catch (_) {
      if (mounted) showAppSnack(context, context.tr('state.error.message'));
    }
  }

  Future<void> _addPiece() async {
    final p = await showModalBottomSheet<PieceSpec>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _PieceSheet(),
    );
    if (p != null) setState(() => _pieces = [..._pieces, p]);
  }

  Future<void> _save() async {
    final m = InspirationModel(
      id: widget.existing?.id ?? '',
      photoPath: _photoPath,
      thumbPath: _thumbPath,
      sourceUrl: _link.text,
      note: _note.text,
      pieces: _pieces,
    );
    if (m.isEmpty) {
      showAppSnack(context, context.tr('inspo.empty_error'));
      return;
    }
    if (!_linkValid) return;
    setState(() => _saving = true);
    final repo = ref.read(inspirationRepositoryProvider);
    try {
      final old = widget.existing;
      if (old == null) {
        await repo.add(m);
      } else {
        await repo.update(m);
        // Fotoğraf değiştiyse eskisini sil.
        if (_newPhoto != null && old.photoPath != null) {
          await ref.read(photoStoreProvider)
              .deleteRelative([?old.photoPath, ?old.thumbPath]);
        }
      }
      _saved = true;
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showAppSnack(context, context.tr('state.error.message'));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cats = ref.watch(categoriesProvider).value ?? const <CategoryInfo>[];
    final t = Theme.of(context).textTheme;
    return AppScaffold(
      title: context.tr(widget.existing == null ? 'inspo.new' : 'inspo.edit'),
      body: ListView(
        key: const Key('inspo_form'),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
        children: [
          if (_thumbPath != null)
            Center(
              child: SizedBox(
                width: 160,
                child: GarmentImage(
                    key: const Key('inspo_photo'),
                    relativePath: _thumbPath,
                    slot: OutfitSlot.onePiece),
              ),
            ),
          AppButton(
            key: const Key('inspo_pick_photo'),
            kind: AppButtonKind.secondary,
            icon: Icons.add_photo_alternate_outlined,
            label: context.tr(_thumbPath == null ? 'inspo.photo.add' : 'inspo.photo.change'),
            onPressed: _pickPhoto,
          ),
          InfoNote(context.tr('inspo.photo.note')),
          const SizedBox(height: AppSpacing.m),
          AppTextField(
            fieldKey: const Key('inspo_note'),
            label: '${context.tr('inspo.note')} (${context.tr('common.optional')})',
            controller: _note,
            maxLines: 3,
          ),
          AppTextField(
            fieldKey: const Key('inspo_link'),
            label: '${context.tr('inspo.link')} (${context.tr('common.optional')})',
            controller: _link,
            keyboardType: TextInputType.url,
            onChanged: (_) => setState(() {}),
          ),
          if (!_linkValid)
            Text(context.tr('analyze.link.invalid'),
                key: const Key('inspo_link_invalid'),
                style: t.bodySmall?.copyWith(color: Theme.of(context).colorScheme.error)),
          SectionHeader(
            context.tr('inspo.pieces'),
            action: TextButton.icon(
              key: const Key('inspo_add_piece'),
              icon: const Icon(Icons.add_rounded),
              label: Text(context.tr('inspo.add_piece')),
              onPressed: _addPiece,
            ),
          ),
          InfoNote(context.tr('inspo.pieces.note')),
          for (var i = 0; i < _pieces.length; i++)
            ListTile(
              key: Key('inspo_piece_$i'),
              contentPadding: EdgeInsets.zero,
              leading: _pieces[i].color == null
                  ? const Icon(Icons.help_outline_rounded)
                  : ColorDot(_pieces[i].color!),
              title: Text(pieceLabel(context, _pieces[i], cats)),
              trailing: IconButton(
                key: Key('inspo_piece_remove_$i'),
                tooltip: context.tr('common.delete'),
                icon: const Icon(Icons.close_rounded),
                onPressed: () => setState(() => _pieces = [..._pieces]..removeAt(i)),
              ),
            ),
          const SizedBox(height: AppSpacing.l),
          AppButton(
            key: const Key('inspo_save'),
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

class _PieceSheet extends StatefulWidget {
  const _PieceSheet();
  @override
  State<_PieceSheet> createState() => _PieceSheetState();
}

class _PieceSheetState extends State<_PieceSheet> {
  String? _cat;
  String? _color;
  GarmentPattern? _pattern;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.m,
          right: AppSpacing.m,
          top: AppSpacing.m,
          bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.m,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(context.tr('inspo.add_piece'), style: t.titleMedium),
              const SizedBox(height: AppSpacing.s),
              CategoryDropdown(
                fieldKey: const Key('piece_category'),
                value: _cat,
                label: context.tr('analyze.category'),
                onChanged: (v) => setState(() => _cat = v),
              ),
              const SizedBox(height: AppSpacing.s),
              Text(context.tr('analyze.color'), style: t.titleSmall),
              SingleColorPicker(
                keyPrefix: 'piece_color',
                selected: _color,
                onChanged: (k) => setState(() => _color = k),
              ),
              Text(context.tr('analyze.pattern'), style: t.titleSmall),
              ChoiceWrap<GarmentPattern>(
                values: GarmentPattern.values,
                selected: {?_pattern},
                multi: false,
                label: (p) => context.tr(p.labelKey),
                onChanged: (s) => setState(() => _pattern = s.firstOrNull),
              ),
              const SizedBox(height: AppSpacing.m),
              AppButton(
                key: const Key('piece_add'),
                label: context.tr('inspo.confirm_piece'),
                onPressed: _cat == null
                    ? null
                    : () => Navigator.pop(
                          context,
                          PieceSpec(
                            categoryId: _cat!,
                            color: _color == null ? null : namedColors[_color],
                            pattern: _pattern,
                          ),
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// İlham ayrıntısı: "Gardırobumda bu kombin var mı?"
class InspirationDetailPage extends ConsumerWidget {
  const InspirationDetailPage({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(inspirationProvider(id));
    final garments = ref.watch(garmentsProvider).value ?? const <GarmentModel>[];
    final cats = ref.watch(categoriesProvider).value ?? const <CategoryInfo>[];
    final slotMap = ref.watch(slotMapProvider);
    final topLevelOf = ref.watch(topLevelOfProvider);
    final title = context.tr('feature.inspiration');
    final m = async.value;
    if (m == null) {
      return AppScaffold(
        title: title,
        body: async.isLoading
            ? const LoadingState()
            : EmptyState(
                title: context.tr('state.not_found.title'),
                message: context.tr('inspo.not_found')),
      );
    }
    final t = Theme.of(context).textTheme;
    final look = matchLook(m.pieces, garments,
        slotOfCategory: slotMap, topLevelOf: topLevelOf);
    return AppScaffold(
      title: title,
      actions: [
        IconButton(
          key: const Key('inspo_edit'),
          tooltip: context.tr('common.edit'),
          icon: const Icon(Icons.edit_outlined),
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => InspirationEditorPage(existing: m))),
        ),
        IconButton(
          key: const Key('inspo_delete'),
          tooltip: context.tr('common.delete'),
          icon: const Icon(Icons.delete_outline_rounded),
          onPressed: () async {
            final files = await ref.read(inspirationRepositoryProvider).delete(m.id);
            await ref.read(photoStoreProvider).deleteRelative(files);
            if (context.mounted) Navigator.of(context).pop();
          },
        ),
      ],
      body: ListView(
        key: const Key('inspo_detail'),
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: [
          if (m.photoPath != null)
            Center(
              child: SizedBox(
                width: 240,
                child: GarmentImage(
                    relativePath: m.photoPath,
                    slot: OutfitSlot.onePiece,
                    cacheWidth: 800),
              ),
            ),
          if ((m.note ?? '').isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s),
            Text(m.note!, style: t.bodyLarge),
          ],
          if (m.sourceUrl != null) ...[
            const SizedBox(height: AppSpacing.xs),
            SelectableText(m.sourceUrl!, style: t.bodySmall),
          ],
          SectionHeader(context.tr('inspo.do_i_have')),
          if (m.pieces.isEmpty)
            Text(context.tr('inspo.no_pieces.help'), key: const Key('inspo_no_pieces'))
          else ...[
            Text(
              look.complete
                  ? context.tr('inspo.result.complete')
                  : context.tr('inspo.result.partial',
                      {'have': look.haveCount, 'total': m.pieces.length}),
              key: const Key('inspo_result'),
              style: t.titleSmall,
            ),
            InfoNote(context.tr('analyze.similar.note')),
            for (var i = 0; i < look.matches.length; i++)
              if (look.matches[i].matches.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.s),
                  child: Column(
                    key: Key('inspo_match_$i'),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(pieceLabel(context, look.matches[i].piece, cats),
                          style: t.titleSmall),
                      if (look.matches[i].matches.first.level == MatchLevel.categoryOnly)
                        Text(context.tr('inspo.category_only'), style: t.bodySmall),
                      const SizedBox(height: AppSpacing.xs),
                      GarmentStrip(
                        garments: [for (final x in look.matches[i].matches) x.garment],
                        slotOf: (g) => slotOfGarmentLocal(g, slotMap),
                        onTap: (g) => context.push('/wardrobe/item/${g.id}'),
                      ),
                    ],
                  ),
                ),
            if (look.missing.isNotEmpty) ...[
              SectionHeader(context.tr('inspo.missing', {'count': look.missing.length})),
              for (final p in look.missing)
                ListTile(
                  key: Key('inspo_missing_${look.missing.indexOf(p)}'),
                  contentPadding: EdgeInsets.zero,
                  leading: p.color == null
                      ? const Icon(Icons.help_outline_rounded)
                      : ColorDot(p.color!),
                  title: Text(pieceLabel(context, p, cats)),
                ),
              AppButton(
                key: const Key('inspo_missing_to_shop'),
                kind: AppButtonKind.secondary,
                icon: Icons.add_shopping_cart_rounded,
                label: context.tr('inspo.missing.to_shopping'),
                onPressed: () async {
                  final shop = ref.read(shoppingRepositoryProvider);
                  final open = (await shop.watchAll().first)
                      .where((e) => !e.bought)
                      .map((e) => e.name.toLowerCase())
                      .toSet();
                  var added = 0;
                  for (final p in look.missing) {
                    if (!context.mounted) return;
                    final name = pieceLabel(context, p, cats);
                    if (open.contains(name.toLowerCase())) continue;
                    await shop.add(ShoppingEntry(
                      id: '',
                      name: name,
                      kind: ShoppingKind.want,
                      categoryId: p.categoryId,
                      note: context.tr('inspo.shopping_note'),
                    ));
                    open.add(name.toLowerCase());
                    added++;
                  }
                  if (context.mounted) {
                    showAppSnack(context, context.tr('travel.missing.added', {'count': added}));
                  }
                },
              ),
            ],
          ],
        ],
      ),
    );
  }
}

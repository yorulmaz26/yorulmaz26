import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/brand.dart';
import '../../../core/design_system/components.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/persistence/device_prefs.dart';
import '../../../core/util/ids_and_dates.dart';
import '../data/image_services.dart';
import '../data/photo_pipeline.dart';
import '../data/shopping_transfer.dart';
import '../data/wardrobe_repository.dart';
import '../domain/color_rules.dart';
import '../domain/wardrobe_models.dart';
import '../../profile/data/user_prefs_repository.dart'
    show garmentMaterialKeys, sizeSystems;
import '../domain/wardrobe_v2_models.dart' show normalizeCareSymbols;
import 'v2/care_advanced_screen.dart' show CareLabelSheet;
import 'v2/locations_screen.dart' show LocationDropdown;
import 'wardrobe_common.dart';
import 'wardrobe_list_screen.dart';
import 'widgets/garment_image.dart';

class GarmentAddScreen extends StatelessWidget {
  const GarmentAddScreen({super.key, this.fromShoppingId, this.categoryId});
  final String? fromShoppingId;
  final String? categoryId;

  @override
  Widget build(BuildContext context) => GarmentEditor(
    fromShoppingId: fromShoppingId,
    initialCategoryId: categoryId,
  );
}

class GarmentEditScreen extends ConsumerWidget {
  const GarmentEditScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = ref.watch(garmentProvider(id));
    return g.when(
      loading: () => AppScaffold(
        title: context.tr('feature.wardrobe_item_edit'),
        body: const LoadingState(),
      ),
      error: (e, _) => AppScaffold(
        title: context.tr('feature.wardrobe_item_edit'),
        body: ErrorState(onRetry: () => ref.invalidate(garmentProvider(id))),
      ),
      data: (garment) => garment == null
          ? AppScaffold(
              title: context.tr('feature.wardrobe_item_edit'),
              body: EmptyState(
                icon: Icons.search_off_rounded,
                title: context.tr('wardrobe.not_found'),
              ),
            )
          : GarmentEditor(existing: garment),
    );
  }
}

/// Kıyafet ekleme/düzenleme formu. Hiçbir şey, kullanıcı önizlemeyi görüp
/// "Kaydet"e basmadan kaydedilmez.
class GarmentEditor extends ConsumerStatefulWidget {
  const GarmentEditor({
    super.key,
    this.existing,
    this.fromShoppingId,
    this.initialCategoryId,
  });
  final GarmentModel? existing;
  final String? fromShoppingId;
  final String? initialCategoryId;

  bool get isEdit => existing != null;

  @override
  ConsumerState<GarmentEditor> createState() => _GarmentEditorState();
}

class _GarmentEditorState extends ConsumerState<GarmentEditor> {
  final _formKey = GlobalKey<FormState>();
  late final PhotoStore _store;

  // Fotoğraf
  String? _sourcePath; // seçilen orijinal dosya (kırpma için)
  StagedPhoto? _staged; // önizlenen, henüz bağlanmamış fotoğraf
  StagedPhoto? _beforeBg; // arka plan kaldırma öncesi
  final _unsaved = <String>{}; // iptal edilirse silinecek göreli yollar
  bool _noPhoto = false;
  bool _processing = false;
  bool _bgBusy = false;
  bool _saving = false;
  String? _photoError;

  // Öneriler
  List<CategorySuggestion> _catSuggestions = const [];
  List<String> _suggestedColors = const [];
  bool _analysisRan = false;

  // Form alanları
  String? _categoryId;
  String? _subcategoryId;
  final _name = TextEditingController();
  final _brand = TextEditingController();
  final _size = TextEditingController();
  final _price = TextEditingController();
  final _location = TextEditingController();
  final _note = TextEditingController();
  // V2
  String? _material;
  final _careNote = TextEditingController();
  List<String> _careSymbols = [];
  String? _sizeSystem;
  String _wardrobeId = '';
  List<String> _colors = [];
  GarmentPattern? _pattern;
  Set<Season> _seasons = {};
  Set<Occasion> _occasions = {};
  String _currency = 'TRY';
  String? _purchaseDate;
  GarmentStatus _status = GarmentStatus.clean;
  bool _favorite = false;

  @override
  void initState() {
    super.initState();
    _store = ref.read(photoStoreProvider);
    final g = widget.existing;
    if (g != null) {
      _categoryId = g.categoryId;
      _subcategoryId = g.subcategoryId;
      _name.text = g.name;
      _brand.text = g.brand ?? '';
      _size.text = g.size ?? '';
      _location.text = g.location ?? '';
      _note.text = g.note ?? '';
      _material = (g.material ?? '').trim().isEmpty ? null : g.material!.trim();
      _careNote.text = g.careNote ?? '';
      _careSymbols = [...g.careSymbols];
      _sizeSystem = g.sizeSystem;
      _wardrobeId = g.wardrobeId;
      _colors = [...g.colors];
      _pattern = g.pattern;
      _seasons = {...g.seasons};
      _occasions = {...g.occasions};
      _currency = g.currency ?? 'TRY';
      if (g.priceMinor != null) {
        _price.text = Money(g.priceMinor!, _currency).toInputString();
      }
      _purchaseDate = g.purchaseDate;
      _status = g.status;
      _favorite = g.favorite;
      _noPhoto = g.noPhoto && g.photo == null;
    } else {
      _categoryId = widget.initialCategoryId;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final start = ref.read(pendingAddStartProvider.notifier).take();
        switch (start) {
          case AddStart.camera:
            _pick(PhotoSource.camera);
          case AddStart.gallery:
            _pick(PhotoSource.gallery);
          case AddStart.noPhoto:
            setState(() => _noPhoto = true);
          case null:
            break;
        }
      });
      _loadDefaults();
    }
  }

  Future<void> _loadDefaults() async {
    final t = ref.read(shoppingTransferProvider);
    final cur = await t.defaultCurrency();
    if (!mounted) return;
    setState(() => _currency = cur);
    final sid = widget.fromShoppingId;
    if (sid == null) return;
    final item = await t.item(sid);
    if (item == null || !mounted) return;
    setState(() {
      _name.text = item.name;
      if (item.categoryId != null) {
        final b = builtinById(item.categoryId!);
        if (b?.parent != null) {
          _categoryId = b!.parent;
          _subcategoryId = b.id;
        } else {
          _categoryId = item.categoryId;
        }
      }
      if (item.estPriceMinor != null) {
        _currency = item.currency ?? _currency;
        _price.text = Money(item.estPriceMinor!, _currency).toInputString();
      }
    });
  }

  @override
  void dispose() {
    // Kaydedilmeden bırakılan fotoğraf dosyalarını temizle.
    if (_unsaved.isNotEmpty) {
      _store.deleteRelative(_unsaved.toList());
    }
    for (final c in [_name, _brand, _size, _price, _location, _note, _careNote]) {
      c.dispose();
    }
    super.dispose();
  }

  // ───────────────────────── Fotoğraf işlemleri ─────────────────────────

  Future<void> _pick(PhotoSource source) async {
    final svc = ref.read(imageSourceServiceProvider);
    String? path;
    try {
      path = await svc.pickSingle(source);
    } catch (_) {
      if (mounted) {
        setState(
          () => _photoError = context.tr(
            source == PhotoSource.camera
                ? 'wardrobe.photo.camera_failed'
                : 'wardrobe.photo.pick_failed',
          ),
        );
      }
      return;
    }
    if (path == null || !mounted) return;
    _sourcePath = path;
    await _stage(path);
  }

  Future<void> _stage(String path) async {
    setState(() {
      _processing = true;
      _photoError = null;
    });
    try {
      final staged = await _store.stageFile(path);
      await _discardPreview();
      _unsaved.addAll(staged.relativePaths);
      if (!mounted) return;
      setState(() {
        _staged = staged;
        _beforeBg = null;
        _noPhoto = false;
        _suggestedColors = staged.suggestedColors;
        if (_colors.isEmpty && staged.suggestedColors.isNotEmpty) {
          _colors = [staged.suggestedColors.first];
        }
      });
      final analysis = ref.read(imageAnalysisServiceProvider);
      final sugg = await analysis.suggestCategories(
        _store.absolute(staged.photo.filePath),
      );
      if (!mounted) return;
      setState(() {
        _analysisRan = analysis.available;
        _catSuggestions = sugg;
        final strong = sugg.where((s) => s.strong).firstOrNull;
        if (_categoryId == null && strong != null) {
          _applyCategory(strong.categoryId);
        }
      });
    } catch (_) {
      if (mounted) {
        setState(
          () => _photoError = context.tr('wardrobe.photo.process_failed'),
        );
      }
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  Future<void> _discardPreview() async {
    final paths = <String>[
      ...?_staged?.relativePaths,
      ...?_beforeBg?.relativePaths,
    ];
    _unsaved.removeAll(paths);
    await _store.deleteRelative(paths);
  }

  Future<void> _crop() async {
    final src = _sourcePath;
    if (src == null) return;
    try {
      final out = await ref
          .read(imageSourceServiceProvider)
          .crop(src, title: context.tr('wardrobe.photo.crop'));
      if (out == null) return;
      _sourcePath = out;
      await _stage(out);
    } catch (_) {
      if (mounted) {
        showAppSnack(context, context.tr('wardrobe.photo.crop_failed'));
      }
    }
  }

  Future<void> _toggleBackground(bool on) async {
    final staged = _staged;
    if (staged == null) return;
    if (!on) {
      // Orijinale dön.
      final orig = _beforeBg;
      if (orig == null) return;
      _unsaved.removeAll(staged.relativePaths);
      await _store.deleteRelative(staged.relativePaths);
      setState(() {
        _staged = orig;
        _beforeBg = null;
      });
      return;
    }
    setState(() => _bgBusy = true);
    try {
      final svc = ref.read(backgroundRemovalServiceProvider);
      final abs = _store.absolute(staged.photo.filePath);
      final mask = await svc.foregroundMask(abs);
      final bytes = await File(abs).readAsBytes();
      final removed = await _store.stageBytes(bytes, mask: mask);
      _unsaved.addAll(removed.relativePaths);
      if (!mounted) return;
      setState(() {
        _beforeBg = staged;
        _staged = removed;
      });
    } catch (_) {
      if (mounted) showAppSnack(context, context.tr('wardrobe.bg.failed'));
    } finally {
      if (mounted) setState(() => _bgBusy = false);
    }
  }

  // ───────────────────────── Kategori ─────────────────────────

  void _applyCategory(String id) {
    final cats = ref.read(categoriesProvider).value ?? const <CategoryInfo>[];
    final c = cats.where((x) => x.id == id).firstOrNull;
    final b = builtinById(id);
    final parent = c?.parentId ?? b?.parent;
    if (parent != null) {
      _categoryId = parent;
      _subcategoryId = id;
    } else {
      _categoryId = id;
      _subcategoryId = null;
    }
  }

  Future<void> _newCategory() async {
    final ctrl = TextEditingController();
    var slot = OutfitSlot.top;
    final res = await showDialog<(String, OutfitSlot)?>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) {
          return AlertDialog(
            title: Text(ctx.tr('wardrobe.category.new')),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    key: const Key('new_category_name'),
                    controller: ctrl,
                    autofocus: true,
                    decoration: InputDecoration(
                      labelText: ctx.tr('wardrobe.category.name'),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.m),
                  DropdownButtonFormField<OutfitSlot>(
                    initialValue: slot,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: ctx.tr('wardrobe.category.slot'),
                    ),
                    items: [
                      for (final s in OutfitSlot.values)
                        DropdownMenuItem(
                          value: s,
                          child: Text(ctx.tr(s.labelKey)),
                        ),
                    ],
                    onChanged: (v) => setD(() => slot = v ?? slot),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(ctx.tr('common.cancel')),
              ),
              FilledButton(
                onPressed: () {
                  if (ctrl.text.trim().isEmpty) return;
                  Navigator.pop(ctx, (ctrl.text.trim(), slot));
                },
                child: Text(ctx.tr('common.add')),
              ),
            ],
          );
        },
      ),
    );
    ctrl.dispose();
    if (res == null) return;
    final id = await ref
        .read(wardrobeRepositoryProvider)
        .addCustomCategory(res.$1, slot: res.$2);
    if (!mounted) return;
    setState(() {
      _categoryId = id;
      _subcategoryId = null;
    });
  }

  // ───────────────────────── Kaydet ─────────────────────────

  Future<void> _save() async {
    if (_saving) return;
    final valid = _formKey.currentState?.validate() ?? false;
    final hasPhoto = _staged != null || widget.existing?.photo != null;
    if (!hasPhoto && !_noPhoto) {
      setState(() => _photoError = context.tr('wardrobe.photo.required'));
      return;
    }
    if (!valid) return;
    setState(() => _saving = true);
    final repo = ref.read(wardrobeRepositoryProvider);
    final price = _price.text.trim().isEmpty
        ? null
        : Money.parseMinor(_price.text, _currency);
    try {
      final base =
          widget.existing ??
          const GarmentModel(id: '', wardrobeId: '', categoryId: '');
      final model = base.copyWith(
        categoryId: _categoryId,
        subcategoryId: _subcategoryId,
        clearSubcategory: _subcategoryId == null,
        name: _name.text,
        colors: _colors,
        pattern: _pattern,
        clearPattern: _pattern == null,
        brand: _brand.text,
        size: _size.text,
        seasons: _seasons,
        occasions: _occasions,
        priceMinor: price,
        clearPrice: price == null,
        currency: _currency,
        purchaseDate: _purchaseDate,
        clearPurchaseDate: _purchaseDate == null,
        status: _status,
        location: _location.text,
        favorite: _favorite,
        note: _note.text,
        noPhoto: _staged == null && _noPhoto,
        material: _material ?? '',
        careSymbols: _careSymbols,
        careNote: _careNote.text,
        sizeSystem: _sizeSystem ?? '',
        wardrobeId: _wardrobeId,
      );
      String id;
      if (widget.isEdit) {
        id = model.id;
        await repo.update(model);
        if (_staged != null) {
          final old = await repo.replacePhoto(id, _staged!.photo);
          await _store.deleteRelative(old);
        }
      } else {
        id = await repo.create(model, photo: _staged?.photo);
        if (widget.fromShoppingId != null) {
          await ref
              .read(shoppingTransferProvider)
              .markTransferred(widget.fromShoppingId!, id);
        }
      }
      // Bağlanan fotoğraf artık kayda ait; yalnız arka plan öncesi kopyayı sil.
      if (_staged != null) _unsaved.removeAll(_staged!.relativePaths);
      if (_beforeBg != null) {
        await _store.deleteRelative(_beforeBg!.relativePaths);
        _unsaved.removeAll(_beforeBg!.relativePaths);
      }
      if (!mounted) return;
      showAppSnack(context, context.tr('common.saved'));
      final router = GoRouter.of(context);
      if (router.canPop()) {
        router.pop();
      } else {
        router.go('/wardrobe/item/$id');
      }
    } catch (_) {
      if (mounted) showAppSnack(context, context.tr('state.error.message'));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  // ───────────────────────── Arayüz ─────────────────────────

  /// Beden alanı için: üst beden, alt beden veya ayakkabı numarası.
  String _sizeKind() => switch (_categoryId) {
        'cat.bottoms' || 'cat.skirts' => 'bottom',
        'cat.shoes' => 'shoe',
        _ => 'top',
      };

  @override
  Widget build(BuildContext context) {
    final cats = ref.watch(categoriesProvider).value ?? const <CategoryInfo>[];
    final look = ref.watch(appSettingsProvider).look;
    final hasPreview =
        _staged != null || (widget.existing?.photo != null) || _noPhoto;
    return AppScaffold(
      title: context.tr(
        widget.isEdit ? 'feature.wardrobe_item_edit' : 'feature.wardrobe_add',
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                key: const Key('garment_form'),
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
                children: [
                  if (!hasPreview && !_processing)
                    _SourcePanel(
                      onPick: _pick,
                      onNoPhoto: () => setState(() {
                        _noPhoto = true;
                        _photoError = null;
                      }),
                    )
                  else
                    _buildPreview(cats),
                  if (_photoError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.s),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          _photoError!,
                          key: const Key('photo_error'),
                          style: TextStyle(
                            color: AppTokens.of(context).palette.error,
                          ),
                        ),
                      ),
                    ),
                  if (_catSuggestions.isNotEmpty)
                    _buildCategorySuggestions(cats),
                  if (_staged != null &&
                      _analysisRan &&
                      _catSuggestions.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.s),
                      child: Text(
                        context.tr('wardrobe.suggest.none'),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  SectionHeader(context.tr('wardrobe.form.type')),
                  _buildCategoryFields(cats, look),
                  AppTextField(
                    fieldKey: const Key('field_name'),
                    label: context.tr('wardrobe.form.name'),
                    hint: context.tr('wardrobe.form.name_hint'),
                    controller: _name,
                    textInputAction: TextInputAction.next,
                  ),
                  SectionHeader(context.tr('wardrobe.form.colors')),
                  _buildColors(),
                  SectionHeader(context.tr('wardrobe.form.pattern')),
                  ChoiceWrap<GarmentPattern>(
                    values: GarmentPattern.values,
                    selected: {?_pattern},
                    multi: false,
                    label: (v) => context.tr(v.labelKey),
                    onChanged: (s) => setState(() => _pattern = s.firstOrNull),
                  ),
                  SectionHeader(context.tr('wardrobe.form.seasons')),
                  ChoiceWrap<Season>(
                    values: Season.values,
                    selected: _seasons,
                    label: (v) => context.tr(v.labelKey),
                    onChanged: (s) => setState(() => _seasons = s),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Text(
                      context.tr('wardrobe.form.seasons_hint'),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  SectionHeader(context.tr('wardrobe.form.occasions')),
                  ChoiceWrap<Occasion>(
                    values: Occasion.values,
                    selected: _occasions,
                    label: (v) => context.tr(v.labelKey),
                    onChanged: (s) => setState(() => _occasions = s),
                  ),
                  SectionHeader(context.tr('wardrobe.form.details')),
                  AppTextField(
                    label: context.tr('wardrobe.form.brand'),
                    controller: _brand,
                    textInputAction: TextInputAction.next,
                  ),
                  AppTextField(
                    label: context.tr('wardrobe.form.size'),
                    // Kategoriye göre hangi bedenin yazılacağı açıklanır.
                    hint: context.tr('profile.size.${_sizeKind()}.hint'),
                    helper: context.tr('profile.size.${_sizeKind()}.help'),
                    controller: _size,
                    textInputAction: TextInputAction.next,
                  ),
                  _buildV2Details(),
                  _buildPrice(),
                  _buildPurchaseDate(),
                  if (!widget.isEdit) ...[
                    SectionHeader(context.tr('wardrobe.form.status')),
                    ChoiceWrap<GarmentStatus>(
                      values: GarmentStatus.values,
                      selected: {_status},
                      multi: false,
                      label: (v) => context.tr(v.labelKey),
                      onChanged: (s) =>
                          setState(() => _status = s.firstOrNull ?? _status),
                    ),
                    const SizedBox(height: AppSpacing.m),
                  ],
                  LocationDropdown(
                    value: _wardrobeId,
                    onChanged: (v) => setState(() => _wardrobeId = v),
                  ),
                  AppTextField(
                    label: context.tr('wardrobe.form.location'),
                    hint: context.tr('wardrobe.form.location_hint'),
                    controller: _location,
                  ),
                  SwitchListTile(
                    key: const Key('field_favorite'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.tr('common.favorite')),
                    value: _favorite,
                    onChanged: (v) => setState(() => _favorite = v),
                  ),
                  AppTextField(
                    label: context.tr('wardrobe.form.note'),
                    controller: _note,
                    maxLines: 3,
                  ),
                  const SizedBox(height: AppSpacing.m),
                ],
              ),
            ),
            // Kaydet her zaman görünür kalır (uzun formda kaybolmaz).
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
                child: AppButton(
                  key: const Key('garment_save'),
                  expand: true,
                  loading: _saving,
                  icon: Icons.check_rounded,
                  label: context.tr('common.save'),
                  onPressed: (_processing || _bgBusy) ? null : _save,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// V2 ayrıntıları: beden sistemi, malzeme ve kullanıcı doğrulamalı bakım
  /// etiketi (otomatik etiket okuma yok).
  Widget _buildV2Details() {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(context.tr('garment2.size_system'), style: t.bodySmall),
        Wrap(
          spacing: AppSpacing.xs,
          children: [
            for (final s in sizeSystems)
              ChoiceChip(
                key: Key('size_system_$s'),
                label: Text(s),
                selected: _sizeSystem == s,
                onSelected: (on) => setState(() => _sizeSystem = on ? s : null),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.m),
        Text(context.tr('garment2.material'), style: t.bodySmall),
        Wrap(
          key: const Key('field_material'),
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final m in [
              ...garmentMaterialKeys,
              // Eski serbest metin değer korunur (listeden seçilene dek).
              if (_material != null && !garmentMaterialKeys.contains(_material)) _material!,
            ])
              ChoiceChip(
                key: Key('material_$m'),
                label: Text(garmentMaterialKeys.contains(m)
                    ? context.tr('style2.material.$m')
                    : m),
                selected: _material == m,
                onSelected: (on) => setState(() => _material = on ? m : null),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.s),
        ListTile(
          key: const Key('field_care_label'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.local_laundry_service_outlined),
          title: Text(context.tr('care2.label')),
          subtitle: Text(_careSymbols.isEmpty && _careNote.text.trim().isEmpty
              ? context.tr('care2.no_label')
              : [
                  ..._careSymbols.map((s) => context.tr('care2.symbol.$s')),
                  if (_careNote.text.trim().isNotEmpty) _careNote.text.trim(),
                ].join(' · ')),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () async {
            final res = await showModalBottomSheet<(List<String>, String)>(
              context: context,
              isScrollControlled: true,
              showDragHandle: true,
              builder: (_) => CareLabelSheet(
                garment: GarmentModel(
                  id: '',
                  wardrobeId: '',
                  categoryId: '',
                  careSymbols: _careSymbols,
                  careNote: _careNote.text,
                ),
              ),
            );
            if (res == null) return;
            setState(() {
              _careSymbols = normalizeCareSymbols(res.$1);
              _careNote.text = res.$2;
            });
          },
        ),
      ],
    );
  }

  Widget _buildPreview(List<CategoryInfo> cats) {
    final p = AppTokens.of(context).palette;
    final t = Theme.of(context).textTheme;
    final bgSvc = ref.watch(backgroundRemovalServiceProvider);
    final path = _staged?.photo.filePath ?? widget.existing?.photo?.filePath;
    final slot = slotOf(cats, _categoryId ?? '');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: Stack(
              alignment: Alignment.center,
              children: [
                GarmentImage(
                  key: const Key('garment_preview'),
                  relativePath: _noPhoto && _staged == null ? null : path,
                  slot: slot,
                  radius: AppRadius.md,
                  fit: BoxFit.contain,
                  cacheWidth: 900,
                  semanticLabel: context.tr('wardrobe.photo.preview'),
                ),
                if (_processing || _bgBusy)
                  Positioned.fill(
                    child: ColoredBox(
                      color: p.surface.withValues(alpha: 0.7),
                      child: LoadingState(
                        message: context.tr(
                          _bgBusy
                              ? 'wardrobe.bg.working'
                              : 'wardrobe.photo.processing',
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (_noPhoto && _staged == null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.s),
            child: Text(
              context.tr('wardrobe.add.no_photo_selected'),
              textAlign: TextAlign.center,
              style: t.bodySmall,
            ),
          ),
        const SizedBox(height: AppSpacing.s),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: AppSpacing.s,
          runSpacing: AppSpacing.xs,
          children: [
            AppButton(
              kind: AppButtonKind.text,
              icon: Icons.photo_camera_outlined,
              label: context.tr('wardrobe.add.camera'),
              onPressed: _processing ? null : () => _pick(PhotoSource.camera),
            ),
            AppButton(
              kind: AppButtonKind.text,
              icon: Icons.photo_outlined,
              label: context.tr('wardrobe.add.gallery'),
              onPressed: _processing ? null : () => _pick(PhotoSource.gallery),
            ),
            if (_staged != null && _sourcePath != null)
              AppButton(
                key: const Key('crop_button'),
                kind: AppButtonKind.text,
                icon: Icons.crop_rotate_rounded,
                label: context.tr('wardrobe.photo.crop'),
                onPressed: _processing ? null : _crop,
              ),
          ],
        ),
        if (_staged != null)
          SwitchListTile(
            key: const Key('bg_toggle'),
            contentPadding: EdgeInsets.zero,
            title: Text(context.tr('wardrobe.bg.remove')),
            subtitle: Text(
              context.tr(
                bgSvc.available
                    ? 'wardrobe.bg.hint'
                    : 'wardrobe.bg.unavailable',
              ),
            ),
            value: _beforeBg != null,
            onChanged: (!bgSvc.available || _bgBusy || _processing)
                ? null
                : _toggleBackground,
          ),
      ],
    );
  }

  Widget _buildCategorySuggestions(List<CategoryInfo> cats) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('wardrobe.suggest.category'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.s,
            children: [
              for (final s in _catSuggestions)
                ActionChip(
                  key: Key('suggest_${s.categoryId}'),
                  avatar: const Icon(Icons.auto_fix_high_outlined, size: 18),
                  label: Text(categoryLabelById(context, cats, s.categoryId)),
                  onPressed: () => setState(() => _applyCategory(s.categoryId)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFields(List<CategoryInfo> cats, LookProfile look) {
    final ordered = orderCategoriesFor(cats, look);
    final tops = ordered.where((c) => c.isTopLevel).toList();
    final subs = ordered.where((c) => c.parentId == _categoryId).toList();
    final validTop = tops.any((c) => c.id == _categoryId) ? _categoryId : null;
    final validSub = subs.any((c) => c.id == _subcategoryId)
        ? _subcategoryId
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<String>(
          key: const Key('category_field'),
          initialValue: validTop,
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
                      child: Text(
                        categoryLabel(context, c),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
          ],
          validator: (v) =>
              v == null ? context.tr('wardrobe.form.category_required') : null,
          onChanged: (v) => setState(() {
            _categoryId = v;
            _subcategoryId = null;
          }),
        ),
        if (subs.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.m),
          DropdownButtonFormField<String?>(
            key: ValueKey('sub_${_categoryId}_$validSub'),
            initialValue: validSub,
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
            onChanged: (v) => setState(() => _subcategoryId = v),
          ),
        ],
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppButton(
            key: const Key('new_category'),
            kind: AppButtonKind.text,
            icon: Icons.add_rounded,
            label: context.tr('wardrobe.category.new'),
            onPressed: _newCategory,
          ),
        ),
      ],
    );
  }

  Widget _buildColors() {
    final t = Theme.of(context).textTheme;
    void toggle(String hex) => setState(() {
      final i = _colors.indexWhere((c) => c.toUpperCase() == hex.toUpperCase());
      if (i >= 0) {
        _colors = [..._colors]..removeAt(i);
      } else {
        _colors = [..._colors, hex];
      }
    });
    bool isSel(String hex) =>
        _colors.any((c) => c.toUpperCase() == hex.toUpperCase());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_suggestedColors.isNotEmpty) ...[
          Text(context.tr('wardrobe.suggest.colors'), style: t.bodySmall),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.s,
            runSpacing: AppSpacing.xs,
            children: [
              for (final h in _suggestedColors)
                FilterChip(
                  key: Key('suggested_color_$h'),
                  avatar: ColorDot(h, size: 18),
                  label: Text(context.tr('color.${nearestNamedColor(h)}')),
                  selected: isSel(h),
                  onSelected: (_) => toggle(h),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s),
        ],
        Wrap(
          spacing: AppSpacing.s,
          runSpacing: AppSpacing.xs,
          children: [
            for (final e in namedColors.entries)
              FilterChip(
                key: Key('color_${e.key}'),
                avatar: ColorDot(e.value, size: 18, label: ''),
                label: Text(context.tr('color.${e.key}')),
                selected: isSel(e.value),
                onSelected: (_) => toggle(e.value),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildPrice() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: AppTextField(
            fieldKey: const Key('field_price'),
            label: context.tr('wardrobe.form.price'),
            controller: _price,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            validator: (v) {
              if (v == null || v.trim().isEmpty) return null;
              return Money.parseMinor(v, _currency) == null
                  ? context.tr('wardrobe.form.price_invalid')
                  : null;
            },
          ),
        ),
        const SizedBox(width: AppSpacing.s),
        Expanded(
          flex: 2,
          child: DropdownButtonFormField<String>(
            key: const Key('field_currency'),
            initialValue: supportedCurrencies.contains(_currency)
                ? _currency
                : 'TRY',
            isExpanded: true,
            decoration: InputDecoration(
              labelText: context.tr('wardrobe.form.currency'),
            ),
            items: [
              for (final c in supportedCurrencies)
                DropdownMenuItem(value: c, child: Text(c)),
            ],
            onChanged: (v) => setState(() => _currency = v ?? _currency),
          ),
        ),
      ],
    );
  }

  Widget _buildPurchaseDate() {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final label = _purchaseDate == null
        ? context.tr('wardrobe.form.purchase_date_none')
        : DateFormat.yMMMd(locale).format(parseLocalDateKey(_purchaseDate!));
    return ListTile(
      key: const Key('field_purchase_date'),
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.event_outlined),
      title: Text(context.tr('wardrobe.form.purchase_date')),
      subtitle: Text(label),
      trailing: _purchaseDate == null
          ? null
          : IconButton(
              tooltip: context.tr('common.clear'),
              icon: const Icon(Icons.close_rounded),
              onPressed: () => setState(() => _purchaseDate = null),
            ),
      onTap: () async {
        final now = DateTime.now();
        final d = await showDatePicker(
          context: context,
          firstDate: DateTime(1970),
          lastDate: now,
          initialDate: _purchaseDate == null
              ? now
              : parseLocalDateKey(_purchaseDate!),
        );
        if (d != null) setState(() => _purchaseDate = localDateKey(d));
      },
    );
  }
}

class _SourcePanel extends StatelessWidget {
  const _SourcePanel({required this.onPick, required this.onNoPhoto});
  final ValueChanged<PhotoSource> onPick;
  final VoidCallback onNoPhoto;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return AppCard(
      key: const Key('source_panel'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(context.tr('wardrobe.add.choose_source'), style: t.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(context.tr('wardrobe.add.privacy_note'), style: t.bodySmall),
          const SizedBox(height: AppSpacing.m),
          AppButton(
            key: const Key('source_camera'),
            icon: Icons.photo_camera_outlined,
            label: context.tr('wardrobe.add.camera'),
            onPressed: () => onPick(PhotoSource.camera),
          ),
          const SizedBox(height: AppSpacing.s),
          AppButton(
            key: const Key('source_gallery'),
            kind: AppButtonKind.secondary,
            icon: Icons.photo_outlined,
            label: context.tr('wardrobe.add.gallery'),
            onPressed: () => onPick(PhotoSource.gallery),
          ),
          const SizedBox(height: AppSpacing.s),
          AppButton(
            key: const Key('source_no_photo'),
            kind: AppButtonKind.text,
            icon: Icons.edit_note_rounded,
            label: context.tr('wardrobe.add.no_photo'),
            onPressed: onNoPhoto,
          ),
        ],
      ),
    );
  }
}

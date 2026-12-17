import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/coming_soon_screen.dart';
import '../../../core/design_system/brand.dart';
import '../../../core/design_system/components.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/util/ids_and_dates.dart';
import '../../profile/data/user_prefs_repository.dart';
import '../../profile/presentation/style_widgets.dart';
import '../../wardrobe/data/wardrobe_repository.dart';
import '../data/shopping_repository.dart';
import '../domain/shopping_models.dart';

String formatMoney(BuildContext context, int minor, String currency) =>
    Money(minor, currency).format(context.l10n.languageCode);

class ShoppingScreen extends ConsumerWidget {
  const ShoppingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(shoppingItemsProvider);
    final reg = ref.watch(featureRegistryProvider);
    final analyze = reg.byId('shopping_analyze');
    return AppScaffold(
      title: context.tr('feature.shopping'),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('shop_add'),
        onPressed: () => context.push('/shopping/add'),
        icon: const Icon(Icons.add_rounded),
        label: Text(context.tr('feature.shopping_add')),
      ),
      body: items.when(
        loading: () => const LoadingState(),
        error: (_, _) =>
            ErrorState(onRetry: () => ref.invalidate(shoppingItemsProvider)),
        data: (list) {
          final open = sortOpen(list);
          final bought = list.where((i) => i.bought).toList();
          final budget = ShoppingBudget.of(list);
          return ListView(
            padding: const EdgeInsets.only(top: AppSpacing.s, bottom: 96),
            children: [
              _BudgetCard(budget: budget),
              const SizedBox(height: AppSpacing.s),
              FeatureCard(
                key: const Key('shop_analyze_card'),
                icon: AppIcon.of(analyze.iconToken),
                label: context.tr(analyze.labelKey),
                description: context.tr(analyze.descKey!),
                comingSoon: !reg.isAvailable(analyze.featureId),
                availability: reg.availabilityOf(analyze.featureId),
                photo: BrandPhotos.homeShoppingAnalyze,
                onTap: () => context.push(analyze.route),
              ),
              if (list.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.l),
                  child: EmptyState(
                    key: const Key('shop_empty'),
                    icon: Icons.shopping_bag_outlined,
                    photo: BrandPhotos.homeShopping,
                    title: context.tr('shop.empty.title'),
                    message: context.tr('shop.empty.body'),
                  ),
                ),
              if (open.isNotEmpty) ...[
                SectionHeader(context.tr('shop.to_buy', {'count': open.length})),
                for (final i in open) _ShoppingTile(item: i),
              ],
              if (bought.isNotEmpty) ...[
                SectionHeader(context.tr('shop.bought', {'count': bought.length})),
                for (final i in bought) _ShoppingTile(item: i),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({required this.budget});
  final ShoppingBudget budget;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return AppCard(
      key: const Key('shop_budget'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.tr('shop.budget'), style: t.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          if (!budget.hasAnyTotal)
            Text(context.tr(budget.openCount == 0
                ? 'shop.budget.empty'
                : 'shop.budget.no_prices'))
          else
            for (final e in budget.totalsByCurrency.entries)
              Text(formatMoney(context, e.value, e.key),
                  key: Key('shop_total_${e.key}'), style: t.headlineSmall),
          if (budget.unknownPriceCount > 0)
            Text(
              context.tr('shop.budget.unknown', {'count': budget.unknownPriceCount}),
              key: const Key('shop_unknown_count'),
              style: t.bodySmall,
            ),
        ],
      ),
    );
  }
}

class _ShoppingTile extends ConsumerWidget {
  const _ShoppingTile({required this.item});
  final ShoppingEntry item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(shoppingRepositoryProvider);
    final pal = AppTokens.of(context).palette;
    final price = item.hasPrice
        ? formatMoney(context, item.estPriceMinor!, item.currency!)
        : context.tr('shop.price_unknown');
    final meta = [
      context.tr(item.kind.labelKey),
      context.tr('shop.priority.${item.priority}'),
      price,
      if (item.transferred) context.tr('shop.transferred'),
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s),
      child: AppCard(
        key: Key('shop_item_${item.id}'),
        padding: EdgeInsets.zero,
        onTap: () => context.push('/shopping/item/${item.id}'),
        child: Row(
          children: [
            Checkbox(
              key: Key('shop_bought_${item.id}'),
              value: item.bought,
              semanticLabel: context.tr('shop.mark_bought'),
              onChanged: (v) => repo.setBought(item.id, v ?? false),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.name,
                        style: TextStyle(
                          decoration:
                              item.bought ? TextDecoration.lineThrough : null,
                          fontWeight: FontWeight.w600,
                        )),
                    Text(meta,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: pal.textSecondary)),
                  ],
                ),
              ),
            ),
            PopupMenuButton<String>(
              key: Key('shop_menu_${item.id}'),
              tooltip: context.tr('shop.actions'),
              onSelected: (v) async {
                switch (v) {
                  case 'analyze':
                    context.push('/shopping/analyze?item=${item.id}');
                  case 'closet':
                    context.go('/wardrobe/add?fromShopping=${item.id}');
                  case 'delete':
                    await repo.delete(item.id);
                    if (context.mounted) {
                      showAppSnack(context, context.tr('common.deleted'),
                          actionLabel: context.tr('common.undo'),
                          onAction: () => repo.restore(item.id));
                    }
                }
              },
              itemBuilder: (ctx) => [
                if (ref.read(featureRegistryProvider).isAvailable('shopping_analyze'))
                  PopupMenuItem(
                    key: Key('shop_analyze_${item.id}'),
                    value: 'analyze',
                    child: Text(ctx.tr('feature.shopping_analyze')),
                  ),
                PopupMenuItem(
                  value: 'closet',
                  enabled: !item.transferred,
                  child: Text(ctx.tr('shop.to_closet')),
                ),
                PopupMenuItem(value: 'delete', child: Text(ctx.tr('common.delete'))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ShoppingEditScreen extends ConsumerStatefulWidget {
  const ShoppingEditScreen({super.key, this.id});
  final String? id;
  @override
  ConsumerState<ShoppingEditScreen> createState() => _ShoppingEditScreenState();
}

class _ShoppingEditScreenState extends ConsumerState<ShoppingEditScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _price = TextEditingController();
  final _note = TextEditingController();
  ShoppingKind _kind = ShoppingKind.need;
  int _priority = 2;
  String? _categoryId;
  String _currency = 'TRY';
  ShoppingEntry? _original;
  bool _loading = true;
  bool _notFound = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await ref.read(userPrefsRepositoryProvider).get();
    _currency = prefs.currency;
    if (widget.id != null) {
      final e = await ref.read(shoppingRepositoryProvider).byId(widget.id!);
      if (e == null) {
        _notFound = true;
      } else {
        _original = e;
        _name.text = e.name;
        _kind = e.kind;
        _priority = e.priority;
        _categoryId = e.categoryId;
        _note.text = e.note ?? '';
        if (e.hasPrice) {
          _currency = e.currency!;
          _price.text = Money(e.estPriceMinor!, e.currency!).toInputString();
        }
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final minor = _price.text.trim().isEmpty
        ? null
        : Money.parseMinor(_price.text, _currency);
    final repo = ref.read(shoppingRepositoryProvider);
    final entry = ShoppingEntry(
      id: _original?.id ?? '',
      name: _name.text,
      kind: _kind,
      categoryId: _categoryId,
      estPriceMinor: minor,
      currency: minor == null ? null : _currency,
      priority: _priority,
      note: _note.text,
      bought: _original?.bought ?? false,
    );
    try {
      if (_original == null) {
        await repo.add(entry);
      } else {
        await repo.update(entry);
      }
      if (!mounted) return;
      showAppSnack(context, context.tr('common.saved'));
      context.pop();
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showAppSnack(context, context.tr('state.error.message'));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = context.tr(widget.id == null
        ? 'feature.shopping_add'
        : 'feature.shopping_item');
    if (_loading) return AppScaffold(title: title, body: const LoadingState());
    if (_notFound) {
      return AppScaffold(
        title: title,
        body: EmptyState(
          title: context.tr('state.not_found.title'),
          message: context.tr('shop.not_found'),
        ),
      );
    }
    final cats = (ref.watch(categoriesProvider).value ?? const [])
        .where((c) => c.isTopLevel)
        .toList();
    return AppScaffold(
      title: title,
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
          children: [
            AppTextField(
              fieldKey: const Key('shop_name'),
              label: context.tr('shop.name'),
              controller: _name,
              textInputAction: TextInputAction.next,
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? context.tr('common.required') : null,
            ),
            SegmentedButton<ShoppingKind>(
              key: const Key('shop_kind'),
              segments: [
                for (final k in ShoppingKind.values)
                  ButtonSegment(value: k, label: Text(context.tr(k.labelKey))),
              ],
              selected: {_kind},
              onSelectionChanged: (s) => setState(() => _kind = s.first),
            ),
            const SizedBox(height: AppSpacing.m),
            DropdownButtonFormField<String?>(
              key: const Key('shop_category'),
              initialValue: cats.any((c) => c.id == _categoryId) ? _categoryId : null,
              isExpanded: true,
              decoration: InputDecoration(
                  labelText:
                      '${context.tr('shop.category')} (${context.tr('common.optional')})'),
              items: [
                DropdownMenuItem(value: null, child: Text(context.tr('common.none'))),
                for (final c in cats)
                  DropdownMenuItem(value: c.id, child: Text(categoryLabel(context, c))),
              ],
              onChanged: (v) => setState(() => _categoryId = v),
            ),
            const SizedBox(height: AppSpacing.m),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: AppTextField(
                    fieldKey: const Key('shop_price'),
                    label:
                        '${context.tr('shop.est_price')} (${context.tr('common.optional')})',
                    controller: _price,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    validator: (v) => (v ?? '').trim().isEmpty ||
                            Money.parseMinor(v!, _currency) != null
                        ? null
                        : context.tr('shop.price_invalid'),
                  ),
                ),
                const SizedBox(width: AppSpacing.s),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    key: const Key('shop_currency'),
                    initialValue: _currency,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: context.tr('shop.currency')),
                    items: [
                      for (final c in {...supportedCurrencies, _currency})
                        DropdownMenuItem(value: c, child: Text(c)),
                    ],
                    onChanged: (v) => setState(() => _currency = v ?? _currency),
                  ),
                ),
              ],
            ),
            Text(context.tr('shop.priority'),
                style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            SegmentedButton<int>(
              key: const Key('shop_priority'),
              segments: [
                for (final p in const [1, 2, 3])
                  ButtonSegment(value: p, label: Text(context.tr('shop.priority.$p'))),
              ],
              selected: {_priority},
              onSelectionChanged: (s) => setState(() => _priority = s.first),
            ),
            const SizedBox(height: AppSpacing.m),
            AppTextField(
              fieldKey: const Key('shop_note'),
              label: '${context.tr('shop.note')} (${context.tr('common.optional')})',
              controller: _note,
              maxLines: 3,
            ),
            AppButton(
              key: const Key('shop_save'),
              expand: true,
              loading: _saving,
              label: context.tr('common.save'),
              onPressed: _save,
            ),
            if (_original != null && !_original!.transferred) ...[
              const SizedBox(height: AppSpacing.s),
              AppButton(
                key: const Key('shop_to_closet'),
                expand: true,
                kind: AppButtonKind.secondary,
                icon: Icons.checkroom_outlined,
                label: context.tr('shop.to_closet'),
                onPressed: () =>
                    context.go('/wardrobe/add?fromShopping=${_original!.id}'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

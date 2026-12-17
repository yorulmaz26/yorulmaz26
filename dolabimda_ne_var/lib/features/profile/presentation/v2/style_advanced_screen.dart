import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/components.dart';
import '../../../../core/localization/l10n.dart';
import '../../../outfits/data/advanced_context.dart';
import '../../../outfits/domain/advanced_engine.dart';
import '../../data/user_prefs_repository.dart';
import '../style_widgets.dart';

/// Gelişmiş stil profili — /profile/style/advanced.
/// Değişiklikler anında kaydedilir; öğrenme yalnız açık geri bildirimle olur.
class StyleAdvancedScreen extends ConsumerStatefulWidget {
  const StyleAdvancedScreen({super.key});

  @override
  ConsumerState<StyleAdvancedScreen> createState() => _StyleAdvancedState();
}

class _StyleAdvancedState extends ConsumerState<StyleAdvancedScreen> {
  final _city = TextEditingController();
  bool _cityInit = false;

  @override
  void dispose() {
    _city.dispose();
    super.dispose();
  }

  Future<void> _save(StylePrefs p) => ref.read(userPrefsRepositoryProvider).save(p);

  Widget _choice<T>(String keyPrefix, List<T> values, T selected,
          String Function(T) label, ValueChanged<T> onSelect) =>
      Wrap(
        spacing: AppSpacing.s,
        runSpacing: AppSpacing.xs,
        children: [
          for (final v in values)
            ChoiceChip(
              key: Key('${keyPrefix}_$v'),
              label: Text(label(v)),
              selected: selected == v,
              onSelected: (_) => onSelect(v),
            ),
        ],
      );

  Widget _materials(String keyPrefix, List<String> selected, List<String> blocked,
          ValueChanged<List<String>> onChanged) =>
      Wrap(
        spacing: AppSpacing.s,
        runSpacing: AppSpacing.xs,
        children: [
          for (final m in garmentMaterialKeys)
            FilterChip(
              key: Key('${keyPrefix}_$m'),
              label: Text(context.tr('style2.material.$m')),
              selected: selected.contains(m),
              onSelected: blocked.contains(m)
                  ? null
                  : (v) {
                      final next = [...selected];
                      v ? next.add(m) : next.remove(m);
                      onChanged(next);
                    },
            ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final prefsAsync = ref.watch(stylePrefsProvider);
    final fbCount = ref.watch(feedbackCountProvider).value ?? 0;
    return AppScaffold(
      title: context.tr('feature.profile_style_advanced'),
      body: prefsAsync.when(
        loading: () => const LoadingState(),
        error: (e, _) => ErrorState(onRetry: () => ref.invalidate(stylePrefsProvider)),
        data: (p) {
          if (!_cityInit) {
            _cityInit = true;
            _city.text = p.homeCity ?? '';
          }
          return ListView(
            key: const Key('style2_list'),
            padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
            children: [
              Text(context.tr('style2.intro'), style: t.bodyMedium),
              TextButton.icon(
                key: const Key('style2_basic'),
                icon: const Icon(Icons.palette_outlined),
                label: Text(context.tr('style2.edit_basic')),
                onPressed: () => context.push('/profile/style/basic'),
              ),
              SectionHeader(context.tr('style2.avoided_colors')),
              Text(context.tr('style2.avoided_colors.hint'), style: t.bodySmall),
              const SizedBox(height: AppSpacing.s),
              ColorChoiceWrap(
                selected: p.avoidedColors,
                onChanged: (v) => _save(p.copyWith(avoidedColors: v)),
              ),
              SectionHeader(context.tr('style2.fav_materials')),
              _materials('fav_mat', p.favoriteMaterials, p.avoidedMaterials,
                  (v) => _save(p.copyWith(favoriteMaterials: v))),
              SectionHeader(context.tr('style2.avoided_materials')),
              _materials('avoid_mat', p.avoidedMaterials, p.favoriteMaterials,
                  (v) => _save(p.copyWith(avoidedMaterials: v))),
              Text(context.tr('style2.materials.note'), style: t.bodySmall),
              SectionHeader(context.tr('style2.strictness')),
              for (final s in RuleStrictness.values)
                ListTile(
                  key: Key('strictness_${s.name}'),
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(p.ruleStrictness == s.name
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded),
                  title: Text(context.tr(s.labelKey)),
                  subtitle: Text(context.tr('style2.strictness.${s.name}.desc')),
                  onTap: () => _save(p.copyWith(ruleStrictness: s.name)),
                ),
              SectionHeader(context.tr('style2.learning')),
              SwitchListTile(
                key: const Key('style2_learning'),
                contentPadding: EdgeInsets.zero,
                title: Text(context.tr('style2.learning.toggle')),
                subtitle: Text(context.tr('style2.learning.desc')),
                value: p.learningEnabled,
                onChanged: (v) => _save(p.copyWith(learningEnabled: v)),
              ),
              Text(context.tr('style2.learning.count', {'n': fbCount}),
                  key: const Key('style2_fb_count'), style: t.bodySmall),
              const SizedBox(height: AppSpacing.s),
              AppButton(
                key: const Key('style2_reset'),
                kind: AppButtonKind.secondary,
                icon: Icons.restart_alt_rounded,
                label: context.tr('style2.reset'),
                onPressed: fbCount == 0
                    ? null
                    : () async {
                        final ok = await confirmDialog(context,
                            title: context.tr('style2.reset'),
                            message: context.tr('style2.reset.message'),
                            confirmLabel: context.tr('style2.reset.confirm'),
                            destructive: true);
                        if (!ok) return;
                        await ref.read(suggestionFeedbackRepositoryProvider).clearAll();
                        if (context.mounted) showAppSnack(context, context.tr('style2.reset.done'));
                      },
              ),
              SectionHeader(context.tr('style2.units')),
              Text(context.tr('style2.size_system'), style: t.labelLarge),
              _choice<String>('size_system', sizeSystems, p.sizeSystem ?? '',
                  (v) => v, (v) => _save(p.copyWith(sizeSystem: v))),
              const SizedBox(height: AppSpacing.s),
              Text(context.tr('style2.length_unit'), style: t.labelLarge),
              _choice<String>('length', const ['cm', 'in'], p.lengthUnit,
                  (v) => context.tr('style2.unit.$v'), (v) => _save(p.copyWith(lengthUnit: v))),
              const SizedBox(height: AppSpacing.s),
              Text(context.tr('style2.weight_unit'), style: t.labelLarge),
              _choice<String>('weight', const ['kg', 'lb'], p.weightUnit,
                  (v) => context.tr('style2.unit.$v'), (v) => _save(p.copyWith(weightUnit: v))),
              const SizedBox(height: AppSpacing.s),
              Text(context.tr('style2.temp_unit'), style: t.labelLarge),
              _choice<String>('temp', const ['c', 'f'], p.temperatureUnit,
                  (v) => context.tr('style2.unit.$v'), (v) => _save(p.copyWith(temperatureUnit: v))),
              SectionHeader(context.tr('style2.city')),
              AppTextField(
                fieldKey: const Key('style2_city'),
                label: context.tr('weather.city'),
                helper: context.tr('style2.city.hint'),
                controller: _city,
                textInputAction: TextInputAction.done,
              ),
              const SizedBox(height: AppSpacing.s),
              AppButton(
                key: const Key('style2_city_save'),
                kind: AppButtonKind.secondary,
                icon: Icons.check_rounded,
                label: context.tr('common.save'),
                onPressed: () async {
                  final c = _city.text.trim();
                  await _save(c.isEmpty
                      ? p.copyWith(clearHomeCity: true)
                      : p.copyWith(homeCity: c));
                  if (context.mounted) showAppSnack(context, context.tr('common.saved'));
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

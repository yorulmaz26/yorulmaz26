import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../flags/feature_registry.dart';
import '../localization/l10n.dart';
import 'app_tokens.dart';
import 'brand.dart';

export 'app_icon.dart';
export 'app_tokens.dart';

/// Ortak sayfa iskeleti: başlık, isteğe bağlı eylemler, maksimum içerik
/// genişliği ve güvenli alan. Tüm ekranlar bunu kullanır.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.title,
    required this.body,
    this.subtitle,
    this.actions = const [],
    this.floatingActionButton,
    this.showBack,
    this.bottom,
    this.padBody = true,
  });

  final String title;
  final String? subtitle;
  final Widget body;
  final List<Widget> actions;
  final Widget? floatingActionButton;
  final bool? showBack;
  final PreferredSizeWidget? bottom;
  final bool padBody;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: showBack ?? true,
        title: Semantics(
          header: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: theme.textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
        actions: actions,
        bottom: bottom,
      ),
      floatingActionButton: floatingActionButton,
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
            child: padBody
                ? Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.screenHorizontal),
                    child: body,
                  )
                : body,
          ),
        ),
      ),
    );
  }
}

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.m),
    this.color,
    this.semanticLabel,
    this.radius = AppRadius.md,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final String? semanticLabel;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final card = Card(
      color: color,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(
          color: AppTokens.of(context).palette.outline.withValues(alpha: 0.25),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
    if (semanticLabel == null) return card;
    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      excludeSemantics: true,
      child: card,
    );
  }
}

enum AppButtonKind { primary, secondary, text }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.kind = AppButtonKind.primary,
    this.expand = false,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonKind kind;
  final bool expand;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final cb = loading ? null : onPressed;
    final child = loading
        ? const SizedBox.square(
            dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
        : Text(label, textAlign: TextAlign.center);
    final Widget btn = switch (kind) {
      AppButtonKind.primary => icon == null
          ? FilledButton(onPressed: cb, child: child)
          : FilledButton.icon(onPressed: cb, icon: Icon(icon), label: child),
      AppButtonKind.secondary => icon == null
          ? OutlinedButton(onPressed: cb, child: child)
          : OutlinedButton.icon(onPressed: cb, icon: Icon(icon), label: child),
      AppButtonKind.text => icon == null
          ? TextButton(onPressed: cb, child: child)
          : TextButton.icon(onPressed: cb, icon: Icon(icon), label: child),
    };
    final semantic = Semantics(
      label: loading ? label : null,
      child: btn,
    );
    return expand ? SizedBox(width: double.infinity, child: semantic) : semantic;
  }
}

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.validator,
    this.keyboardType,
    this.obscure = false,
    this.maxLines = 1,
    this.textInputAction,
    this.onChanged,
    this.prefixIcon,
    this.suffix,
    this.autofillHints,
    this.inputFormatters,
    this.fieldKey,
    this.helper,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? helper;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final bool obscure;
  final int maxLines;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final IconData? prefixIcon;
  final Widget? suffix;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final Key? fieldKey;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.m),
      child: TextFormField(
        key: fieldKey,
        controller: controller,
        validator: validator,
        keyboardType: keyboardType,
        obscureText: obscure,
        maxLines: obscure ? 1 : maxLines,
        textInputAction: textInputAction,
        onChanged: onChanged,
        autofillHints: autofillHints,
        inputFormatters: inputFormatters,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          helperText: helper,
          helperMaxLines: 3,
          prefixIcon: prefixIcon == null ? null : Icon(prefixIcon),
          suffixIcon: suffix,
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.action});
  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.l, bottom: AppSpacing.s),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: Theme.of(context).textTheme.titleMedium),
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}

/// Kartın durum rozeti metni. "Yakında" yalnızca henüz yayınlanmamış
/// özellik içindir; kodu hazır olup sunucu/sağlayıcı bekleyen özellik
/// "Şu an kapalı", Premium gerektiren "Premium" gösterir (V3 sözleşmesi:
/// servis kesintisinde "Yakında" değil gerçek durum).
String availabilityBadgeText(BuildContext context, FeatureAvailability? a) =>
    switch (a) {
      FeatureAvailability.temporarilyUnavailable =>
        context.tr('common.unavailable_short'),
      FeatureAvailability.premiumRequired => context.tr('common.premium_badge'),
      _ => context.tr('common.coming_soon'),
    };

/// Durum rozeti ("Yakında" / "Şu an kapalı" / "Premium").
class ComingSoonBadge extends StatelessWidget {
  const ComingSoonBadge({super.key, this.availability});

  /// Boşsa "Yakında".
  final FeatureAvailability? availability;

  @override
  Widget build(BuildContext context) {
    final p = AppTokens.of(context).palette;
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s, vertical: AppSpacing.xxs),
      decoration: BoxDecoration(
        color: p.surfaceVariant,
        borderRadius: AppRadius.smAll,
        border: Border.all(color: p.outline.withValues(alpha: 0.5)),
      ),
      child: Text(
        availabilityBadgeText(context, availability),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context)
            .textTheme
            .labelSmall
            ?.copyWith(color: p.textPrimary),
      ),
    );
  }
}

/// Araç/modül kartı. Her durumda (aktif, yakında, geçici kapalı) AYNI ölçü.
class FeatureCard extends StatelessWidget {
  const FeatureCard({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.comingSoon = false,
    this.description,
    this.photo,
    this.availability,
  });

  /// Rozet metni için gerçek durum (yakında / şu an kapalı / premium).
  final FeatureAvailability? availability;

  final IconData icon;
  final String label;
  final String? description;

  /// Dekoratif küçük fotoğraf (simge kutusunun yerine; yakında ise kullanılmaz).
  final String? photo;
  final bool comingSoon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final p = tokens.palette;
    final t = Theme.of(context).textTheme;
    final semantic = comingSoon
        ? '$label, ${availabilityBadgeText(context, availability)}'
        : label;
    // Tüm durumlarda aynı ölçü; büyük yazı ölçeğinde taşmamak için yükseklik
    // alt sınırdır (1.0 ölçekte tam olarak featureCardHeight).
    return ConstrainedBox(
      constraints:
          const BoxConstraints(minHeight: AppSizes.featureCardHeight),
      child: AppCard(
        semanticLabel: semantic,
        onTap: onTap,
        padding: const EdgeInsets.all(AppSpacing.m - AppSpacing.xs),
        color: comingSoon ? p.background : p.surface,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (photo != null && !comingSoon)
                  BrandThumb(photo!, size: 40, radius: AppRadius.sm)
                else
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: comingSoon ? p.surfaceVariant : p.primaryContainer,
                      borderRadius: AppRadius.smAll,
                    ),
                    child: Icon(icon,
                        color: comingSoon ? p.textSecondary : p.onPrimaryContainer),
                  ),
                const SizedBox(width: AppSpacing.s),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: comingSoon
                        ? ComingSoonBadge(availability: availability)
                        : const SizedBox.shrink(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s),
            // Uzun (ör. Almanca/İspanyolca) etiket dar kartta iki satıra
            // kayarsa açıklama satırı gizlenir; kart ölçüsü sabit kalır ve
            // taşma olmaz (V3 regresyon matrisinde bulundu).
            LayoutBuilder(builder: (context, c) {
              final labelStyle =
                  t.titleSmall?.copyWith(fontWeight: FontWeight.w600);
              final showDesc = description != null &&
                  tokens.isDetailed &&
                  !_wraps(context, label, labelStyle, c.maxWidth);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: labelStyle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (showDesc)
                    Text(description!,
                        style: t.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}

bool _wraps(BuildContext context, String text, TextStyle? style, double maxW) {
  final tp = TextPainter(
    text: TextSpan(text: text, style: style),
    maxLines: 1,
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout(maxWidth: maxW);
  final r = tp.didExceedMaxLines;
  tp.dispose();
  return r;
}

// ───────────────────────── Durum görünümleri ─────────────────────────

class _StateView extends StatelessWidget {
  const _StateView({
    this.photo,
    required this.icon,
    required this.title,
    this.message,
    this.action,
    this.actionLabel,
    this.liveRegion = false,
  });

  final String? photo;
  final IconData icon;
  final String title;
  final String? message;
  final VoidCallback? action;
  final String? actionLabel;
  final bool liveRegion;

  @override
  Widget build(BuildContext context) {
    final p = AppTokens.of(context).palette;
    final t = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Semantics(
          liveRegion: liveRegion,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (photo != null)
                BrandPhoto(photo!, aspectRatio: 1, maxHeightFactor: 0.24)
              else
                Icon(icon, size: AppSizes.iconXl, color: p.textSecondary),
              const SizedBox(height: AppSpacing.m),
              Text(title, style: t.titleMedium, textAlign: TextAlign.center),
              if (message != null) ...[
                const SizedBox(height: AppSpacing.s),
                Text(message!,
                    style: t.bodyMedium?.copyWith(color: p.textSecondary),
                    textAlign: TextAlign.center),
              ],
              if (action != null && actionLabel != null) ...[
                const SizedBox(height: AppSpacing.l),
                AppButton(label: actionLabel!, onPressed: action),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class LoadingState extends StatelessWidget {
  const LoadingState({super.key, this.message});
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        label: message ?? context.tr('common.loading'),
        liveRegion: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.m),
              Text(message!),
            ],
          ],
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon = Icons.inbox_outlined,
    this.actionLabel,
    this.onAction,
    this.photo,
  });
  final String title;
  final String? message;
  final IconData icon;

  /// Dekoratif fotoğraf (simgenin yerine). Boş durumda kullanıcı verisi
  /// gibi görünen dolu dolap/kıyafet içermemeli.
  final String? photo;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => _StateView(
        photo: photo,
        icon: icon,
        title: title,
        message: message,
        action: onAction,
        actionLabel: actionLabel,
      );
}

class ErrorState extends StatelessWidget {
  const ErrorState({super.key, this.message, this.onRetry});
  final String? message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => _StateView(
        photo: BrandPhotos.stateError,
        icon: Icons.error_outline_rounded,
        title: context.tr('state.error.title'),
        message: message ?? context.tr('state.error.message'),
        action: onRetry,
        actionLabel: context.tr('common.retry'),
        liveRegion: true,
      );
}

class OfflineState extends StatelessWidget {
  const OfflineState({super.key, this.onRetry});
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => _StateView(
        photo: BrandPhotos.stateOffline,
        icon: Icons.cloud_off_rounded,
        title: context.tr('state.offline.title'),
        message: context.tr('state.offline.message'),
        action: onRetry,
        actionLabel: context.tr('common.retry'),
        liveRegion: true,
      );
}

class PermissionState extends StatelessWidget {
  const PermissionState({
    super.key,
    required this.purpose,
    this.onRequest,
  });
  final String purpose;
  final VoidCallback? onRequest;

  @override
  Widget build(BuildContext context) => _StateView(
        icon: Icons.lock_open_rounded,
        title: context.tr('state.permission.title'),
        message: purpose,
        action: onRequest,
        actionLabel: context.tr('state.permission.allow'),
      );
}

/// Özellik geçici olarak kapalıysa (teknik/servis kesintisi) gösterilir.
/// "Yakında" DEĞİL, gerçek durum mesajıdır.
class TemporarilyUnavailableState extends StatelessWidget {
  const TemporarilyUnavailableState({super.key});
  @override
  Widget build(BuildContext context) => _StateView(
        photo: BrandPhotos.stateUnavailable,
        icon: Icons.build_circle_outlined,
        title: context.tr('state.unavailable.title'),
        message: context.tr('state.unavailable.message'),
        liveRegion: true,
      );
}

/// Ekran okuyucuya kısa duyuru.
void announce(BuildContext context, String message) {
  final view = View.of(context);
  SemanticsService.sendAnnouncement(
      view, message, Directionality.of(context));
}

/// Ortak onay diyaloğu (silme vb.).
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
}) async {
  final res = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      final p = AppTokens.of(ctx).palette;
      return AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(ctx.tr('common.cancel')),
          ),
          FilledButton(
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: p.error, foregroundColor: p.onError)
                : null,
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );
  return res ?? false;
}

void showAppSnack(BuildContext context, String message,
    {String? actionLabel, VoidCallback? onAction}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      action: actionLabel == null
          ? null
          : SnackBarAction(label: actionLabel, onPressed: onAction ?? () {}),
    ));
}

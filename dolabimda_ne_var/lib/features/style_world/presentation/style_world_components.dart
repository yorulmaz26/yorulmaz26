// Stil Dünyası nihai yerleşim bileşenleri. V1 ÜRETİMİNDE GÖSTERİLMEZ:
// rotalar FeatureGate ile ComingSoonScreen'e düşer. Bu bileşenler kart oranı,
// aksiyon yerleri ve token kullanımını V1'de sabitlemek için test-only golden
// referanslarda gerçek boyutlarıyla çizilir (test/goldens/style_world_*).
// V2'de yalnızca veri/servis bağlanır; yerleşim değişmez.
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/components.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/util/ids_and_dates.dart';
import '../domain/social_models.dart';

/// Gönderi kartının medya oranı (sabit).
const double kPostMediaAspect = 4 / 5;

/// Gönderi kartı: avatar/kullanıcı, takip, medya, beğeni/yorum/paylaş/kaydet,
/// başlık/etiket, parça listesi, toplam fiyat ve "Kendi dolabımla oluştur".
/// Fiyat/beden/marka yoksa dürüst boş durum gösterilir.
class PostCard extends StatelessWidget {
  const PostCard({
    super.key,
    required this.post,
    required this.author,
    this.media,
    this.onRecreate,
  });

  final Post post;
  final SocialProfile author;

  /// Test/demo ortamında verilen medya görseli (üretimde ağ görseli).
  final Widget? media;
  final VoidCallback? onRecreate;

  @override
  Widget build(BuildContext context) {
    final p = AppTokens.of(context).palette;
    final t = Theme.of(context).textTheme;
    final total = post.totalPrice;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.m, vertical: AppSpacing.s),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: p.primaryContainer,
                  child: Text(
                    author.displayName.isEmpty ? '?' : author.displayName[0],
                    style: t.titleMedium?.copyWith(color: p.onPrimaryContainer),
                  ),
                ),
                const SizedBox(width: AppSpacing.s),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(author.displayName,
                          style: t.titleSmall, overflow: TextOverflow.ellipsis),
                      Text('@${author.handle}',
                          style: t.bodySmall, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                AppButton(
                  label: context.tr('sw.follow'),
                  kind: AppButtonKind.secondary,
                  onPressed: () {},
                ),
              ],
            ),
          ),
          AspectRatio(
            aspectRatio: kPostMediaAspect,
            child: media ??
                ColoredBox(
                  color: p.surfaceVariant,
                  child: Icon(Icons.image_outlined,
                      size: AppSizes.iconXl, color: p.textSecondary),
                ),
          ),
          Row(
            children: [
              IconButton(
                  tooltip: context.tr('sw.like'),
                  onPressed: () {},
                  icon: const Icon(Icons.favorite_border_rounded)),
              IconButton(
                  tooltip: context.tr('sw.comment'),
                  onPressed: () {},
                  icon: const Icon(Icons.mode_comment_outlined)),
              IconButton(
                  tooltip: context.tr('sw.share'),
                  onPressed: () {},
                  icon: const Icon(Icons.ios_share_rounded)),
              const Spacer(),
              IconButton(
                  tooltip: context.tr('sw.save'),
                  onPressed: () {},
                  icon: const Icon(Icons.bookmark_border_rounded)),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.m, 0, AppSpacing.m, AppSpacing.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (post.caption != null) Text(post.caption!, style: t.bodyMedium),
                if (post.tags.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    children: [
                      for (final tag in post.tags)
                        Text('#$tag',
                            style: t.bodySmall?.copyWith(color: p.secondary)),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.s),
                Text(context.tr('sw.items'), style: t.titleSmall),
                for (final i in post.items) _ItemRow(item: i),
                const Divider(),
                Row(
                  children: [
                    Expanded(
                        child: Text(context.tr('sw.total_price'),
                            style: t.bodyMedium)),
                    Text(
                      total == null
                          ? context.tr('sw.price_unknown')
                          : Money(total.minor, total.currency)
                              .format(context.l10n.languageCode),
                      style: t.titleSmall,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s),
                AppButton(
                  key: const Key('sw_recreate_cta'),
                  expand: true,
                  icon: Icons.checkroom_rounded,
                  label: context.tr('sw.recreate_cta'),
                  onPressed: onRecreate ?? () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item});
  final PostItemSnapshot item;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final price = item.priceMinor == null || item.currency == null
        ? context.tr('sw.price_unknown')
        : Money(item.priceMinor!, item.currency!)
            .format(context.l10n.languageCode);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name ?? context.tr(item.categoryKey),
                    style: t.bodyMedium, overflow: TextOverflow.ellipsis),
                Text(
                  '${item.brand ?? context.tr('sw.brand_unknown')} · '
                  '${item.size ?? context.tr('sw.size_unknown')}',
                  style: t.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Text(price, style: t.bodySmall),
        ],
      ),
    );
  }
}

/// Keşfet akışı iskeleti: üst alt sekmeler + arama + gönderi listesi.
class ExploreFeedLayout extends StatelessWidget {
  const ExploreFeedLayout({super.key, required this.cards});
  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: AppScaffold(
        title: context.tr('tab.style_world'),
        showBack: false,
        actions: [
          IconButton(
            tooltip: context.tr('feature.style_world_search'),
            onPressed: () {},
            icon: const Icon(Icons.search_rounded),
          ),
        ],
        bottom: TabBar(
          isScrollable: true,
          tabs: [
            Tab(text: context.tr('sw.tab.explore')),
            Tab(text: context.tr('feature.style_world_following')),
            Tab(text: context.tr('feature.style_world_trends')),
          ],
        ),
        body: ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
          itemCount: cards.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.m),
          itemBuilder: (_, i) => cards[i],
        ),
      ),
    );
  }
}

/// Paylaşım düzenleyicisi: yalnızca açıkça seçilen alanlar paylaşılır.
class PublishEditorLayout extends StatelessWidget {
  const PublishEditorLayout({super.key, this.preview});
  final Widget? preview;

  @override
  Widget build(BuildContext context) {
    final p = AppTokens.of(context).palette;
    final t = Theme.of(context).textTheme;
    return AppScaffold(
      title: context.tr('sw.publish.title'),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
        children: [
          AspectRatio(
            aspectRatio: kPostMediaAspect,
            child: ClipRRect(
              borderRadius: AppRadius.mdAll,
              child: preview ?? ColoredBox(color: p.surfaceVariant),
            ),
          ),
          SectionHeader(context.tr('sw.publish.fields')),
          for (final k in ['sw.field.photo', 'sw.field.brand', 'sw.field.price', 'sw.field.size'])
            SwitchListTile(
              value: k == 'sw.field.photo',
              onChanged: (_) {},
              title: Text(context.tr(k)),
            ),
          const SizedBox(height: AppSpacing.s),
          AppCard(
            color: p.surfaceVariant,
            child: Text(context.tr('sw.publish.copy_notice'), style: t.bodySmall),
          ),
          const SizedBox(height: AppSpacing.m),
          AppButton(
            expand: true,
            label: context.tr('sw.publish.button'),
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}

/// V3 marka profili yer tutucusu (nihai konum sabit).
class BrandPlaceholderCard extends StatelessWidget {
  const BrandPlaceholderCard({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return SizedBox(
      height: AppSizes.featureCardHeight,
      child: AppCard(
        child: Row(
          children: [
            Icon(AppIcon.of('brand'), size: AppSizes.iconL),
            const SizedBox(width: AppSpacing.m),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.tr('sw.brand.placeholder_title'), style: t.titleSmall),
                  Text(context.tr('sw.brand.placeholder_body'), style: t.bodySmall),
                ],
              ),
            ),
            const ComingSoonBadge(),
          ],
        ),
      ),
    );
  }
}

/// V3 affiliate açık beyan kartı (nihai konum: gönderi parçalarının üstü).
class AffiliateDisclosureCard extends StatelessWidget {
  const AffiliateDisclosureCard({super.key});

  @override
  Widget build(BuildContext context) {
    final p = AppTokens.of(context).palette;
    return AppCard(
      color: p.surfaceVariant,
      child: Row(
        children: [
          Icon(AppIcon.of('link'), color: p.textSecondary),
          const SizedBox(width: AppSpacing.s),
          Expanded(
            child: Text(context.tr('sw.affiliate.disclosure'),
                style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}

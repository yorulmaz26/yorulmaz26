// YALNIZCA TEST/DEMO: Stil Dünyası tasarım referansları için kurgusal veri.
// Üretim kodunda kullanılmaz; uygulama başlangıcında örnek gönderi, kullanıcı,
// oy, fiyat veya takipçi gösterilmez.
import 'package:dolabimda_ne_var/features/style_world/domain/social_models.dart';

final fixtureAuthor = const SocialProfile(
  uid: 'fixture-user-1',
  handle: 'ornek_kullanici',
  displayName: 'Örnek Kullanıcı',
);

final fixturePostFull = Post(
  id: 'fixture-post-1',
  authorUid: fixtureAuthor.uid,
  createdAtUtc: DateTime.utc(2026, 1, 1),
  caption: 'Hafta sonu için rahat bir kombin',
  tags: const ['hafta_sonu', 'rahat'],
  media: const [],
  items: const [
    PostItemSnapshot(snapshotId: 's1', categoryKey: 'cat.tops', name: 'Krem triko', brand: 'Marka A', size: 'M', priceMinor: 89990, currency: 'TRY', colorHex: '#EDE3D1'),
    PostItemSnapshot(snapshotId: 's2', categoryKey: 'cat.bottoms', name: 'Koyu kot', brand: 'Marka B', size: '38', priceMinor: 129990, currency: 'TRY', colorHex: '#1F2A44'),
  ],
);

/// Fiyat/marka/beden paylaşılmamış gönderi: dürüst boş durum referansı.
final fixturePostSparse = Post(
  id: 'fixture-post-2',
  authorUid: fixtureAuthor.uid,
  createdAtUtc: DateTime.utc(2026, 1, 2),
  media: const [],
  items: const [
    PostItemSnapshot(snapshotId: 's3', categoryKey: 'cat.dresses'),
    PostItemSnapshot(snapshotId: 's4', categoryKey: 'cat.shoes', priceMinor: 50000, currency: 'TRY'),
  ],
);

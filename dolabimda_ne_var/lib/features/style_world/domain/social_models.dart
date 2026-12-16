/// Stil Dünyası veri sözleşmeleri (DTO). V1'de yalnızca sözleşme ve test
/// fixture'ları vardır; üretimde sosyal okuma/yazma YAPILMAZ. V2'de
/// Firestore/Storage + backend işlevleri ile bağlanır.
///
/// Ortak kurallar: kimlikler UUID/UID; zamanlar sunucu zaman damgası (UTC);
/// `revision` iyimser eşzamanlılık için; `visibility` ve `moderationStatus`
/// her herkese açık içerikte zorunlu; fiyatlar minor units + ISO para birimi.
library;

enum Visibility { public, followers, private }

enum ModerationStatus { pending, approved, limited, removed }

/// Herkese açık profil. Özel dolap verisi (beden, fotoğraf, aile) içermez.
class SocialProfile {
  const SocialProfile({
    required this.uid,
    required this.handle,
    required this.displayName,
    this.avatarUrl,
    this.bio,
    this.visibility = Visibility.public,
    this.followerCount = 0,
    this.followingCount = 0,
    this.postCount = 0,
    this.verifiedAdult = false,
    this.revision = 1,
  });
  final String uid;
  final String handle;
  final String displayName;
  final String? avatarUrl;
  final String? bio;
  final Visibility visibility;
  // Sayaçlar yalnızca sunucu tarafından (transaction) güncellenir; istemci
  // değerine güvenilmez.
  final int followerCount;
  final int followingCount;
  final int postCount;
  final bool verifiedAdult;
  final int revision;
}

class PostMedia {
  const PostMedia({
    required this.id,
    required this.url,
    required this.width,
    required this.height,
    required this.mime,
    required this.bytes,
  });
  final String id;
  final String url; // kısa süreli yetkili URL (özel medya)
  final int width;
  final int height;
  final String mime;
  final int bytes;
}

/// Yayıncının AÇIKÇA seçtiği alanların kopyası. Özel garmentId'ye doğrudan
/// herkese açık erişim SAĞLAMAZ (yalnızca opak kopya kimliği).
class PostItemSnapshot {
  const PostItemSnapshot({
    required this.snapshotId,
    required this.categoryKey,
    this.name,
    this.colorHex,
    this.brand,
    this.priceMinor,
    this.currency,
    this.size,
    this.thumbnailUrl,
  });
  final String snapshotId;
  final String categoryKey;
  final String? name;
  final String? colorHex;
  final String? brand; // yoksa dürüst boş durum
  final int? priceMinor;
  final String? currency;
  final String? size;
  final String? thumbnailUrl;
}

class Post {
  const Post({
    required this.id,
    required this.authorUid,
    required this.createdAtUtc,
    required this.media,
    required this.items,
    this.caption,
    this.tags = const [],
    this.visibility = Visibility.public,
    this.moderationStatus = ModerationStatus.pending,
    this.likeCount = 0,
    this.commentCount = 0,
    this.saveCount = 0,
    this.remixOfPostId,
    this.revision = 1,
  });
  final String id;
  final String authorUid;
  final DateTime createdAtUtc;
  final List<PostMedia> media;
  final List<PostItemSnapshot> items;
  final String? caption;
  final List<String> tags;
  final Visibility visibility;
  final ModerationStatus moderationStatus;
  final int likeCount;
  final int commentCount;
  final int saveCount;
  final String? remixOfPostId;
  final int revision;

  /// Toplam fiyat yalnızca TÜM parçaların fiyatı aynı para biriminde biliniyorsa
  /// hesaplanır; aksi halde null (UI dürüst boş durum gösterir).
  ({int minor, String currency})? get totalPrice {
    if (items.isEmpty) return null;
    final cur = items.first.currency;
    if (cur == null) return null;
    var sum = 0;
    for (final i in items) {
      if (i.priceMinor == null || i.currency != cur) return null;
      sum += i.priceMinor!;
    }
    return (minor: sum, currency: cur);
  }
}

class Follow {
  const Follow({required this.followerUid, required this.followeeUid, required this.createdAtUtc});
  final String followerUid;
  final String followeeUid;
  final DateTime createdAtUtc;
}

class Like {
  const Like({required this.postId, required this.uid, required this.createdAtUtc});
  final String postId;
  final String uid;
  final DateTime createdAtUtc;
  /// Idempotency: aynı kullanıcı aynı gönderiyi bir kez beğenir.
  String get docId => '${postId}_$uid';
}

class Comment {
  const Comment({
    required this.id,
    required this.postId,
    required this.authorUid,
    required this.text,
    required this.createdAtUtc,
    this.moderationStatus = ModerationStatus.pending,
  });
  final String id;
  final String postId;
  final String authorUid;
  final String text;
  final DateTime createdAtUtc;
  final ModerationStatus moderationStatus;
}

class Collection {
  const Collection({required this.id, required this.ownerUid, required this.name, this.visibility = Visibility.private});
  final String id;
  final String ownerUid;
  final String name;
  final Visibility visibility;
}

class CollectionItem {
  const CollectionItem({required this.collectionId, required this.postId, required this.addedAtUtc});
  final String collectionId;
  final String postId;
  final DateTime addedAtUtc;
}

/// Kombin soy ağacı kenarı (yeniden oluşturma ilişkisi).
class RemixEdge {
  const RemixEdge({required this.parentPostId, required this.childPostId, required this.createdAtUtc});
  final String parentPostId;
  final String childPostId;
  final DateTime createdAtUtc;
}

/// "Gardırobumla Keşfet" sonucu: hesaplama cihazda/yetkili backend'de yapılır;
/// özel dolap içeriği gönderiye sızdırılmaz.
class MatchResult {
  const MatchResult({required this.postId, required this.matchedSlots, required this.missingSlots});
  final String postId;
  final List<String> matchedSlots;
  final List<String> missingSlots;
}

class Club {
  const Club({required this.id, required this.name, this.description, this.visibility = Visibility.public});
  final String id;
  final String name;
  final String? description;
  final Visibility visibility;
}

class ClubMembership {
  const ClubMembership({required this.clubId, required this.uid, this.role = 'member'});
  final String clubId;
  final String uid;
  final String role;
}

class AdviceRequest {
  const AdviceRequest({required this.id, required this.authorUid, required this.postId, required this.question});
  final String id;
  final String authorUid;
  final String postId;
  final String question;
}

class Collaboration {
  const Collaboration({required this.id, required this.ownerUid, required this.inviteeUid, this.postId});
  final String id;
  final String ownerUid;
  final String inviteeUid;
  final String? postId;
}

class ChallengeEntry {
  const ChallengeEntry({required this.challengeId, required this.postId, required this.uid});
  final String challengeId;
  final String postId;
  final String uid;
}

class Battle {
  const Battle({required this.id, required this.postAId, required this.postBId, required this.endsAtUtc});
  final String id;
  final String postAId;
  final String postBId;
  final DateTime endsAtUtc;
}

/// Oy, XP ve sayaçlar SATIN ALINAMAZ; yalnızca sunucu transaction'ı yazar.
class Vote {
  const Vote({required this.battleId, required this.uid, required this.choice});
  final String battleId;
  final String uid;
  final String choice; // a / b
  String get docId => '${battleId}_$uid';
}

class XPEvent {
  const XPEvent({required this.id, required this.uid, required this.kind, required this.points});
  final String id;
  final String uid;
  final String kind;
  final int points;
}

class Badge {
  const Badge({required this.id, required this.key});
  final String id;
  final String key;
}

enum ReportReason { harassment, bodyShaming, sexualContent, personalInfo, spam, copyright, other }

class Report {
  const Report({required this.id, required this.reporterUid, required this.targetType, required this.targetId, required this.reason});
  final String id;
  final String reporterUid;
  final String targetType; // post/comment/user
  final String targetId;
  final ReportReason reason;
}

class ModerationAction {
  const ModerationAction({required this.id, required this.moderatorUid, required this.targetId, required this.action, required this.atUtc});
  final String id;
  final String moderatorUid;
  final String targetId;
  final String action; // limit/remove/restore/warn/suspend
  final DateTime atUtc;
}

class Block {
  const Block({required this.blockerUid, required this.blockedUid});
  final String blockerUid;
  final String blockedUid;
}

class SocialNotification {
  const SocialNotification({required this.id, required this.uid, required this.kind, required this.refId});
  final String id;
  final String uid;
  final String kind;
  final String refId;
}

class CreatorStats {
  const CreatorStats({required this.uid, this.views = 0, this.saves = 0, this.remixes = 0});
  final String uid;
  final int views;
  final int saves;
  final int remixes;
}

// ───────────── V3 (yalnızca sözleşme; gerçek sağlayıcı varsa) ─────────────

class BrandProfile {
  const BrandProfile({required this.id, required this.name, this.verified = false});
  final String id;
  final String name;
  final bool verified;
}

class AffiliateLink {
  const AffiliateLink({required this.id, required this.postId, required this.url, required this.disclosureId});
  final String id;
  final String postId;
  final String url;
  final String disclosureId; // açık beyan zorunlu
}

class Disclosure {
  const Disclosure({required this.id, required this.textKey});
  final String id;
  final String textKey;
}

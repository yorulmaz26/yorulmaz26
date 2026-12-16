import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/social_models.dart';

/// Stil Dünyası servis sözleşmesi. V2'de Firestore + Cloud Functions ile
/// uygulanır (bkz. docs/v2-interfaces-and-migration.md). Hassas işlemler
/// (beğeni, takip, oy, XP, sayaçlar) yalnızca doğrulanmış backend üzerinden ve
/// idempotent transaction ile yapılır.
abstract class SocialRepository {
  Future<List<Post>> feed({String? cursor, int limit = 20});
  Future<List<Post>> following({String? cursor, int limit = 20});
  Future<Post?> post(String id);
  Future<SocialProfile?> profile(String uid);
  Future<String> publish(Post draft);
  Future<void> like(String postId);
  Future<void> unlike(String postId);
  Future<void> follow(String uid);
  Future<void> unfollow(String uid);
  Future<void> report(Report report);
  Future<void> block(String uid);
}

/// Sosyal üretim yazmaları ve çağrıları V1'de KAPALIDIR. Her çağrı hata verir;
/// böylece yanlışlıkla bir V2 API çağrısı yapılırsa sessizce sahte sonuç
/// dönmez (testlerde doğrulanır).
class SocialDisabledException implements Exception {
  const SocialDisabledException();
  @override
  String toString() => 'Stil Dünyası bu sürümde kullanıma kapalı';
}

class DisabledSocialRepository implements SocialRepository {
  const DisabledSocialRepository();
  Never _off() => throw const SocialDisabledException();
  @override
  Future<List<Post>> feed({String? cursor, int limit = 20}) async => _off();
  @override
  Future<List<Post>> following({String? cursor, int limit = 20}) async => _off();
  @override
  Future<Post?> post(String id) async => _off();
  @override
  Future<SocialProfile?> profile(String uid) async => _off();
  @override
  Future<String> publish(Post draft) async => _off();
  @override
  Future<void> like(String postId) async => _off();
  @override
  Future<void> unlike(String postId) async => _off();
  @override
  Future<void> follow(String uid) async => _off();
  @override
  Future<void> unfollow(String uid) async => _off();
  @override
  Future<void> report(Report report) async => _off();
  @override
  Future<void> block(String uid) async => _off();
}

final socialRepositoryProvider =
    Provider<SocialRepository>((ref) => const DisabledSocialRepository());

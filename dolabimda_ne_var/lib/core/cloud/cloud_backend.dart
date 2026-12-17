import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app_check.dart';

/// Sunucu çağrısı hatası. [code], Cloud Functions'ın döndürdüğü makine
/// kodudur (ör. `ai_not_configured`, `quota_exhausted`, `ai_consent_required`)
/// ya da istemci tarafı `cloud_not_configured` / `network`.
class CloudCallError implements Exception {
  const CloudCallError(this.code, {this.status, this.details});
  final String code;
  final String? status;
  final Object? details;

  /// Sağlayıcı kurulu değil: özellik dürüstçe "kullanılamıyor" gösterilir.
  bool get notConfigured => code.endsWith('_not_configured');
  @override
  String toString() => 'CloudCallError($code)';
}

/// Bulut arka ucu sözleşmesi (Firestore + callable fonksiyonlar). Testlerde
/// sahte uygulama verilir; derlemede Firebase yapılandırılmamışsa
/// [UnavailableCloudBackend] kullanılır ve hiçbir çağrı yapılmaz.
abstract class CloudBackend {
  bool get available;

  /// europe-west1 callable fonksiyonu çağırır.
  Future<Map<String, Object?>> call(String function, Map<String, Object?> data);

  /// Tek belge izleme (ör. `config/capabilities`, `users/{uid}`).
  Stream<Map<String, Object?>?> watchDoc(String path);

  /// Firestore örneği (senkron/aile/anket adaptörleri için); yoksa null.
  FirebaseFirestore? get firestore;
}

class UnavailableCloudBackend implements CloudBackend {
  const UnavailableCloudBackend();
  @override
  bool get available => false;
  @override
  Future<Map<String, Object?>> call(String function, Map<String, Object?> data) =>
      Future.error(const CloudCallError('cloud_not_configured'));
  @override
  Stream<Map<String, Object?>?> watchDoc(String path) => Stream.value(null);
  @override
  FirebaseFirestore? get firestore => null;
}

class FirebaseCloudBackend implements CloudBackend {
  FirebaseCloudBackend({FirebaseFunctions? functions, FirebaseFirestore? firestore})
      : _functions = functions ?? FirebaseFunctions.instanceFor(region: 'europe-west1'),
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFunctions _functions;
  final FirebaseFirestore _firestore;

  /// Firebase başlatıldıysa gerçek arka uç, değilse kullanılamaz arka uç.
  static CloudBackend createIfInitialized() {
    if (Firebase.apps.isEmpty) return const UnavailableCloudBackend();
    activateAppCheckOnce();
    return FirebaseCloudBackend();
  }

  @override
  bool get available => true;

  @override
  FirebaseFirestore? get firestore => _firestore;

  @override
  Future<Map<String, Object?>> call(String function, Map<String, Object?> data) async {
    try {
      final r = await _functions
          .httpsCallable(function, options: HttpsCallableOptions(timeout: const Duration(seconds: 90)))
          .call<Object?>(data);
      final v = r.data;
      return v is Map ? v.cast<String, Object?>() : <String, Object?>{'result': v};
    } on FirebaseFunctionsException catch (e) {
      // Sunucu, makine kodunu mesaj alanında döndürür (ör. ai_not_configured).
      throw CloudCallError(e.message ?? e.code, status: e.code, details: e.details);
    } on FirebaseException catch (e) {
      throw CloudCallError('network', status: e.code);
    }
  }

  @override
  Stream<Map<String, Object?>?> watchDoc(String path) =>
      _firestore.doc(path).snapshots().map((s) => s.data()?.cast<String, Object?>());
}

final cloudBackendProvider = Provider<CloudBackend>((ref) => const UnavailableCloudBackend());

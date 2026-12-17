import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dolabimda_ne_var/core/cloud/cloud_backend.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

/// Yalnız testte: callable çağrılarını kaydeden, Firestore için
/// fake_cloud_firestore kullanan bulut arka ucu. Yanıtlar test tarafından
/// verilir; verilmeyen fonksiyon `cloud_not_configured` hatası döner.
class FakeCloudBackend implements CloudBackend {
  FakeCloudBackend({FakeFirebaseFirestore? fs}) : fs = fs ?? FakeFirebaseFirestore();

  final FakeFirebaseFirestore fs;
  final calls = <(String, Map<String, Object?>)>[];
  final handlers = <String, Future<Map<String, Object?>> Function(Map<String, Object?>)>{};

  @override
  bool get available => true;

  @override
  FirebaseFirestore get firestore => fs;

  @override
  Future<Map<String, Object?>> call(String function, Map<String, Object?> data) {
    calls.add((function, data));
    final h = handlers[function];
    if (h == null) return Future.error(const CloudCallError('cloud_not_configured'));
    return h(data);
  }

  @override
  Stream<Map<String, Object?>?> watchDoc(String path) =>
      fs.doc(path).snapshots().map((s) => s.data()?.cast<String, Object?>());
}

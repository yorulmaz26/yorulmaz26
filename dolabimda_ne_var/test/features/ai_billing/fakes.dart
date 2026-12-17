import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dolabimda_ne_var/core/cloud/cloud_backend.dart';
import 'package:dolabimda_ne_var/features/ai_billing/data/ai_services.dart';
import 'package:dolabimda_ne_var/features/ai_billing/data/billing.dart';

/// Yanıtları/hataları ayarlanabilir sahte bulut arka ucu. Gerçek ağ yok.
class FakeCloudBackend implements CloudBackend {
  FakeCloudBackend({this.available = true});

  @override
  bool available;

  /// İşlev adı → yanıt üretici (Map döndürür ya da CloudCallError fırlatır).
  final handlers = <String, FutureOr<Map<String, Object?>> Function(Map<String, Object?> data)>{};
  final calls = <(String, Map<String, Object?>)>[];
  final docs = <String, Map<String, Object?>?>{};
  final docStreams = <String, StreamController<Map<String, Object?>?>>{};

  void reply(String fn, Map<String, Object?> r) => handlers[fn] = (_) => r;
  void fail(String fn, CloudCallError e) => handlers[fn] = (_) => throw e;

  int count(String fn) => calls.where((c) => c.$1 == fn).length;

  @override
  Future<Map<String, Object?>> call(String function, Map<String, Object?> data) async {
    calls.add((function, data));
    final h = handlers[function];
    if (h == null) throw CloudCallError('${function}_unhandled');
    return h(data);
  }

  @override
  Stream<Map<String, Object?>?> watchDoc(String path) {
    final c = docStreams[path];
    if (c != null) return c.stream;
    if (path == 'config/capabilities') {
      return Stream.value(const {'ai': true, 'tryOn': true, 'billing': true});
    }
    return Stream.value(docs[path]);
  }

  @override
  FirebaseFirestore? get firestore => null;
}

class FakeUploader implements TryOnUploader {
  final uploaded = <String>[];
  final deleted = <String>[];
  bool failUpload = false;

  @override
  Future<void> upload(String uid, String inputId, String localPath) async {
    if (failUpload) throw Exception('io');
    uploaded.add(inputId);
  }

  @override
  Future<void> delete(String uid, String inputId) async => deleted.add(inputId);
}

class FakeMirror implements ConsentMirror {
  final writes = <String>[];
  bool fail = false;
  @override
  Future<void> mirror(String uid, kind, bool granted) async {
    if (fail) throw Exception('offline');
    writes.add('$uid:${kind.key}:$granted');
  }
}

class FakeBillingGateway implements BillingGateway {
  FakeBillingGateway({this.available = true, List<StoreProduct>? products})
      : _products = products ??
            const [
              StoreProduct(
                  id: 'premium_monthly',
                  title: 'Premium (store)',
                  description: 'desc from store',
                  price: '₺49,99'),
            ];

  bool available;
  final List<StoreProduct> _products;
  final ctrl = StreamController<List<StorePurchase>>.broadcast();
  final bought = <String>[];
  final completed = <String>[];
  int restores = 0;

  @override
  Future<bool> isAvailable() async => available;
  @override
  Future<List<StoreProduct>> products(Set<String> ids) async =>
      _products.where((p) => ids.contains(p.id)).toList();
  @override
  Future<void> buy(StoreProduct p) async => bought.add(p.id);
  @override
  Future<void> restore() async => restores++;
  @override
  Future<void> complete(StorePurchase p) async => completed.add(p.productId);
  @override
  Stream<List<StorePurchase>> get purchases => ctrl.stream;
}

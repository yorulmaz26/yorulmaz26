import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../../../core/app_providers.dart';
import '../../../core/cloud/cloud_backend.dart';
import '../../../core/config/env.dart';
import '../../../core/entitlements/entitlements.dart';

/// Mağaza ürünü. Fiyat, deneme ve yenileme metni YALNIZ mağazadan gelir.
class StoreProduct {
  const StoreProduct({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    this.raw,
  });
  final String id;
  final String title;
  final String description;

  /// Mağazanın yerelleştirilmiş fiyat metni (ör. "₺49,99").
  final String price;
  final Object? raw;
}

enum StorePurchaseStatus { pending, purchased, restored, error, canceled }

class StorePurchase {
  const StorePurchase({
    required this.productId,
    required this.status,
    this.token,
    this.needsCompletion = false,
    this.raw,
  });
  final String productId;
  final StorePurchaseStatus status;

  /// Sunucu doğrulaması için satın alma belirteci (Android purchaseToken).
  final String? token;
  final bool needsCompletion;
  final Object? raw;
}

/// Mağaza köprüsü; testlerde sahte uygulama verilir.
abstract class BillingGateway {
  Future<bool> isAvailable();
  Future<List<StoreProduct>> products(Set<String> ids);
  Future<void> buy(StoreProduct p);
  Future<void> restore();
  Future<void> complete(StorePurchase p);
  Stream<List<StorePurchase>> get purchases;
}

class PluginBillingGateway implements BillingGateway {
  InAppPurchase get _iap => InAppPurchase.instance;

  @override
  Future<bool> isAvailable() async {
    try {
      return await _iap.isAvailable();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<List<StoreProduct>> products(Set<String> ids) async {
    if (ids.isEmpty) return const [];
    final r = await _iap.queryProductDetails(ids);
    return [
      for (final d in r.productDetails)
        StoreProduct(
          id: d.id,
          title: d.title,
          description: d.description,
          price: d.price,
          raw: d,
        ),
    ];
  }

  @override
  Future<void> buy(StoreProduct p) async {
    final d = p.raw;
    if (d is! ProductDetails) throw StateError('product');
    await _iap.buyNonConsumable(purchaseParam: PurchaseParam(productDetails: d));
  }

  @override
  Future<void> restore() => _iap.restorePurchases();

  @override
  Future<void> complete(StorePurchase p) async {
    final d = p.raw;
    if (d is PurchaseDetails && d.pendingCompletePurchase) {
      await _iap.completePurchase(d);
    }
  }

  @override
  Stream<List<StorePurchase>> get purchases => _iap.purchaseStream.map((list) => [
        for (final d in list)
          StorePurchase(
            productId: d.productID,
            status: switch (d.status) {
              PurchaseStatus.pending => StorePurchaseStatus.pending,
              PurchaseStatus.purchased => StorePurchaseStatus.purchased,
              PurchaseStatus.restored => StorePurchaseStatus.restored,
              PurchaseStatus.error => StorePurchaseStatus.error,
              PurchaseStatus.canceled => StorePurchaseStatus.canceled,
            },
            token: d.verificationData.serverVerificationData,
            needsCompletion: d.pendingCompletePurchase,
            raw: d,
          ),
      ]);
}

final billingGatewayProvider = Provider<BillingGateway>((ref) => PluginBillingGateway());

/// Sunucu hak kaydını yerel durum enumuna çevirir. `active == true` ise
/// (iptal edilmiş ama süresi dolmamış dahil) hak devam eder.
EntitlementStatus statusFromServer(Map<String, Object?> d) {
  final state = d['state'] is String ? d['state'] as String : '';
  if (d['active'] == true) {
    return state == 'grace' || state == 'in_grace_period'
        ? EntitlementStatus.grace
        : EntitlementStatus.active;
  }
  final s = parseEntitlementStatus(state);
  // Sunucu aktif demiyorsa hiçbir durum Premium vermez.
  return s == EntitlementStatus.active || s == EntitlementStatus.grace
      ? EntitlementStatus.expired
      : s;
}

EntitlementSnapshot? snapshotFromServer(Map<String, Object?> d, DateTime nowUtc) {
  final id = d['productId'];
  if (id is! String || id.isEmpty) return null;
  final exp = d['expiresAt'];
  return EntitlementSnapshot(
    productId: id,
    status: statusFromServer(d),
    expiresAt: switch (exp) {
      final String s => DateTime.tryParse(s)?.toUtc(),
      final DateTime t => t.toUtc(),
      final Timestamp t => t.toDate().toUtc(),
      _ => null,
    },
    verifiedAt: nowUtc,
  );
}

/// Premium ekranı durumu.
class PremiumState {
  const PremiumState({
    this.loading = true,
    this.storeAvailable = false,
    this.products = const [],
    this.pending = false,
    this.busy = false,
    this.error,
    this.message,
  });
  final bool loading;
  final bool storeAvailable;
  final List<StoreProduct> products;

  /// Mağaza ödemesi beklemede: Premium VERİLMEZ.
  final bool pending;
  final bool busy;
  final String? error;
  final String? message;

  PremiumState copyWith({
    bool? loading,
    bool? storeAvailable,
    List<StoreProduct>? products,
    bool? pending,
    bool? busy,
    String? error,
    String? message,
    bool clearError = false,
  }) =>
      PremiumState(
        loading: loading ?? this.loading,
        storeAvailable: storeAvailable ?? this.storeAvailable,
        products: products ?? this.products,
        pending: pending ?? this.pending,
        busy: busy ?? this.busy,
        error: clearError ? null : (error ?? this.error),
        message: clearError ? null : (message ?? this.message),
      );
}

/// Satın alma akışı: mağaza → sunucu doğrulaması (`verifyPurchase`) →
/// sunucunun yazdığı hak → yerel önbellek. İstemci, mağaza "satın alındı"
/// dese bile sunucu onayı olmadan Premium açmaz.
class PremiumController {
  PremiumController({
    required this.gateway,
    required this.backend,
    required this.entitlements,
    required this.productIds,
    required this.isGuest,
    required this.now,
    required this.onState,
  });

  final BillingGateway gateway;
  final CloudBackend backend;
  final EntitlementRepository entitlements;
  final List<String> productIds;
  final bool isGuest;
  final DateTime Function() now;
  final void Function(PremiumState) onState;

  PremiumState _s = const PremiumState();
  PremiumState get state => _s;
  StreamSubscription<List<StorePurchase>>? _sub;

  void _emit(PremiumState s) {
    _s = s;
    onState(s);
  }

  Future<void> init() async {
    _sub = gateway.purchases.listen(handle);
    if (productIds.isEmpty || !backend.available) {
      _emit(_s.copyWith(loading: false, storeAvailable: false));
      return;
    }
    final ok = await gateway.isAvailable();
    if (!ok) {
      _emit(_s.copyWith(loading: false, storeAvailable: false));
      return;
    }
    List<StoreProduct> ps;
    try {
      ps = await gateway.products(productIds.toSet());
    } catch (_) {
      ps = const [];
    }
    _emit(_s.copyWith(loading: false, storeAvailable: true, products: ps));
  }

  Future<void> buy(StoreProduct p) async {
    if (isGuest) {
      _emit(_s.copyWith(error: 'premium.err.sign_in'));
      return;
    }
    _emit(_s.copyWith(busy: true, clearError: true));
    try {
      await gateway.buy(p);
    } catch (_) {
      _emit(_s.copyWith(busy: false, error: 'premium.err.store'));
    }
  }

  Future<void> restore() async {
    if (isGuest) {
      _emit(_s.copyWith(error: 'premium.err.sign_in'));
      return;
    }
    _emit(_s.copyWith(busy: true, clearError: true));
    try {
      await gateway.restore();
      final r = await backend.call('restorePurchases', const {});
      final list = r['entitlements'];
      if (list is List) {
        for (final e in list) {
          if (e is Map) await _cache(e.cast<String, Object?>());
        }
      }
      _emit(_s.copyWith(busy: false, message: 'premium.restored'));
    } on CloudCallError catch (e) {
      _emit(_s.copyWith(busy: false, error: _errKey(e.code)));
    } catch (_) {
      _emit(_s.copyWith(busy: false, error: 'premium.err.store'));
    }
  }

  Future<void> handle(List<StorePurchase> updates) async {
    for (final u in updates) {
      switch (u.status) {
        case StorePurchaseStatus.pending:
          // Ödeme beklemede: hak yok, kullanıcıya bildirilir.
          _emit(_s.copyWith(pending: true, busy: false));
        case StorePurchaseStatus.canceled:
          _emit(_s.copyWith(busy: false, pending: false));
          if (u.needsCompletion) await gateway.complete(u);
        case StorePurchaseStatus.error:
          _emit(_s.copyWith(busy: false, pending: false, error: 'premium.err.store'));
          if (u.needsCompletion) await gateway.complete(u);
        case StorePurchaseStatus.purchased:
        case StorePurchaseStatus.restored:
          await _verify(u);
      }
    }
  }

  Future<void> _verify(StorePurchase u) async {
    final token = u.token;
    if (token == null || token.isEmpty) {
      _emit(_s.copyWith(busy: false, error: 'premium.err.verify'));
      return;
    }
    try {
      final r = await backend.call('verifyPurchase', {'purchaseToken': token});
      await _cache(r);
      // Sunucu kaydı aldıktan sonra mağaza işlemi tamamlanır (Play onayı
      // sunucuda acknowledge ile de yapılır).
      await gateway.complete(u);
      _emit(_s.copyWith(
        busy: false,
        pending: false,
        message: r['active'] == true ? 'premium.activated' : 'premium.not_active',
      ));
    } on CloudCallError catch (e) {
      // Doğrulanamayan satın alma tamamlanmaz; mağaza tekrar iletir.
      _emit(_s.copyWith(busy: false, error: _errKey(e.code)));
    }
  }

  Future<void> _cache(Map<String, Object?> d) async {
    final snap = snapshotFromServer(d, now().toUtc());
    if (snap != null) await entitlements.cacheServerState(snap, now().toUtc());
  }

  static String _errKey(String code) => switch (code) {
        'billing_not_configured' || 'cloud_not_configured' => 'premium.err.not_configured',
        'token_owned_by_other_account' => 'premium.err.other_account',
        'unknown_product' => 'premium.err.unknown_product',
        'sign_in_required' => 'premium.err.sign_in',
        'network' => 'premium.err.network',
        _ => 'premium.err.verify',
      };

  Future<void> dispose() async => _sub?.cancel();
}

/// Oturum açıkken sunucudaki hak belgelerini yerel önbelleğe aktarır.
final entitlementCloudSyncProvider = StreamProvider<int>((ref) {
  final backend = ref.watch(cloudBackendProvider);
  final s = ref.watch(sessionProvider);
  final fs = backend.firestore;
  if (s.isGuest || fs == null) return Stream.value(0);
  final repo = ref.watch(entitlementRepositoryProvider);
  final now = ref.watch(clockProvider);
  return fs.collection('users/${s.ownerId}/entitlements').snapshots().asyncMap((q) async {
    for (final d in q.docs) {
      final data = {...d.data(), 'productId': d.data()['productId'] ?? d.id};
      final snap = snapshotFromServer(data, now().toUtc());
      if (snap != null) await repo.cacheServerState(snap, now().toUtc());
    }
    return q.docs.length;
  });
});

List<String> configuredProductIds() => Env.premiumProductIds;

/// Play abonelik yönetimi bağlantısı (iptal/değişiklik mağazada yapılır).
Uri manageSubscriptionUri(String? productId, {bool ios = false}) => ios
    ? Uri.parse('https://apps.apple.com/account/subscriptions')
    : Uri.https('play.google.com', '/store/account/subscriptions', {
        'sku': ?productId,
        'package': 'com.magiclumos.dolabimda_ne_var',
      });

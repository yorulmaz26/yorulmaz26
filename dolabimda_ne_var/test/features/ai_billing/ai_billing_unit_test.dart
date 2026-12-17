import 'package:dolabimda_ne_var/core/cloud/cloud_backend.dart';
import 'package:dolabimda_ne_var/core/entitlements/entitlements.dart';
import 'package:dolabimda_ne_var/core/persistence/database.dart';
import 'package:dolabimda_ne_var/core/privacy/consents.dart';
import 'package:dolabimda_ne_var/features/ai_billing/data/ai_services.dart';
import 'package:dolabimda_ne_var/features/ai_billing/data/billing.dart';
import 'package:dolabimda_ne_var/features/ai_billing/domain/ai_models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';
import 'fakes.dart';

void main() {
  final now = DateTime.utc(2026, 12, 17, 10);
  late AppDatabase db;
  late ConsentRepository consents;
  late FakeCloudBackend backend;

  setUp(() {
    db = memoryDb();
    consents = ConsentRepository(db, 'u1', () => now);
    backend = FakeCloudBackend();
  });
  tearDown(() => db.close());

  Map<String, Object?> okAnswer(List<List<String>> outfits) => {
        'status': 'ok',
        'answer': {
          'reply': 'Şunu dene',
          'criteria': {'season': 'winter'},
          'outfits': [
            for (final o in outfits) {'garmentIds': o, 'reason': 'uyumlu'},
          ],
          'missingSuggestions': ['bej trençkot'],
        },
        'quota': {
          'remainingDay': 4,
          'remainingMonth': 29,
          'dayReset': '2026-12-18T00:00:00.000Z',
          'monthReset': '2027-01-01T00:00:00.000Z',
          'tier': 'free',
        },
      };

  group('stil sohbeti', () {
    StyleChatService svc({bool guest = false}) =>
        StyleChatService(backend: backend, consents: consents, isGuest: guest);

    test('AI rızası yoksa sunucu çağrılmaz, yerel yedeğe düşer', () async {
      backend.reply('styleChat', okAnswer([['g1']]));
      final r = await svc().ask('ne giysem', locale: 'tr', owned: {'g1'});
      expect(r.kind, ChatOutcomeKind.localFallback);
      expect(r.reason, FallbackReason.noConsent);
      expect(backend.calls, isEmpty);
    });

    test('misafir ve yapılandırılmamış arka uç sunucuya gitmez', () async {
      await consents.set(ConsentKind.ai, true);
      expect((await svc(guest: true).ask('x', locale: 'tr', owned: {})).reason,
          FallbackReason.signedOut);
      backend.available = false;
      expect((await svc().ask('x', locale: 'tr', owned: {})).reason,
          FallbackReason.notConfigured);
      expect(backend.calls, isEmpty);
    });

    test('rıza açıkken yalnız metin+dil gönderilir; yabancı kimlikler süzülür', () async {
      await consents.set(ConsentKind.ai, true);
      backend.reply('styleChat', okAnswer([
        ['g1', 'foreign', 'g2'],
        ['foreign2'], // tamamen yabancı: atılır
        ['g2', 'g1'], // aynı set: tekrar gösterilmez
      ]));
      final r = await svc().ask('  ne giysem  ', locale: 'tr', owned: {'g1', 'g2'});
      expect(r.kind, ChatOutcomeKind.remote);
      final sent = Map.of(backend.calls.single.$2);
      // Yeniden denemede çift ücretlendirmeyi önleyen tek kullanımlık istek kimliği.
      expect(sent.remove('requestId'), isA<String>().having((s) => s.length, 'len', greaterThanOrEqualTo(8)));
      expect(sent, {'text': 'ne giysem', 'locale': 'tr'});
      final a = r.answer!;
      expect(a.outfits, hasLength(1));
      expect(a.outfits.single.garmentIds, ['g1', 'g2']);
      expect(a.droppedIds, 2);
      expect(a.missingSuggestions, ['bej trençkot']);
      expect(r.quota!.remainingDay, 4);
      expect(r.quota!.remainingMonth, 29);
      expect(r.quota!.tier, 'free');
    });

    test('ai_not_configured, local_fallback ve kota bitişi dürüst yerel yedek verir', () async {
      await consents.set(ConsentKind.ai, true);
      backend.fail('styleChat', const CloudCallError('ai_not_configured', status: 'failed-precondition'));
      expect((await svc().ask('x', locale: 'tr', owned: {})).reason, FallbackReason.notConfigured);

      backend.reply('styleChat', {'status': 'local_fallback', 'reason': 'invalid_output'});
      final lf = await svc().ask('x', locale: 'tr', owned: {});
      expect(lf.kind, ChatOutcomeKind.localFallback);
      expect(lf.reason, FallbackReason.invalidAnswer);

      backend.fail(
          'styleChat',
          const CloudCallError('daily_limit', status: 'resource-exhausted', details: {
            'remainingDay': 0,
            'remainingMonth': 12,
            'dayReset': '2026-12-18T00:00:00.000Z',
          }));
      final q = await svc().ask('x', locale: 'tr', owned: {});
      expect(q.reason, FallbackReason.quotaExhausted);
      expect(q.quota!.exhausted, isTrue);
      expect(q.quota!.nextReset, DateTime.utc(2026, 12, 18));

      backend.fail('styleChat', const CloudCallError('network'));
      expect((await svc().ask('x', locale: 'tr', owned: {})).reason, FallbackReason.offline);
      backend.fail('styleChat', const CloudCallError('ai_temporarily_unavailable', status: 'unavailable'));
      expect((await svc().ask('x', locale: 'tr', owned: {})).reason,
          FallbackReason.temporarilyUnavailable);
    });

    test('kota ayrıştırma ve en yakın yenilenme', () {
      final q = QuotaInfo.parse({'remainingDay': 2, 'remainingMonth': 0,
          'dayReset': '2026-12-18T00:00:00Z', 'monthReset': '2027-01-01T00:00:00Z'})!;
      expect(q.exhausted, isTrue);
      expect(q.nextReset, DateTime.utc(2027, 1, 1));
      expect(QuotaInfo.parse('bogus'), isNull);
    });
  });

  group('sohbet geçmişi', () {
    test('kaydedilir ve fiziksel olarak silinir', () async {
      final repo = ChatHistoryRepository(db, 'u1', () => now);
      await repo.add('user', 'merhaba');
      await repo.add('assistant', 'selam');
      await ChatHistoryRepository(db, 'u2', () => now).add('user', 'başkası');
      expect(await repo.watch().first, hasLength(2));
      await repo.clear();
      expect(await repo.watch().first, isEmpty);
      expect(await db.select(db.aiChatMessages).get(), hasLength(1)); // yalnız u2
    });
  });

  group('rıza yansıtma', () {
    test('yerel kayıt önce yazılır, sonra users/{uid}.consents yansıtılır', () async {
      final m = FakeMirror();
      final c = CloudConsentController(consents, m, 'u1', false);
      expect(await c.set(ConsentKind.ai, true), isTrue);
      expect(await consents.isGranted(ConsentKind.ai), isTrue);
      expect(m.writes, ['u1:ai:true']);
      m.fail = true;
      expect(await c.set(ConsentKind.ai, false), isFalse);
      // Geri alma yerelde yine geçerli: sunucu işlemi istemciden başlatılmaz.
      expect(await consents.isGranted(ConsentKind.ai), isFalse);
    });
  });

  group('sanal deneme', () {
    late FakeUploader up;
    TryOnService svc({bool guest = false}) => TryOnService(
        backend: backend, uploader: up, consents: consents, ownerId: 'u1', isGuest: guest);
    setUp(() => up = FakeUploader());

    test('rıza yoksa fotoğraf yüklenmez, iş oluşmaz', () async {
      final r = await svc().start(garmentId: 'g1', photoPath: '/x.jpg');
      expect(r, isA<TryOnRefused>());
      expect((r as TryOnRefused).labelKey, 'tryon.err.consent');
      expect(up.uploaded, isEmpty);
      expect(backend.calls, isEmpty);
    });

    test('tryon_not_configured: girdi silinir, iş yok, hak kullanılmaz', () async {
      await consents.set(ConsentKind.tryOn, true);
      backend.fail('createTryOnJob', const CloudCallError('tryon_not_configured'));
      final r = await svc().start(garmentId: 'g1', photoPath: '/x.jpg');
      expect(r, isA<TryOnRefused>());
      expect((r as TryOnRefused).notConfigured, isTrue);
      expect(r.labelKey, 'tryon.err.not_configured');
      expect(up.deleted, up.uploaded);
      expect(up.deleted, hasLength(1));
    });

    test('başarılı başlatma, izleme, iptal', () async {
      await consents.set(ConsentKind.tryOn, true);
      backend.reply('createTryOnJob',
          {'jobId': 'j1', 'remainingMonth': 2, 'monthReset': '2027-01-01T00:00:00Z', 'retentionDays': 7});
      backend.reply('cancelTryOnJob', {'cancelled': true});
      backend.docs['users/u1/tryOnJobs/j1'] = {'status': 'cancelled', 'refunded': true};
      final r = await svc().start(garmentId: 'g1', photoPath: '/x.jpg') as TryOnStarted;
      expect(r.jobId, 'j1');
      expect(r.remainingMonth, 2);
      expect(r.retentionDays, 7);
      final call = backend.calls.single.$2;
      expect(call['garmentId'], 'g1');
      expect(call['profileKind'], 'adult');
      expect(call['inputId'], up.uploaded.single);
      expect(up.deleted, isEmpty);
      expect(await svc().cancel('j1'), isTrue);
      final v = await svc().watch('j1').first;
      expect(v!.status, TryOnStatus.cancelled);
      expect(v.refunded, isTrue);
    });
  });

  group('premium', () {
    late EntitlementRepository ents;
    late FakeBillingGateway gw;
    final states = <PremiumState>[];
    PremiumController ctl({bool guest = false, List<String> ids = const ['premium_monthly']}) =>
        PremiumController(
          gateway: gw,
          backend: backend,
          entitlements: ents,
          productIds: ids,
          isGuest: guest,
          now: () => now,
          onState: states.add,
        );
    Future<bool> premium() async => hasPremium(await ents.watch().first, now);

    setUp(() {
      ents = EntitlementRepository(db, 'u1');
      gw = FakeBillingGateway();
      states.clear();
    });

    test('ürün kimliği yoksa veya mağaza yoksa satış gösterilmez', () async {
      final c = ctl(ids: const []);
      await c.init();
      expect(c.state.storeAvailable, isFalse);
      gw.available = false;
      final c2 = ctl();
      await c2.init();
      expect(c2.state.storeAvailable, isFalse);
      expect(c2.state.products, isEmpty);
      await c.dispose();
      await c2.dispose();
    });

    test('fiyat yalnız mağazadan gelir', () async {
      final c = ctl();
      await c.init();
      expect(c.state.storeAvailable, isTrue);
      expect(c.state.products.single.price, '₺49,99');
      await c.dispose();
    });

    test('bekleyen ödeme Premium vermez ve sunucuya gitmez', () async {
      final c = ctl();
      await c.handle(const [
        StorePurchase(productId: 'premium_monthly', status: StorePurchaseStatus.pending, token: 't'),
      ]);
      expect(c.state.pending, isTrue);
      expect(await premium(), isFalse);
      expect(backend.count('verifyPurchase'), 0);
      expect(gw.completed, isEmpty);
    });

    test('Premium yalnız sunucu hakkı yazıldıktan sonra; sonra işlem tamamlanır', () async {
      final c = ctl();
      backend.reply('verifyPurchase', {
        'productId': 'premium_monthly',
        'state': 'active',
        'active': true,
        'expiresAt': '2027-01-17T10:00:00.000Z',
        'autoRenewing': true,
      });
      expect(await premium(), isFalse);
      await c.handle(const [
        StorePurchase(
            productId: 'premium_monthly',
            status: StorePurchaseStatus.purchased,
            token: 'tok',
            needsCompletion: true),
      ]);
      expect(backend.calls.single.$2, {'purchaseToken': 'tok'});
      expect(await premium(), isTrue);
      expect(gw.completed, ['premium_monthly']);
      expect(c.state.message, 'premium.activated');
    });

    test('doğrulanamayan satın alma Premium vermez ve tamamlanmaz', () async {
      final c = ctl();
      backend.fail('verifyPurchase', const CloudCallError('billing_not_configured'));
      await c.handle(const [
        StorePurchase(productId: 'premium_monthly', status: StorePurchaseStatus.purchased, token: 'tok'),
      ]);
      expect(await premium(), isFalse);
      expect(gw.completed, isEmpty);
      expect(c.state.error, 'premium.err.not_configured');

      backend.fail('verifyPurchase', const CloudCallError('token_owned_by_other_account'));
      await c.handle(const [
        StorePurchase(productId: 'premium_monthly', status: StorePurchaseStatus.purchased, token: 'tok'),
      ]);
      expect(c.state.error, 'premium.err.other_account');
      expect(await premium(), isFalse);
    });

    test('sunucu aktif olmayan durum dönerse Premium açılmaz', () async {
      final c = ctl();
      backend.reply('verifyPurchase', {
        'productId': 'premium_monthly',
        'state': 'active', // tutarsız: active=false baskındır
        'active': false,
        'expiresAt': '2027-01-17T10:00:00.000Z',
      });
      await c.handle(const [
        StorePurchase(productId: 'premium_monthly', status: StorePurchaseStatus.restored, token: 'tok'),
      ]);
      expect(await premium(), isFalse);
      expect(c.state.message, 'premium.not_active');
    });

    test('geri yükleme sunucu kayıtlarını önbelleğe alır; misafir yapamaz', () async {
      backend.reply('restorePurchases', {
        'entitlements': [
          {'productId': 'premium_monthly', 'state': 'canceled', 'active': true,
           'expiresAt': '2027-01-01T00:00:00Z'},
        ],
      });
      final g = ctl(guest: true);
      await g.restore();
      expect(g.state.error, 'premium.err.sign_in');
      expect(backend.calls, isEmpty);
      final c = ctl();
      await c.restore();
      expect(gw.restores, 1);
      expect(await premium(), isTrue); // iptal edildi ama süre sonuna kadar aktif
      expect(c.state.message, 'premium.restored');
    });

    test('statusFromServer: aktif değilse asla premium durumu', () {
      for (final st in ['active', 'in_grace_period', 'grace']) {
        final r = statusFromServer({'state': st, 'active': false});
        expect(r == EntitlementStatus.active || r == EntitlementStatus.grace, isFalse, reason: st);
      }
      expect(statusFromServer({'state': 'canceled', 'active': true}), EntitlementStatus.active);
    });
  });
}

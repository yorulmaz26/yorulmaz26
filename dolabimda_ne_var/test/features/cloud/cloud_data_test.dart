import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dolabimda_ne_var/core/cloud/capabilities_loader.dart';
import 'package:dolabimda_ne_var/core/cloud/cloud_backend.dart';
import 'package:dolabimda_ne_var/core/entitlements/entitlements.dart';
import 'package:dolabimda_ne_var/core/sync/firestore_sync_store.dart';
import 'package:dolabimda_ne_var/core/sync/sync_engine.dart';
import 'package:dolabimda_ne_var/features/cloud/data/cloud_common.dart';
import 'package:dolabimda_ne_var/features/cloud/data/couple_repository.dart';
import 'package:dolabimda_ne_var/features/cloud/data/family_repository.dart';
import 'package:dolabimda_ne_var/features/cloud/data/poll_repository.dart';
import 'package:dolabimda_ne_var/features/outfits/domain/outfit_models.dart';
import 'package:dolabimda_ne_var/features/outfits/domain/suggestion_engine.dart';
import 'package:dolabimda_ne_var/features/wardrobe/domain/wardrobe_models.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

const _kinds = ColumnKinds(bools: {'favorite', 'archived'}, dates: {'deleted_at', 'purchase_date'});

GarmentModel _g(String id, OutfitSlot slot, String hex) => GarmentModel(
      id: id,
      wardrobeId: 'w',
      categoryId: 'c.${slot.name}',
      name: id,
      colors: [hex],
    );

SuggestionCandidate _cand(List<(OutfitSlot, String)> parts) => SuggestionCandidate(
      pieces: [
        for (final (i, p) in parts.indexed) SuggestionPiece(p.$1, _g('g$i${p.$2}', p.$1, p.$2)),
      ],
      reasons: const [],
    );

void main() {
  group('Firestore dönüşümü', () {
    test('0/1 bool, ISO tarih Timestamp olur; updated_at gönderilmez', () {
      final w = encodeForFirestore({
        'id': 'a',
        'owner_id': 'u1',
        'favorite': 1,
        'archived': 0,
        'deleted_at': null,
        'purchase_date': '2026-03-04T05:06:07.000Z',
        'updated_at': '2026-01-01T00:00:00.000Z',
        'revision': 3,
      }, _kinds, 'op-1');
      expect(w['favorite'], isTrue);
      expect(w['archived'], isFalse);
      expect(w['deletedAt'], isNull);
      expect(w['purchaseDate'], isA<Timestamp>());
      expect((w['purchaseDate']! as Timestamp).toDate().toUtc(), DateTime.utc(2026, 3, 4, 5, 6, 7));
      expect(w.containsKey('updatedAt'), isFalse);
      expect(w.containsKey('updated_at'), isFalse);
      expect(w['opId'], 'op-1');
      expect(w['ownerId'], 'u1');
    });

    test('Timestamp ISO UTC metne döner, bool bool kalır', () {
      final local = decodeFromFirestore({
        'id': 'a',
        'favorite': true,
        'deletedAt': Timestamp.fromDate(DateTime.utc(2026, 5, 6, 7, 8, 9)),
        'opId': 'x',
      });
      expect(local['favorite'], isTrue);
      expect(local['deleted_at'], '2026-05-06T07:08:09.000Z');
      expect(DateTime.parse(local['deleted_at']! as String).isUtc, isTrue);
    });

    test('gidiş-dönüş tarihi korur', () {
      final w = encodeForFirestore({'id': 'a', 'deleted_at': '2026-07-01T10:00:00.000Z'}, _kinds, 'o');
      expect(decodeFromFirestore(w)['deleted_at'], '2026-07-01T10:00:00.000Z');
    });
  });

  group('FirestoreSyncStore', () {
    late FakeFirebaseFirestore fs;
    late FirestoreSyncStore store;
    setUp(() {
      fs = FakeFirebaseFirestore();
      store = FirestoreSyncStore(fs, 'u1', const {'garments': _kinds}, pageSize: 2);
    });

    Map<String, Object?> row(int rev, {String name = 'n'}) =>
        {'id': 'g1', 'owner_id': 'u1', 'revision': rev, 'name': name, 'favorite': 1, 'deleted_at': null};

    test('yazar, sunucu zamanı ekler, okur', () async {
      await store.put('garments', 'g1', row(1), expectedRevision: 0, opId: 'op1');
      final raw = (await fs.doc('users/u1/garments/g1').get()).data()!;
      expect(raw['updatedAt'], isA<Timestamp>());
      expect(raw['favorite'], isTrue);
      final d = await store.get('garments', 'g1');
      expect(d!.data['name'], 'n');
      expect(d.data['favorite'], isTrue);
      expect(d.serverTime, isNotNull);
    });

    test('aynı opId tekrarında hiçbir şey değişmez', () async {
      await store.put('garments', 'g1', row(1), expectedRevision: 0, opId: 'op1');
      await store.put('garments', 'g1', row(1, name: 'changed'), expectedRevision: 0, opId: 'op1');
      expect((await store.get('garments', 'g1'))!.data['name'], 'n');
    });

    test('revizyon uyuşmazsa RevisionConflict', () async {
      await store.put('garments', 'g1', row(2), expectedRevision: 0, opId: 'op1');
      await expectLater(
        store.put('garments', 'g1', row(2, name: 'x'), expectedRevision: 1, opId: 'op2'),
        throwsA(isA<RevisionConflict>()),
      );
      await store.put('garments', 'g1', row(3, name: 'y'), expectedRevision: 2, opId: 'op3');
      expect((await store.get('garments', 'g1'))!.data['name'], 'y');
    });

    test('changedSince sayfalayarak hepsini ve sonrasını döner', () async {
      for (var i = 0; i < 5; i++) {
        await fs.doc('users/u1/garments/g$i').set({
          'id': 'g$i',
          'revision': 1,
          'updatedAt': Timestamp.fromDate(DateTime.utc(2026, 1, 1 + i)),
        });
      }
      final all = await store.changedSince('garments', null);
      expect(all.map((d) => d.data['id']), ['g0', 'g1', 'g2', 'g3', 'g4']);
      final later = await store.changedSince('garments', DateTime.utc(2026, 1, 3));
      expect(later.map((d) => d.data['id']), ['g3', 'g4']);
    });

    test('aynı sunucu zamanlı belgeler sayfa sınırında atlanmaz', () async {
      final ts = Timestamp.fromDate(DateTime.utc(2026, 2, 1));
      for (var i = 0; i < 5; i++) {
        await fs.doc('users/u1/garments/s$i').set({'id': 's$i', 'revision': 1, 'updatedAt': ts});
      }
      final all = await store.changedSince('garments', null);
      expect(all.map((d) => d.data['id']).toSet(), {'s0', 's1', 's2', 's3', 's4'});
      expect(all.length, 5);
    });

    test('başka kullanıcının yolu okunmaz', () async {
      await fs.doc('users/u2/garments/g1').set({'id': 'g1', 'revision': 1});
      expect(await store.get('garments', 'g1'), isNull);
    });
  });

  group('sunucu hak belgesi', () {
    test('aktif + grace', () {
      expect(entitlementFromServer('p', {'active': true, 'state': 'active'}).status, EntitlementStatus.active);
      expect(entitlementFromServer('p', {'active': true, 'state': 'grace'}).status, EntitlementStatus.grace);
      expect(entitlementFromServer('p', {'active': true, 'state': 'canceled'}).status, EntitlementStatus.active);
    });
    test('sunucu aktif demiyorsa aktif önbelleğe alınmaz', () {
      expect(entitlementFromServer('p', {'active': false, 'state': 'active'}).status, EntitlementStatus.expired);
      expect(entitlementFromServer('p', {'active': false, 'state': 'on_hold'}).status, EntitlementStatus.onHold);
      expect(entitlementFromServer('p', const {}).status, isNot(EntitlementStatus.active));
    });
    test('bitiş zamanı Timestamp/metin', () {
      final t = DateTime.utc(2027, 1, 1);
      expect(entitlementFromServer('p', {'expiresAt': Timestamp.fromDate(t)}).expiresAt, t);
      expect(entitlementFromServer('p', {'expiresAt': '2027-01-01T00:00:00Z'}).expiresAt, t);
    });
  });

  group('hata eşleme', () {
    test('bilinen kodlar', () {
      expect(cloudErrorKey(const CloudCallError('cloud_not_configured')), 'cloud.error.not_configured');
      expect(cloudErrorKey(const CloudCallError('family_full')), 'cloud.error.family_full');
      expect(cloudErrorKey(const CloudCallError('transfer_ownership_first')), 'cloud.error.transfer_first');
      expect(cloudErrorKey(const CloudCallError('invalid_token')), 'cloud.error.invitation_invalid');
      expect(cloudErrorKey(const CloudCallError('network', status: 'unavailable')), 'cloud.error.offline');
      expect(cloudErrorKey(FirebaseException(plugin: 'x', code: 'permission-denied')), 'cloud.error.not_allowed');
      expect(cloudErrorKey(StateError('?')), 'cloud.error.generic');
      expect(cloudErrorKey(const CloudCallError('weird')), 'cloud.error.generic');
    });
  });

  group('aile', () {
    test('davet belirteci bağlantıdan veya çıplak', () {
      const tok = 'abcdefghijklmnopqrstuvwx_-12';
      expect(FamilyRepository.tokenFrom('dolabimda://app/profile/family?invite=$tok'), tok);
      expect(FamilyRepository.tokenFrom('  $tok '), tok);
      expect(FamilyRepository.tokenFrom('short'), isNull);
      expect(FamilyRepository.tokenFrom('https://x.y/?invite=bad token!'), isNull);
    });

    test('yetki kuralları sunucuyla aynı', () {
      expect(canInviteRole('owner', 'admin', 'family'), isTrue);
      expect(canInviteRole('admin', 'member', 'family'), isTrue);
      expect(canInviteRole('admin', 'admin', 'family'), isFalse);
      expect(canInviteRole('member', 'member', 'family'), isFalse);
      expect(canInviteRole('owner', 'owner', 'family'), isFalse);
      expect(canInviteRole('owner', 'member', 'couple'), isTrue);
      expect(canInviteRole('owner', 'viewer', 'couple'), isFalse);
      expect(canRemoveMember('owner', 'admin'), isTrue);
      expect(canRemoveMember('owner', 'owner'), isFalse);
      expect(canRemoveMember('admin', 'member'), isTrue);
      expect(canRemoveMember('admin', 'admin'), isFalse);
      expect(canRemoveMember('member', 'viewer'), isFalse);
    });

    test('belge çözümleme ve çift durumu', () {
      final f = FamilyInfo.fromDoc('f1', {
        'kind': 'couple',
        'ownerId': 'a',
        'members': {'a': 'owner', 'b': 'member'},
        'consents': {'a': true, 'b': true},
      })!;
      expect(f.isCouple, isTrue);
      expect(f.roleOf('b'), 'member');
      expect(f.coupleOpen, isTrue);
      final closed = FamilyInfo.fromDoc('f1', {
        'kind': 'couple',
        'ownerId': 'a',
        'members': {'a': 'owner', 'b': 'member'},
        'consents': {'a': true},
      })!;
      expect(closed.coupleOpen, isFalse);
      expect(FamilyInfo.fromDoc('f1', null), isNull);
    });
  });

  group('çift', () {
    test('paylaşım snapshot’ı özel alan içermez', () {
      final g = GarmentModel(
        id: 'g',
        wardrobeId: 'w',
        categoryId: 'c',
        name: 'Gömlek',
        colors: const ['#FFFFFF', '#000000', '#111111', '#222222', '#333333'],
        brand: 'Marka',
        priceMinor: 1000,
        currency: 'TRY',
        location: 'dolap',
        note: 'özel',
        seasons: const {Season.summer},
      );
      final s = garmentShareSnapshot(g, OutfitSlot.top);
      expect(s.keys.toSet(), {'name', 'slot', 'colors', 'seasons', 'occasions'});
      expect((s['colors']! as List).length, 4);
      final back = SharedGarment(docId: 'd', ownerId: 'o', refId: 'g', snapshot: s).toModel();
      expect(back.colors.first, '#FFFFFF');
      expect(back.seasons, {Season.summer});
      expect(partnerSlotMap[back.categoryId], OutfitSlot.top);
    });

    test('eşleştirme renk kuralına uyar, her partner kombini bir kez', () {
      final mine = [
        _cand([(OutfitSlot.top, '#FFFFFF'), (OutfitSlot.bottom, '#000000')]),
        _cand([(OutfitSlot.top, '#808080'), (OutfitSlot.bottom, '#000000')]),
      ];
      final partner = [
        _cand([(OutfitSlot.top, '#FFFFFF'), (OutfitSlot.bottom, '#1A1A1A')]),
      ];
      final pairs = pairCoupleOutfits(mine, partner);
      expect(pairs.length, 1);
      expect(identical(pairs.single.partner, partner.single), isTrue);
      expect(pairCoupleOutfits(mine, const []), isEmpty);
    });

    test('paylaşım deposu: yaz, izle, geri al', () async {
      final fs = FakeFirebaseFirestore();
      final repo = CoupleShareRepository(fs, 'a');
      await repo.share('f1', _g('g1', OutfitSlot.top, '#FFFFFF'), OutfitSlot.top);
      final raw = (await fs.doc('families/f1/shared/a_g1').get()).data()!;
      expect(raw['ownerId'], 'a');
      expect(raw['kind'], 'garment');
      expect(raw['refId'], 'g1');
      expect(raw['createdAt'], isA<Timestamp>());
      expect((await repo.watch('f1').first).single.name, 'g1');
      await repo.unshare('f1', 'g1');
      expect(await repo.watch('f1').first, isEmpty);
    });
  });

  group('anket', () {
    final now = DateTime.utc(2026, 12, 1);
    test('taslak doğrulama', () {
      String? v({String t = 'Hangisi?', int n = 2, List<String> inv = const ['b'], Duration d = const Duration(days: 3)}) =>
          validatePollDraft(title: t, optionCount: n, invitees: inv, ownerUid: 'a', duration: d);
      expect(v(), isNull);
      expect(v(t: ' '), 'poll.error.title');
      expect(v(t: 'x' * 121), 'poll.error.title');
      expect(v(n: 1), 'poll.error.options');
      expect(v(n: 5), 'poll.error.options');
      expect(v(inv: const []), 'poll.error.invitees');
      expect(v(inv: const ['a']), 'poll.error.invitees');
      expect(v(d: const Duration(days: 14)), 'poll.error.duration');
    });

    test('seçenek yalnız ad/yuva/renk taşır', () {
      final o = OutfitView(id: 'o1', name: ' Cuma ', items: [
        OutfitItemView(
          id: 'i',
          slot: OutfitSlot.top,
          position: 0,
          snapshot: const OutfitSnapshot(name: 'Gömlek', colors: ['#FFFFFF'], thumbPath: '/özel/foto.jpg'),
        ),
      ]);
      final opt = pollOptionFromOutfit(o);
      expect(opt['label'], 'Cuma');
      expect(opt.toString(), isNot(contains('foto')));
      expect((opt['pieces']! as List).single, {'slot': 'top', 'name': 'Gömlek', 'color': '#FFFFFF'});
    });

    test('oluştur, oy ver, kapat (kural alanlarıyla)', () async {
      final fs = FakeFirebaseFirestore();
      final repo = PollRepository(fs, 'a', () => now);
      final id = await repo.create(
        title: 'Hangisi?',
        outfits: const [
          OutfitView(id: 'o1', name: 'Bir', items: []),
          OutfitView(id: 'o2', name: 'İki', items: []),
        ],
        invitees: const ['b'],
        anonymous: true,
        duration: const Duration(days: 3),
      );
      final d = (await fs.doc('polls/$id').get()).data()!;
      expect(d['ownerId'], 'a');
      expect(d['closed'], isFalse);
      expect(d['anonymous'], isTrue);
      expect((d['expiresAt'] as Timestamp).toDate().toUtc(), now.add(const Duration(days: 3)));
      expect((await repo.watchMine().first).single.id, id);

      final voter = PollRepository(fs, 'b', () => now);
      expect((await voter.watchInvited().first).single.id, id);
      await voter.vote(id, 1);
      final v = (await fs.doc('polls/$id/votes/b').get()).data()!;
      expect(v['option'], 1);
      expect(v['voterUid'], 'b');
      expect(v['createdAt'], isA<Timestamp>());
      expect(await voter.watchMyVote(id).first, 1);

      expect(await repo.watchResults(id).first, isNull); // sunucu henüz yazmadı
      await fs.doc('polls/$id/results/summary').set({
        'counts': [0, 1],
        'total': 1,
        'leaders': [1],
      });
      final r = (await repo.watchResults(id).first)!;
      expect(r.total, 1);
      expect(r.counts, [0, 1]);

      await repo.close(id);
      expect((await repo.watch(id).first)!.closed, isTrue);
    });
  });
}

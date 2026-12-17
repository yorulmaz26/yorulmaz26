import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/cloud/capabilities_loader.dart';
import '../../../core/cloud/cloud_backend.dart';
import 'cloud_common.dart';

/// Aile/çift rolleri (sunucu ile aynı).
const familyRoles = ['owner', 'admin', 'member', 'viewer'];

class FamilyInfo {
  const FamilyInfo({
    required this.id,
    required this.kind,
    required this.ownerId,
    required this.members,
    required this.consents,
  });

  final String id;

  /// `family` veya `couple`.
  final String kind;
  final String ownerId;

  /// uid → rol.
  final Map<String, String> members;

  /// uid → çift paylaşım onayı.
  final Map<String, bool> consents;

  bool get isCouple => kind == 'couple';
  String? roleOf(String uid) => members[uid];

  /// Çift paylaşımı yalnız iki yetişkin de onay verdiyse açıktır (kural ile aynı).
  bool get coupleOpen =>
      !isCouple ||
      (members.length == 2 && members.keys.every((u) => consents[u] == true));

  static FamilyInfo? fromDoc(String id, Map<String, Object?>? d) {
    if (d == null) return null;
    final m = (d['members'] as Map?)?.cast<String, Object?>() ?? const {};
    final c = (d['consents'] as Map?)?.cast<String, Object?>() ?? const {};
    return FamilyInfo(
      id: id,
      kind: d['kind'] == 'couple' ? 'couple' : 'family',
      ownerId: (d['ownerId'] as String?) ??
          m.entries.where((e) => e.value == 'owner').map((e) => e.key).firstOrNull ??
          '',
      members: {for (final e in m.entries) if (e.value is String) e.key: e.value! as String},
      consents: {for (final e in c.entries) e.key: e.value == true},
    );
  }
}

/// Davet sonucu: ham belirteç yalnız bir kez döner ve sunucuda saklanmaz.
class InviteResult {
  const InviteResult(this.token, this.inviteId, this.expiresAt);
  final String token;
  final String inviteId;
  final DateTime? expiresAt;

  /// Paylaşılacak bağlantı (uygulama içi deep link).
  String get link => 'dolabimda://app/profile/family?invite=$token';
}

/// Aile/çift işlemleri: üyelik yalnız sunucu fonksiyonlarıyla değişir
/// (kurallar istemci yazımını reddeder). Kuralların liste sorgusuna izin
/// vermemesi nedeniyle üyesi olunan ailelerin kimlikleri bu cihazda, hesap
/// bazında tutulur.
class FamilyRepository {
  FamilyRepository(this.backend, this.uid, this.prefs);
  final CloudBackend backend;
  final String uid;
  final SharedPreferences prefs;

  String get _key => 'cloud.$uid.families';

  List<String> knownFamilyIds() => prefs.getStringList(_key) ?? const [];

  /// Sunucudan üyelikleri keşfeder (başka cihazda katılınan aileler).
  /// Başarısızlık sessizdir: bilinen yerel liste kullanılmaya devam eder.
  Future<void> discover() async {
    try {
      final r = await backend.call('listMyFamilies', const {});
      final ids = (r['familyIds'] as List?)?.whereType<String>() ?? const [];
      for (final id in ids) {
        await _remember(id);
      }
    } on CloudCallError {
      // çevrimdışı / yapılandırılmamış
    }
  }

  Future<void> _remember(String fid) async {
    final ids = {...knownFamilyIds(), fid}.toList();
    await prefs.setStringList(_key, ids);
  }

  Future<void> forget(String fid) async {
    await prefs.setStringList(_key, knownFamilyIds().where((f) => f != fid).toList());
  }

  /// Üye etiketleri yalnız bu cihazda (kişisel veri sunucuya gitmez).
  String? memberLabel(String memberUid) => prefs.getString('cloud.$uid.label.$memberUid');
  Future<void> setMemberLabel(String memberUid, String label) async {
    final t = label.trim();
    if (t.isEmpty) {
      await prefs.remove('cloud.$uid.label.$memberUid');
    } else {
      await prefs.setString('cloud.$uid.label.$memberUid', t.length > 40 ? t.substring(0, 40) : t);
    }
  }

  Stream<FamilyInfo?> watch(String fid) =>
      backend.watchDoc('families/$fid').map((d) => FamilyInfo.fromDoc(fid, d));

  Future<String> create(String kind) async {
    final r = await backend.call('createFamily', {'kind': kind});
    final fid = r['familyId']! as String;
    await _remember(fid);
    return fid;
  }

  Future<InviteResult> invite(String fid, {String role = 'member'}) async {
    final r = await backend.call('inviteMember', {'familyId': fid, 'role': role});
    return InviteResult(r['token']! as String, r['inviteId']! as String,
        DateTime.tryParse((r['expiresAt'] as String?) ?? ''));
  }

  /// Bağlantı veya çıplak belirteç kabul edilir.
  static String? tokenFrom(String input) {
    final t = input.trim();
    final uri = Uri.tryParse(t);
    final q = uri?.queryParameters['invite'];
    final token = (q != null && q.isNotEmpty) ? q : t;
    return RegExp(r'^[A-Za-z0-9_-]{20,64}$').hasMatch(token) ? token : null;
  }

  Future<String> accept(String tokenOrLink) async {
    final token = tokenFrom(tokenOrLink);
    if (token == null) throw const CloudCallError('invalid_token');
    final r = await backend.call('acceptInvitation', {'token': token});
    final fid = r['familyId']! as String;
    await _remember(fid);
    return fid;
  }

  Future<void> revokeInvite(String inviteId) =>
      backend.call('revokeInvitation', {'inviteId': inviteId});

  Future<void> remove(String fid, String memberUid) =>
      backend.call('removeMember', {'familyId': fid, 'memberUid': memberUid});

  Future<void> transfer(String fid, String toUid) =>
      backend.call('transferOwnership', {'familyId': fid, 'toUid': toUid});

  Future<void> leave(String fid) async {
    await backend.call('leaveFamily', {'familyId': fid});
    await forget(fid);
  }

  Future<void> setCoupleConsent(String fid, bool consent) =>
      backend.call('setCoupleConsent', {'familyId': fid, 'consent': consent});
}

final familyRepositoryProvider = FutureProvider<FamilyRepository?>((ref) async {
  final uid = ref.watch(cloudAccountUidProvider);
  if (uid == null) return null;
  final prefs = await ref.watch(cloudPrefsProvider.future);
  final repo = FamilyRepository(ref.watch(cloudBackendProvider), uid, prefs);
  await repo.discover();
  return repo;
});

/// Bilinen ailelerin canlı hâli. Erişimi kaldırılmış (okunamayan/silinmiş)
/// aile listeden düşer.
final myFamiliesProvider = StreamProvider<List<FamilyInfo>>((ref) {
  final repo = ref.watch(familyRepositoryProvider).value;
  if (repo == null) return Stream.value(const []);
  final ids = repo.knownFamilyIds();
  if (ids.isEmpty) return Stream.value(const []);
  final latest = <String, FamilyInfo?>{};
  final ctrl = StreamController<List<FamilyInfo>>();
  final subs = <StreamSubscription<FamilyInfo?>>[];
  void emit() {
    if (latest.length < ids.length) return;
    ctrl.add([
      for (final id in ids)
        if (latest[id] != null && latest[id]!.members.containsKey(repo.uid)) latest[id]!,
    ]);
  }

  for (final id in ids) {
    subs.add(repo.watch(id).listen((f) {
      latest[id] = f;
      emit();
    }, onError: (Object e) {
      // İzin hatası = artık üye değil (erişim kaldırıldı).
      latest[id] = null;
      if (e is FirebaseException && e.code == 'permission-denied') {
        unawaited(repo.forget(id));
      }
      emit();
    }));
  }
  ref.onDispose(() {
    for (final s in subs) {
      s.cancel();
    }
    ctrl.close();
  });
  return ctrl.stream;
});

/// Ailesel izin listesi tazelemesi (oluştur/katıl/ayrıl sonrası).
void refreshFamilies(WidgetRef ref) {
  ref.invalidate(familyRepositoryProvider);
  ref.invalidate(myFamiliesProvider);
}

/// Sunucu ile aynı yetki kuralları (yalnız arayüzde butonları göstermek
/// için; asıl denetim Cloud Functions'tadır).
bool canInviteRole(String? actor, String invitedRole, String kind) {
  if (actor != 'owner' && actor != 'admin') return false;
  if (invitedRole == 'owner') return false;
  if (kind == 'couple') return invitedRole == 'member' && actor == 'owner';
  return actor == 'owner' || invitedRole != 'admin';
}

bool canRemoveMember(String? actor, String? target) {
  if (actor == null || target == null || target == 'owner') return false;
  if (actor == 'owner') return true;
  return actor == 'admin' && (target == 'member' || target == 'viewer');
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/cloud/capabilities_loader.dart';
import '../../../core/cloud/cloud_backend.dart';
import '../../outfits/domain/outfit_models.dart';

const pollMaxDays = 14;
const pollTitleMax = 120;

/// Anket seçeneği: kombinin yalnız adı ve parça özeti (ad/yuva/renk).
/// Kişisel fotoğraf varsayılan olarak eklenmez.
Map<String, Object?> pollOptionFromOutfit(OutfitView o) => {
      'outfitSnapshotId': o.id,
      'label': o.name.trim().isEmpty ? '—' : o.name.trim(),
      'pieces': [
        for (final i in o.items.take(6))
          {
            'slot': i.slot.name,
            'name': i.name,
            if (i.colors.isNotEmpty) 'color': i.colors.first,
          },
      ],
    };

/// Kurallarla aynı doğrulama (istemci tarafı ön kontrol).
String? validatePollDraft({
  required String title,
  required int optionCount,
  required List<String> invitees,
  required String ownerUid,
  required Duration duration,
}) {
  if (title.trim().isEmpty || title.trim().length > pollTitleMax) return 'poll.error.title';
  if (optionCount < 2 || optionCount > 4) return 'poll.error.options';
  if (invitees.isEmpty) return 'poll.error.invitees';
  if (invitees.contains(ownerUid) || invitees.length > 50) return 'poll.error.invitees';
  if (duration <= Duration.zero || duration >= const Duration(days: pollMaxDays)) {
    return 'poll.error.duration';
  }
  return null;
}

class PollInfo {
  const PollInfo({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.options,
    required this.invitees,
    required this.anonymous,
    required this.expiresAt,
    required this.closed,
  });
  final String id;
  final String ownerId;
  final String title;
  final List<Map<String, Object?>> options;
  final List<String> invitees;
  final bool anonymous;
  final DateTime? expiresAt;
  final bool closed;

  bool isOpenAt(DateTime nowUtc) =>
      !closed && expiresAt != null && expiresAt!.isAfter(nowUtc);

  static PollInfo fromDoc(String id, Map<String, Object?> d) => PollInfo(
        id: id,
        ownerId: d['ownerId'] as String? ?? '',
        title: d['title'] as String? ?? '',
        options: [
          for (final o in (d['options'] as List?) ?? const [])
            if (o is Map) o.cast<String, Object?>(),
        ],
        invitees: [for (final u in (d['invitees'] as List?) ?? const []) if (u is String) u],
        anonymous: d['anonymous'] == true,
        expiresAt: d['expiresAt'] is Timestamp
            ? (d['expiresAt']! as Timestamp).toDate().toUtc()
            : null,
        closed: d['closed'] == true,
      );
}

/// Sunucunun yazdığı özet: yalnız sayılar (oy verenler listelenmez).
class PollResults {
  const PollResults(this.counts, this.total, this.leaders);
  final List<int> counts;
  final int total;
  final List<int> leaders;

  static PollResults? fromDoc(Map<String, Object?>? d) {
    if (d == null) return null;
    return PollResults(
      [for (final c in (d['counts'] as List?) ?? const []) (c as num).toInt()],
      (d['total'] as num?)?.toInt() ?? 0,
      [for (final l in (d['leaders'] as List?) ?? const []) (l as num).toInt()],
    );
  }
}

/// "Hangisini giysem?" anketleri. Tek oy: belge kimliği = oy verenin uid'i;
/// kurallar tekrar/değişikliği reddeder. Sonuçları yalnız sunucu özetler.
class PollRepository {
  PollRepository(this.fs, this.uid, this.now);
  final FirebaseFirestore fs;
  final String uid;
  final DateTime Function() now;

  Future<String> create({
    required String title,
    required List<OutfitView> outfits,
    required List<String> invitees,
    required bool anonymous,
    required Duration duration,
  }) async {
    final err = validatePollDraft(
        title: title,
        optionCount: outfits.length,
        invitees: invitees,
        ownerUid: uid,
        duration: duration);
    if (err != null) throw ArgumentError(err);
    final ref = fs.collection('polls').doc();
    await ref.set({
      'ownerId': uid,
      'title': title.trim(),
      'options': [for (final o in outfits) pollOptionFromOutfit(o)],
      'invitees': invitees,
      'anonymous': anonymous,
      'expiresAt': Timestamp.fromDate(now().toUtc().add(duration)),
      'closed': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  Stream<List<PollInfo>> _query(Query<Map<String, dynamic>> q) => q.snapshots().map(
      (s) => [for (final d in s.docs) PollInfo.fromDoc(d.id, d.data())]);

  Stream<List<PollInfo>> watchMine() =>
      _query(fs.collection('polls').where('ownerId', isEqualTo: uid));

  Stream<List<PollInfo>> watchInvited() =>
      _query(fs.collection('polls').where('invitees', arrayContains: uid));

  Stream<PollInfo?> watch(String id) => fs
      .doc('polls/$id')
      .snapshots()
      .map((s) => s.data() == null ? null : PollInfo.fromDoc(id, s.data()!));

  Stream<int?> watchMyVote(String id) => fs
      .doc('polls/$id/votes/$uid')
      .snapshots()
      .map((s) => (s.data()?['option'] as num?)?.toInt());

  Future<void> vote(String id, int option) => fs.doc('polls/$id/votes/$uid').set({
        'option': option,
        'createdAt': FieldValue.serverTimestamp(),
        'voterUid': uid,
      });

  Stream<PollResults?> watchResults(String id) => fs
      .doc('polls/$id/results/summary')
      .snapshots()
      .map((s) => PollResults.fromDoc(s.data()));

  Future<void> close(String id) => fs.doc('polls/$id').update({'closed': true});

  Future<void> delete(String id) => fs.doc('polls/$id').delete();
}

final pollRepositoryProvider = Provider<PollRepository?>((ref) {
  final uid = ref.watch(cloudAccountUidProvider);
  final fs = ref.watch(cloudBackendProvider).firestore;
  if (uid == null || fs == null) return null;
  return PollRepository(fs, uid, DateTime.now);
});

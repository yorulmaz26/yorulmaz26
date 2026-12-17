import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../../core/app_providers.dart';
import '../../../core/cloud/cloud_backend.dart';
import '../../../core/persistence/database.dart';
import '../../../core/privacy/consents.dart';
import '../../../core/util/ids_and_dates.dart';
import '../domain/ai_models.dart';
import 'tryon_input.dart';

// ───────────────────────── Rıza aynası ─────────────────────────

/// Sunucu, AI ve sanal deneme isteklerinde `users/{uid}.consents.<kind>`
/// alanını denetler. Yerel rıza değişince bu alan yazılır (kuralların izin
/// verdiği tek alan `consents`; başka veri gönderilmez).
abstract class ConsentMirror {
  Future<void> mirror(String uid, ConsentKind kind, bool granted);
}

class FirestoreConsentMirror implements ConsentMirror {
  FirestoreConsentMirror(this.backend);
  final CloudBackend backend;

  static String fieldOf(ConsentKind k) => switch (k) {
        ConsentKind.ai => 'ai',
        ConsentKind.tryOn => 'tryOn',
        ConsentKind.cloudBackup => 'cloudBackup',
        _ => k.key,
      };

  @override
  Future<void> mirror(String uid, ConsentKind kind, bool granted) async {
    final fs = backend.firestore;
    if (fs == null) return;
    await fs.doc('users/$uid').set({
      'consents': {fieldOf(kind): granted},
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}

final consentMirrorProvider = Provider<ConsentMirror>(
    (ref) => FirestoreConsentMirror(ref.watch(cloudBackendProvider)));

/// Yerel rızayı kaydeder ve (oturum açıksa) sunucuya yansıtır. Rıza geri
/// alınınca önce yerel kayıt yazılır, böylece yeni işlem hemen durur.
class CloudConsentController {
  CloudConsentController(this.repo, this.mirror, this.ownerId, this.isGuest);
  final ConsentRepository repo;
  final ConsentMirror mirror;
  final String ownerId;
  final bool isGuest;

  /// Sunucu alanı yazılamadıysa false döner (ör. çevrimdışı); yerel kayıt
  /// yine geçerlidir ve sunucu rızası olmayan isteği reddetmeye devam eder.
  Future<bool> set(ConsentKind kind, bool granted) async {
    await repo.set(kind, granted);
    if (isGuest) return true;
    try {
      await mirror.mirror(ownerId, kind, granted);
      return true;
    } catch (_) {
      return false;
    }
  }
}

final cloudConsentControllerProvider = Provider<CloudConsentController>((ref) =>
    CloudConsentController(
      ref.watch(consentRepositoryProvider),
      ref.watch(consentMirrorProvider),
      ref.watch(ownerIdProvider),
      ref.watch(sessionProvider).isGuest,
    ));

// ───────────────────────── Stil sohbeti ─────────────────────────

class StyleChatService {
  StyleChatService({
    required this.backend,
    required this.consents,
    required this.isGuest,
  });

  final CloudBackend backend;
  final ConsentRepository consents;
  final bool isGuest;

  static const maxText = 600;

  /// AI'ya gider; kullanılamazsa nedeniyle birlikte yerel yedek sonucu döner.
  /// [owned]: bu cihazdaki, bu sahibe ait silinmemiş kıyafet kimlikleri.
  Future<ChatOutcome> ask(
    String text, {
    required String locale,
    required Set<String> owned,
    Map<String, Object?>? weather,
  }) async {
    final t = text.trim();
    if (t.isEmpty) throw ArgumentError('empty');
    if (isGuest) return const ChatOutcome.fallback(FallbackReason.signedOut);
    if (!backend.available) {
      return const ChatOutcome.fallback(FallbackReason.notConfigured);
    }
    if (!await consents.isGranted(ConsentKind.ai)) {
      return const ChatOutcome.fallback(FallbackReason.noConsent);
    }
    try {
      final r = await backend.call('styleChat', {
        'text': t.length > maxText ? t.substring(0, maxText) : t,
        // Yeniden denemede aynı istek iki kez ücretlendirilmez (sunucu idempotency).
        'requestId': newId(),
        'locale': locale,
        if (weather != null && weather.isNotEmpty) 'weather': weather,
      });
      final quota = QuotaInfo.parse(r['quota']);
      if (r['status'] == 'ok') {
        final a = ChatAnswer.parse(r['answer']);
        if (a == null) {
          return ChatOutcome.fallback(FallbackReason.invalidAnswer, quota: quota);
        }
        return ChatOutcome.remote(a.onlyOwned(owned), quota: quota);
      }
      return ChatOutcome.fallback(FallbackReason.invalidAnswer, quota: quota);
    } on CloudCallError catch (e) {
      return ChatOutcome.fallback(
        FallbackReason.fromCode(e.code, status: e.status),
        quota: QuotaInfo.parse(e.details),
      );
    }
  }
}

final styleChatServiceProvider = Provider<StyleChatService>((ref) => StyleChatService(
      backend: ref.watch(cloudBackendProvider),
      consents: ref.watch(consentRepositoryProvider),
      isGuest: ref.watch(sessionProvider).isGuest,
    ));

/// Sohbet geçmişi yalnız cihazda; kullanıcı tamamını silebilir.
class ChatHistoryRepository {
  ChatHistoryRepository(this.db, this.ownerId, this.now);
  final AppDatabase db;
  final String ownerId;
  final DateTime Function() now;

  Stream<List<AiChatMessage>> watch() => (db.select(db.aiChatMessages)
        ..where((m) => m.ownerId.equals(ownerId) & m.deletedAt.isNull())
        ..orderBy([(m) => OrderingTerm.asc(m.createdAt)]))
      .watch();

  Future<void> add(String role, String body,
      {List<String> garmentIds = const [], String status = 'ok'}) async {
    final t = now().toUtc();
    await db.into(db.aiChatMessages).insert(AiChatMessagesCompanion.insert(
          id: newId(),
          ownerId: ownerId,
          createdAt: t,
          updatedAt: t,
          role: role,
          body: body,
          garmentIds: Value(jsonEncode(garmentIds)),
          status: Value(status),
        ));
  }

  /// Fiziksel silme (sohbet içeriği saklanmaz).
  Future<int> clear() =>
      (db.delete(db.aiChatMessages)..where((m) => m.ownerId.equals(ownerId))).go();
}

final chatHistoryRepositoryProvider = Provider<ChatHistoryRepository>((ref) =>
    ChatHistoryRepository(ref.watch(databaseProvider), ref.watch(ownerIdProvider),
        ref.watch(clockProvider)));

final chatHistoryProvider = StreamProvider<List<AiChatMessage>>(
    (ref) => ref.watch(chatHistoryRepositoryProvider).watch());

// ───────────────────────── Ses → metin ─────────────────────────

/// Konuşmayı metne çevirir. İzin yalnız [start] çağrıldığında (kullanıcı
/// mikrofon düğmesine dokununca) istenir; sonuç gönderilmeden önce
/// kullanıcıya düzenlenebilir metin olarak gösterilir.
abstract class SpeechInput {
  /// İzin reddedildi veya cihazda tanıma yoksa false.
  Future<bool> start({required String localeTag, required void Function(String text, bool done) onText});
  Future<void> stop();
}

class PluginSpeechInput implements SpeechInput {
  final _stt = SpeechToText();
  bool _ready = false;

  @override
  Future<bool> start({
    required String localeTag,
    required void Function(String text, bool done) onText,
  }) async {
    if (!_ready) {
      try {
        _ready = await _stt.initialize(onError: (_) {});
      } catch (_) {
        _ready = false;
      }
    }
    if (!_ready) return false;
    final locales = await _stt.locales();
    final match = locales
        .where((l) => l.localeId.toLowerCase().startsWith(localeTag.toLowerCase()))
        .firstOrNull;
    await _stt.listen(
      onResult: (r) => onText(r.recognizedWords, r.finalResult),
      listenOptions: SpeechListenOptions(
          partialResults: true, cancelOnError: true, localeId: match?.localeId),
    );
    return true;
  }

  @override
  Future<void> stop() => _stt.stop();
}

final speechInputProvider = Provider<SpeechInput>((ref) => PluginSpeechInput());

// ───────────────────────── Sanal deneme ─────────────────────────

/// Girdi fotoğrafını kullanıcının kendi Storage yoluna yükler
/// (`users/{uid}/tryon/{inputId}/input.jpg`; kurallar yalnız sahibine açık).
abstract class TryOnUploader {
  Future<void> upload(String uid, String inputId, String localPath);
  Future<void> delete(String uid, String inputId);
}

class FirebaseTryOnUploader implements TryOnUploader {
  @override
  Future<void> upload(String uid, String inputId, String localPath) async {
    final ref = FirebaseStorage.instance.ref('users/$uid/tryon/$inputId/input.jpg');
    // Küçültülmüş, EXIF'siz JPEG yüklenir (maliyet + gizlilik; sunucu da doğrular).
    final Uint8List bytes;
    try {
      bytes = await compute(prepareTryOnInput, await File(localPath).readAsBytes());
    } on TryOnInputException catch (e) {
      throw CloudCallError(e.code);
    }
    await ref.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
  }

  @override
  Future<void> delete(String uid, String inputId) async {
    try {
      await FirebaseStorage.instance.ref('users/$uid/tryon/$inputId/input.jpg').delete();
    } on FirebaseException catch (_) {
      // Zaten yoksa sorun değil.
    }
  }
}

class NoTryOnUploader implements TryOnUploader {
  const NoTryOnUploader();
  @override
  Future<void> upload(String uid, String inputId, String localPath) =>
      Future.error(const CloudCallError('cloud_not_configured'));
  @override
  Future<void> delete(String uid, String inputId) async {}
}

final tryOnUploaderProvider = Provider<TryOnUploader>((ref) =>
    ref.watch(cloudBackendProvider).available
        ? FirebaseTryOnUploader()
        : const NoTryOnUploader());

class TryOnService {
  TryOnService({
    required this.backend,
    required this.uploader,
    required this.consents,
    required this.ownerId,
    required this.isGuest,
  });

  final CloudBackend backend;
  final TryOnUploader uploader;
  final ConsentRepository consents;
  final String ownerId;
  final bool isGuest;

  /// Çocuk profilleri için sanal deneme her zaman kapalıdır (sunucu da
  /// reddeder). Bu sürümde uygulama yalnız yetişkin hesabıyla çalışır.
  Future<TryOnStart> start({required String garmentId, required String photoPath}) async {
    if (isGuest) return const TryOnRefused('sign_in_required');
    if (!backend.available) return const TryOnRefused('cloud_not_configured');
    if (!await consents.isGranted(ConsentKind.tryOn)) {
      return const TryOnRefused('tryon_consent_required');
    }
    final inputId = newId();
    try {
      await uploader.upload(ownerId, inputId, photoPath);
    } on CloudCallError catch (e) {
      return TryOnRefused(e.code);
    } catch (_) {
      return const TryOnRefused('upload_failed');
    }
    try {
      final r = await backend.call('createTryOnJob', {
        'garmentId': garmentId,
        'inputId': inputId,
        'profileKind': 'adult',
      });
      final reset = r['monthReset'];
      return TryOnStarted(
        (r['jobId'] as String?) ?? inputId,
        remainingMonth: (r['remainingMonth'] as num?)?.toInt(),
        monthReset: reset is String ? DateTime.tryParse(reset) : null,
        retentionDays: (r['retentionDays'] as num?)?.toInt(),
      );
    } on CloudCallError catch (e) {
      // İş oluşmadı: yüklenen girdi fotoğrafı hemen silinir.
      await uploader.delete(ownerId, inputId);
      return TryOnRefused(e.code, quota: QuotaInfo.parse(e.details));
    }
  }

  Stream<TryOnJobView?> watch(String jobId) => backend
      .watchDoc('users/$ownerId/tryOnJobs/$jobId')
      .map((d) => TryOnJobView.parse(jobId, d));

  Future<bool> cancel(String jobId) async {
    final r = await backend.call('cancelTryOnJob', {'jobId': jobId});
    return r['cancelled'] == true;
  }

  Future<void> deleteResult(String jobId) async {
    await backend.call('deleteTryOnResult', {'jobId': jobId});
  }
}

final tryOnServiceProvider = Provider<TryOnService>((ref) => TryOnService(
      backend: ref.watch(cloudBackendProvider),
      uploader: ref.watch(tryOnUploaderProvider),
      consents: ref.watch(consentRepositoryProvider),
      ownerId: ref.watch(ownerIdProvider),
      isGuest: ref.watch(sessionProvider).isGuest,
    ));

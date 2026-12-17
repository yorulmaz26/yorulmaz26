/// Stil sohbeti, sanal deneme ve Premium için sunucu yanıt modelleri.
///
/// Sunucu (firebase/functions/src/ai.ts, tryon.ts, billing.ts) yanıtlarını
/// şemaya göre okur; beklenmeyen alanlar yok sayılır. AI'nın önerdiği kıyafet
/// kimlikleri istemcide YENİDEN doğrulanır: yalnız kullanıcının bu cihazdaki
/// dolabında bulunan kimlikler gösterilir.
library;

/// Sunucu kota bilgisi (yetkili kaynak sunucudur).
class QuotaInfo {
  const QuotaInfo({
    this.remainingDay,
    this.remainingMonth,
    this.dayReset,
    this.monthReset,
    this.tier,
  });

  final int? remainingDay;
  final int? remainingMonth;
  final DateTime? dayReset;
  final DateTime? monthReset;

  /// `free` / `premium`.
  final String? tier;

  bool get exhausted =>
      (remainingDay != null && remainingDay! <= 0) ||
      (remainingMonth != null && remainingMonth! <= 0);

  /// En yakın yenilenme zamanı (günlük biterse günlük, aksi halde aylık).
  DateTime? get nextReset {
    if (remainingDay != null && remainingDay! <= 0) return dayReset;
    if (remainingMonth != null && remainingMonth! <= 0) return monthReset;
    return dayReset ?? monthReset;
  }

  static QuotaInfo? parse(Object? raw) {
    if (raw is! Map) return null;
    int? i(Object? v) => v is num ? v.toInt() : null;
    DateTime? d(Object? v) => v is String ? DateTime.tryParse(v)?.toUtc() : null;
    return QuotaInfo(
      remainingDay: i(raw['remainingDay']),
      remainingMonth: i(raw['remainingMonth']),
      dayReset: d(raw['dayReset']),
      monthReset: d(raw['monthReset']),
      tier: raw['tier'] is String ? raw['tier'] as String : null,
    );
  }
}

class ChatOutfit {
  const ChatOutfit({required this.garmentIds, required this.reason});
  final List<String> garmentIds;
  final String reason;
}

class ChatAnswer {
  const ChatAnswer({
    required this.reply,
    this.outfits = const [],
    this.missingSuggestions = const [],
    this.criteria = const {},
    this.droppedIds = 0,
  });

  final String reply;
  final List<ChatOutfit> outfits;

  /// Dolapta OLMAYAN öğeler: yalnız serbest metin öneri.
  final List<String> missingSuggestions;
  final Map<String, Object?> criteria;

  /// İstemci doğrulamasında atılan (dolapta olmayan) kimlik sayısı.
  final int droppedIds;

  static ChatAnswer? parse(Object? raw) {
    if (raw is! Map) return null;
    final reply = raw['reply'];
    if (reply is! String || reply.trim().isEmpty) return null;
    final outfits = <ChatOutfit>[];
    final list = raw['outfits'];
    if (list is List) {
      for (final o in list) {
        if (o is! Map) continue;
        final ids = o['garmentIds'];
        if (ids is! List) continue;
        outfits.add(ChatOutfit(
          garmentIds: [for (final x in ids) if (x is String) x],
          reason: o['reason'] is String ? o['reason'] as String : '',
        ));
      }
    }
    final missing = raw['missingSuggestions'];
    final crit = raw['criteria'];
    return ChatAnswer(
      reply: reply.trim(),
      outfits: outfits,
      missingSuggestions: [
        if (missing is List)
          for (final m in missing)
            if (m is String && m.trim().isNotEmpty) m.trim(),
      ],
      criteria: crit is Map ? crit.cast<String, Object?>() : const {},
    );
  }

  /// Yalnız [owned] içindeki kimlikleri bırakır; boşalan kombini atar,
  /// aynı parça setini bir kez gösterir. Sunucu da aynı süzmeyi yapar;
  /// bu ikinci savunma hattıdır.
  ChatAnswer onlyOwned(Set<String> owned) {
    var dropped = 0;
    final seen = <String>{};
    final kept = <ChatOutfit>[];
    for (final o in outfits) {
      final ids = <String>[];
      for (final id in o.garmentIds) {
        if (owned.contains(id)) {
          if (!ids.contains(id)) ids.add(id);
        } else {
          dropped++;
        }
      }
      if (ids.isEmpty) continue;
      final key = ([...ids]..sort()).join('|');
      if (!seen.add(key)) continue;
      kept.add(ChatOutfit(garmentIds: ids, reason: o.reason));
    }
    return ChatAnswer(
      reply: reply,
      outfits: kept,
      missingSuggestions: missingSuggestions,
      criteria: criteria,
      droppedIds: droppedIds + dropped,
    );
  }
}

/// Sohbet sonucunun türü.
enum ChatOutcomeKind {
  /// Sunucu AI yanıtı.
  remote,

  /// Yerel motorla öneri (AI kullanılamadı veya izin yok).
  localFallback,
}

/// Yerel yedeğe düşme nedeni; ekranda dürüst açıklama anahtarı seçer.
enum FallbackReason {
  notConfigured('chat.fallback.not_configured'),
  temporarilyUnavailable('chat.fallback.unavailable'),
  invalidAnswer('chat.fallback.invalid'),
  quotaExhausted('chat.fallback.quota'),
  rateLimited('chat.fallback.rate'),
  offline('chat.fallback.offline'),
  noConsent('chat.fallback.no_consent'),
  signedOut('chat.fallback.signed_out');

  const FallbackReason(this.labelKey);
  final String labelKey;

  /// Sunucu hata kodu → neden.
  static FallbackReason fromCode(String code, {String? status}) {
    if (code.endsWith('_not_configured')) return notConfigured;
    if (code == 'ai_consent_required') return noConsent;
    if (code == 'daily_limit' || code == 'monthly_limit' ||
        code == 'quota_exhausted' || status == 'resource-exhausted') {
      return quotaExhausted;
    }
    if (code.contains('rate')) return rateLimited;
    if (code == 'network') return offline;
    if (code == 'sign_in_required' || status == 'unauthenticated') return signedOut;
    if (code == 'invalid_output' || code == 'invalid_json' || code == 'local_fallback') {
      return invalidAnswer;
    }
    return temporarilyUnavailable;
  }
}

class ChatOutcome {
  const ChatOutcome.remote(ChatAnswer this.answer, {this.quota})
      : kind = ChatOutcomeKind.remote,
        reason = null;
  const ChatOutcome.fallback(FallbackReason this.reason, {this.quota})
      : kind = ChatOutcomeKind.localFallback,
        answer = null;

  final ChatOutcomeKind kind;
  final ChatAnswer? answer;
  final FallbackReason? reason;
  final QuotaInfo? quota;
}

// ───────────────────────── Sanal deneme ─────────────────────────

enum TryOnStatus {
  queued,
  running,
  done,
  failed,
  cancelled,
  unknown;

  static TryOnStatus parse(Object? s) =>
      TryOnStatus.values.asNameMap()[s is String ? s : ''] ?? TryOnStatus.unknown;

  bool get active => this == queued || this == running;
  String get labelKey => 'tryon.status.$name';
}

class TryOnJobView {
  const TryOnJobView({
    required this.id,
    required this.status,
    this.refunded = false,
    this.error,
    this.hasResult = false,
    this.expiresAt,
  });
  final String id;
  final TryOnStatus status;
  final bool refunded;
  final String? error;
  final bool hasResult;
  final DateTime? expiresAt;

  static TryOnJobView? parse(String id, Map<String, Object?>? d) {
    if (d == null) return null;
    final exp = d['expiresAt'];
    return TryOnJobView(
      id: id,
      status: TryOnStatus.parse(d['status']),
      refunded: d['refunded'] == true,
      error: d['error'] is String ? d['error'] as String : null,
      hasResult: d['resultPath'] is String || d['status'] == 'done',
      expiresAt: exp is DateTime ? exp : (exp is String ? DateTime.tryParse(exp) : null),
    );
  }
}

/// Sanal deneme başlatma sonucu.
sealed class TryOnStart {
  const TryOnStart();
}

class TryOnStarted extends TryOnStart {
  const TryOnStarted(this.jobId, {this.remainingMonth, this.monthReset, this.retentionDays});
  final String jobId;
  final int? remainingMonth;
  final DateTime? monthReset;
  final int? retentionDays;
}

class TryOnRefused extends TryOnStart {
  const TryOnRefused(this.code, {this.quota});

  /// Sunucu/istemci kodu: tryon_not_configured, tryon_consent_required,
  /// tryon_disabled_for_children, quota, garment_not_found, network...
  final String code;
  final QuotaInfo? quota;

  /// Sağlayıcı yok: hiçbir iş oluşturulmadı, kota kullanılmadı.
  bool get notConfigured => code.endsWith('_not_configured');

  String get labelKey => switch (code) {
        'tryon_not_configured' || 'cloud_not_configured' => 'tryon.err.not_configured',
        'tryon_consent_required' => 'tryon.err.consent',
        'tryon_disabled_for_children' => 'tryon.err.child',
        'daily_limit' || 'monthly_limit' || 'quota_exhausted' => 'tryon.err.quota',
        'garment_not_found' => 'tryon.err.garment',
        'input_photo_missing' || 'upload_failed' => 'tryon.err.upload',
        'sign_in_required' => 'tryon.err.sign_in',
        'network' => 'tryon.err.network',
        _ => 'tryon.err.generic',
      };
}

// ───────────────────────── Premium / kota tablosu ─────────────────────────

/// Sunucudaki varsayılan kota değerlerinin istemci kopyası (yalnız tablo
/// gösterimi için; uygulanan değerler sunucudaki `config/quotas` belgesidir).
/// firebase/functions/src/lib/quota.ts → DEFAULT_QUOTAS ile aynı tutulur.
const defaultQuotaTable = <String, Map<String, ({int daily, int monthly})>>{
  'free': {
    'chat': (daily: 5, monthly: 30),
    'tryOn': (daily: 1, monthly: 3),
    'recognition': (daily: 10, monthly: 60),
  },
  'premium': {
    'chat': (daily: 40, monthly: 600),
    'tryOn': (daily: 5, monthly: 40),
    'recognition': (daily: 60, monthly: 1200),
  },
};

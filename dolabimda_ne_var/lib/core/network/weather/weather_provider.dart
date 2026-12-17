import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_providers.dart';
import '../../persistence/database.dart';
import '../../util/ids_and_dates.dart';

/// Hava durumu kaydı. Sıcaklık her zaman °C saklanır; gösterim birimi
/// kullanıcı tercihine göre çevrilir.
class WeatherReport {
  const WeatherReport({
    required this.placeKey,
    required this.dateKey,
    required this.provider,
    required this.fetchedAt,
    this.placeLabel = '',
    this.tempC,
    this.precip = 'none',
    this.windKmh,
  });

  /// Normalleştirilmiş yer anahtarı (küçük harf şehir adı veya 'manual').
  final String placeKey;
  final String placeLabel;
  final String dateKey; // yyyy-MM-dd (yerel gün)
  final double? tempC;
  final String precip; // none/rain/snow
  final double? windKmh;

  /// Sağlayıcı kimliği. 'manual' → kullanıcı girdi; tahmin değildir.
  final String provider;
  final DateTime fetchedAt; // UTC
  bool get isManual => provider == ManualWeatherProvider.providerId;

  Map<String, dynamic> toJson() => {
        'placeLabel': placeLabel,
        'tempC': tempC,
        'precip': precip,
        'windKmh': windKmh,
      };

  /// Plan anlık görüntüsü için (sağlayıcı ve veri zamanı dahil).
  String toSnapshot() => jsonEncode({
        ...toJson(),
        'placeKey': placeKey,
        'dateKey': dateKey,
        'provider': provider,
        'fetchedAt': fetchedAt.toIso8601String(),
      });

  static WeatherReport? fromSnapshot(String? json) {
    if (json == null || json.isEmpty) return null;
    final m = decodeMap(json);
    if (m.isEmpty) return null;
    return WeatherReport(
      placeKey: (m['placeKey'] as String?) ?? '',
      placeLabel: (m['placeLabel'] as String?) ?? '',
      dateKey: (m['dateKey'] as String?) ?? '',
      tempC: (m['tempC'] as num?)?.toDouble(),
      precip: (m['precip'] as String?) ?? 'none',
      windKmh: (m['windKmh'] as num?)?.toDouble(),
      provider: (m['provider'] as String?) ?? ManualWeatherProvider.providerId,
      fetchedAt: DateTime.tryParse((m['fetchedAt'] as String?) ?? '')?.toUtc() ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }
}

String normalizePlace(String? city) {
  final c = (city ?? '').trim().toLowerCase();
  return c.isEmpty ? 'manual' : c;
}

/// Hava sağlayıcı arayüzü. Gerçek bir sağlayıcı (sunucu üzerinden, anahtar
/// uygulamada OLMADAN) bu arayüzle eklenir. Bu derlemede yalnızca kullanıcının
/// elle girdiği koşulları saklayan [ManualWeatherProvider] vardır; tahmin
/// üretilmez.
abstract class WeatherProvider {
  String get id;

  /// Gerçek tahmin verebiliyor mu? false ise UI "elle girilen" diye gösterir.
  bool get providesForecast;

  /// Gün için kayıtlı/çekilmiş hava. Yoksa null.
  Future<WeatherReport?> forDay(String? city, String dateKey);

  Stream<WeatherReport?> watchDay(String? city, String dateKey);

  /// Elle giriş (sağlayıcı ne olursa olsun kullanıcı düzeltebilir).
  Future<WeatherReport> saveManual({
    required String? city,
    required String dateKey,
    double? tempC,
    String precip = 'none',
    double? windKmh,
  });

  Future<void> clear(String? city, String dateKey);
}

/// Kullanıcının girdiği koşulları WeatherCache tablosunda saklar.
class ManualWeatherProvider implements WeatherProvider {
  ManualWeatherProvider(this.db, this.ownerId, this.now);
  final AppDatabase db;
  final String ownerId;
  final DateTime Function() now;

  static const providerId = 'manual';

  @override
  String get id => providerId;

  @override
  bool get providesForecast => false;

  SimpleSelectStatement<$WeatherCacheTable, WeatherCacheData> _q(
          String placeKey, String dateKey) =>
      db.select(db.weatherCache)
        ..where((w) =>
            w.ownerId.equals(ownerId) &
            w.placeKey.equals(placeKey) &
            w.localDate.equals(dateKey) &
            w.deletedAt.isNull())
        ..orderBy([(w) => OrderingTerm.desc(w.fetchedAt)])
        ..limit(1);

  WeatherReport? _map(WeatherCacheData? r) {
    if (r == null) return null;
    final m = decodeMap(r.data);
    return WeatherReport(
      placeKey: r.placeKey,
      placeLabel: (m['placeLabel'] as String?) ?? '',
      dateKey: r.localDate,
      tempC: (m['tempC'] as num?)?.toDouble(),
      precip: (m['precip'] as String?) ?? 'none',
      windKmh: (m['windKmh'] as num?)?.toDouble(),
      provider: r.provider,
      fetchedAt: r.fetchedAt.toUtc(),
    );
  }

  @override
  Future<WeatherReport?> forDay(String? city, String dateKey) async =>
      _map(await _q(normalizePlace(city), dateKey).getSingleOrNull());

  @override
  Stream<WeatherReport?> watchDay(String? city, String dateKey) =>
      _q(normalizePlace(city), dateKey).watchSingleOrNull().map(_map);

  @override
  Future<WeatherReport> saveManual({
    required String? city,
    required String dateKey,
    double? tempC,
    String precip = 'none',
    double? windKmh,
  }) async {
    if (!isValidLocalDateKey(dateKey)) throw ArgumentError('Geçersiz gün');
    if (tempC != null && (tempC < -60 || tempC > 60)) {
      throw ArgumentError('Sıcaklık aralık dışı');
    }
    if (windKmh != null && (windKmh < 0 || windKmh > 300)) {
      throw ArgumentError('Rüzgâr aralık dışı');
    }
    final utc = now().toUtc();
    final place = normalizePlace(city);
    final report = WeatherReport(
      placeKey: place,
      placeLabel: (city ?? '').trim(),
      dateKey: dateKey,
      tempC: tempC,
      precip: precip,
      windKmh: windKmh,
      provider: providerId,
      fetchedAt: utc,
    );
    await db.transaction(() async {
      final cur = await _q(place, dateKey).getSingleOrNull();
      final data = jsonEncode(report.toJson());
      if (cur == null) {
        await db.into(db.weatherCache).insert(WeatherCacheCompanion.insert(
              id: newId(),
              ownerId: ownerId,
              createdAt: utc,
              updatedAt: utc,
              placeKey: place,
              localDate: dateKey,
              provider: providerId,
              data: data,
              fetchedAt: utc,
            ));
      } else {
        await (db.update(db.weatherCache)..where((w) => w.id.equals(cur.id)))
            .write(WeatherCacheCompanion(
          data: Value(data),
          provider: const Value(providerId),
          fetchedAt: Value(utc),
          updatedAt: Value(utc),
          revision: Value(cur.revision + 1),
        ));
      }
    });
    return report;
  }

  @override
  Future<void> clear(String? city, String dateKey) async {
    final utc = now().toUtc();
    await (db.update(db.weatherCache)
          ..where((w) =>
              w.ownerId.equals(ownerId) &
              w.placeKey.equals(normalizePlace(city)) &
              w.localDate.equals(dateKey)))
        .write(WeatherCacheCompanion(deletedAt: Value(utc), updatedAt: Value(utc)));
  }
}

/// Etkin hava sağlayıcısı. Gerçek sağlayıcı eklendiğinde yalnızca bu
/// sağlayıcı değiştirilir (ekranlar arayüze bağlıdır).
final weatherProviderProvider = Provider<WeatherProvider>((ref) =>
    ManualWeatherProvider(ref.watch(databaseProvider),
        ref.watch(ownerIdProvider), ref.watch(clockProvider)));

final dayWeatherProvider =
    StreamProvider.family<WeatherReport?, (String?, String)>((ref, k) =>
        ref.watch(weatherProviderProvider).watchDay(k.$1, k.$2));

double cToF(double c) => c * 9 / 5 + 32;
double fToC(double f) => (f - 32) * 5 / 9;

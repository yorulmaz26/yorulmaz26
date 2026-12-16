import 'dart:convert';

import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

String newId() => _uuid.v4();

/// Yerel takvim günü anahtarı (yyyy-MM-dd). Saat dilimi değişse bile bir planın
/// günü kaymaz; çünkü gün UTC anına değil, kullanıcının seçtiği yerel güne
/// bağlıdır.
String localDateKey(DateTime local) =>
    '${local.year.toString().padLeft(4, '0')}-'
    '${local.month.toString().padLeft(2, '0')}-'
    '${local.day.toString().padLeft(2, '0')}';

DateTime parseLocalDateKey(String key) {
  final p = key.split('-').map(int.parse).toList();
  return DateTime(p[0], p[1], p[2]);
}

bool isValidLocalDateKey(String key) {
  final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(key);
  if (m == null) return false;
  final d = parseLocalDateKey(key);
  return localDateKey(d) == key;
}

List<String> decodeStringList(String json) {
  try {
    final v = jsonDecode(json);
    if (v is List) return v.map((e) => '$e').toList();
  } catch (_) {}
  return const [];
}

String encodeStringList(Iterable<String> v) => jsonEncode(v.toList());

Map<String, dynamic> decodeMap(String json) {
  try {
    final v = jsonDecode(json);
    if (v is Map<String, dynamic>) return v;
  } catch (_) {}
  return const {};
}

/// Para: minor units (kuruş/cent) + ISO 4217 para birimi.
class Money {
  const Money(this.minor, this.currency);
  final int minor;
  final String currency;

  static int fractionDigits(String currency) => switch (currency) {
        'JPY' || 'KRW' => 0,
        'KWD' || 'BHD' => 3,
        _ => 2,
      };

  /// Kullanıcı girdisini ("1.299,90" / "1299.9") minor units'e çevirir.
  /// Geçersizse null döner.
  static int? parseMinor(String input, String currency) {
    var s = input.trim().replaceAll(' ', '');
    if (s.isEmpty) return null;
    final lastComma = s.lastIndexOf(',');
    final lastDot = s.lastIndexOf('.');
    final decSep = lastComma > lastDot ? ',' : '.';
    final digits = fractionDigits(currency);
    final idx = s.lastIndexOf(decSep);
    String intPart;
    String fracPart = '';
    if (idx >= 0 && s.length - idx - 1 <= digits && s.length - idx - 1 > 0) {
      intPart = s.substring(0, idx);
      fracPart = s.substring(idx + 1);
    } else {
      intPart = s;
    }
    intPart = intPart.replaceAll('.', '').replaceAll(',', '');
    if (!RegExp(r'^\d+$').hasMatch(intPart) ||
        (fracPart.isNotEmpty && !RegExp(r'^\d+$').hasMatch(fracPart))) {
      return null;
    }
    fracPart = fracPart.padRight(digits, '0');
    final v = int.parse(intPart) * _pow10(digits) +
        (digits == 0 ? 0 : int.parse(fracPart));
    return v;
  }

  static int _pow10(int n) {
    var r = 1;
    for (var i = 0; i < n; i++) {
      r *= 10;
    }
    return r;
  }

  String format(String locale) {
    final digits = fractionDigits(currency);
    final f = NumberFormat.simpleCurrency(
        locale: locale, name: currency, decimalDigits: digits);
    return f.format(minor / _pow10(digits));
  }

  /// Ondalık gösterim (düzenleme alanı için, ör. "1299.90").
  String toInputString() {
    final digits = fractionDigits(currency);
    if (digits == 0) return '$minor';
    final p = _pow10(digits);
    return '${minor ~/ p}.${(minor % p).toString().padLeft(digits, '0')}';
  }
}

const supportedCurrencies = ['TRY', 'EUR', 'USD', 'GBP', 'SAR', 'AED'];

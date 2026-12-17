import 'package:drift_flutter/drift_flutter.dart';

import 'database.dart';

/// Üretim veritabanı (uygulama destek dizininde, cihazda). Dosya adı
/// sürümler boyunca değişmez: V1 verisi aynı dosyadan geçirilir.
AppDatabase openAppDatabase() =>
    AppDatabase(driftDatabase(name: 'dolabimda_ne_var'));

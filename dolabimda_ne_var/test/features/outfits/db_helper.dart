import 'package:dolabimda_ne_var/core/persistence/database.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';

/// Uygulama ağacını içe aktarmayan bellek içi veritabanı (birim testleri).
AppDatabase memoryDb() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory());
}

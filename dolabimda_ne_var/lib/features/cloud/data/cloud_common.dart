import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/cloud/cloud_backend.dart';
import '../../../core/sync/sync_engine.dart';

/// Bulut modüllerinin cihaz içi küçük ayarları (Wi-Fi tercihi, son senkron,
/// aile kimlikleri, üye takma adları). Hassas içerik tutulmaz.
final cloudPrefsProvider =
    FutureProvider<SharedPreferences>((ref) => SharedPreferences.getInstance());

/// [SyncStateStore] SharedPreferences uygulaması (tarama/çekme damgaları).
class PrefsSyncStateStore implements SyncStateStore {
  PrefsSyncStateStore(this.p);
  final SharedPreferences p;
  @override
  String? read(String key) => p.getString(key);
  @override
  Future<void> write(String key, String value) => p.setString(key, value);
}

/// Sunucu/istemci hatasını kullanıcıya gösterilecek i18n anahtarına çevirir.
/// Bilinmeyen hata için genel mesaj; asla sahte başarı gösterilmez.
String cloudErrorKey(Object e) {
  if (e is CloudCallError) {
    if (e.notConfigured || e.code == 'cloud_not_configured') {
      return 'cloud.error.not_configured';
    }
    return switch (e.code) {
      'network' || 'unavailable' || 'deadline-exceeded' => 'cloud.error.offline',
      'sign_in_required' => 'cloud.error.sign_in',
      'not_allowed' || 'not_member' || 'permission-denied' => 'cloud.error.not_allowed',
      'family_full' => 'cloud.error.family_full',
      'too_many_families' => 'cloud.error.too_many_families',
      'invitation_invalid' || 'invalid_token' => 'cloud.error.invitation_invalid',
      'invitation_expired' => 'cloud.error.invitation_expired',
      'already_member' => 'cloud.error.already_member',
      'transfer_ownership_first' => 'cloud.error.transfer_first',
      'quota_exhausted' || 'resource-exhausted' => 'cloud.error.quota',
      _ => e.status == 'unavailable' ? 'cloud.error.offline' : 'cloud.error.generic',
    };
  }
  if (e is FirebaseException) {
    return switch (e.code) {
      'permission-denied' => 'cloud.error.not_allowed',
      'unavailable' || 'deadline-exceeded' => 'cloud.error.offline',
      _ => 'cloud.error.generic',
    };
  }
  if (e is TransientSyncError) return 'cloud.error.offline';
  return 'cloud.error.generic';
}

/// Bir kullanıcı kimliğinin kısa, kişisel veri içermeyen gösterimi.
String shortUid(String uid) => uid.length <= 6 ? uid : '…${uid.substring(uid.length - 6)}';

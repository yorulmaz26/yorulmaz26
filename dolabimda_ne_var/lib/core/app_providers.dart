import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth/auth_service.dart';
import 'persistence/database.dart';
import 'persistence/device_prefs.dart';

/// main() veya testlerde override edilen temel bağımlılıklar.
final authServiceProvider = Provider<AuthService>(
  (ref) => UnconfiguredAuthService(),
);

final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('main() içinde override edilmelidir'),
);

/// Uygulamanın özel belge dizini (fotoğraflar burada saklanır).
final appFilesDirProvider = Provider<String>(
  (ref) => throw UnimplementedError('main() içinde override edilmelidir'),
);

/// Test edilebilir saat (UTC değil, cihaz yerel saati döner).
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final authUserProvider = StreamProvider<AuthUser?>((ref) {
  final svc = ref.watch(authServiceProvider);
  return svc.userChanges();
});

/// Aktif oturum: hesaplı kullanıcı veya cihaz misafiri. Tüm yerel veriler
/// [ownerId] ile ayrılır; farklı hesaplar arasında veri sızmaz.
class Session {
  const Session({required this.ownerId, required this.user});
  final String ownerId;
  final AuthUser? user;
  bool get isGuest => user == null;
}

final sessionProvider = Provider<Session>((ref) {
  final user = ref.watch(authUserProvider).value ??
      ref.watch(authServiceProvider).currentUser;
  final guestId = ref.watch(devicePrefsProvider).guestOwnerId;
  return Session(ownerId: user?.uid ?? guestId, user: user);
});

final ownerIdProvider = Provider<String>(
  (ref) => ref.watch(sessionProvider).ownerId,
);

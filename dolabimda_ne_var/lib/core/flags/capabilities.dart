import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Sunucu yetenek anahtarları (Firestore `config/capabilities`, yalnız backend
/// yazar). Bir yetenek ancak sağlayıcısı gerçekten yapılandırılmışsa `true`
/// olur; istemci bunları kendisi açamaz.
abstract final class Capability {
  static const cloudSync = 'cloudSync';
  static const family = 'family';
  static const polls = 'polls';
  static const ai = 'ai';
  static const tryOn = 'tryOn';
  static const billing = 'billing';
  static const weather = 'weather';

  static const all = [cloudSync, family, polls, ai, tryOn, billing, weather];

  /// Sunucu belgesinden yetenek kümesi; bilinmeyen anahtarlar yok sayılır.
  static Set<String> fromDoc(Map<String, Object?>? doc) => {
        if (doc != null)
          for (final k in all)
            if (doc[k] == true) k,
      };
}

/// Etkin yetenekler. Varsayılan: boş (Firebase yapılandırılmamış derlemede
/// bulut özellikleri dürüstçe "geçici olarak kullanılamıyor" görünür).
class CapabilitiesNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void set(Set<String> caps) => state = Set.unmodifiable(caps);
}

final capabilitiesProvider =
    NotifierProvider<CapabilitiesNotifier, Set<String>>(CapabilitiesNotifier.new);

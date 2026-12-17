import 'dart:async';

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';

/// Firebase App Check: sunucu callable'ları `enforceAppCheck` ile korunur;
/// istemci etkinleştirmezse üretimde her bulut çağrısı reddedilir.
/// Sürüm derlemesi Play Integrity / DeviceCheck kullanır; hata ayıklama
/// derlemesi debug sağlayıcıyı kullanır (debug jetonu Firebase konsoluna
/// yayıncı tarafından eklenir). Ağ/servis hatası uygulamayı durdurmaz:
/// çağrılar dürüst "geçici olarak kullanılamıyor" durumuna düşer.
bool _activated = false;

void activateAppCheckOnce() {
  if (_activated) return;
  _activated = true;
  unawaited(FirebaseAppCheck.instance
      .activate(
        providerAndroid: kReleaseMode
            ? const AndroidPlayIntegrityProvider()
            : const AndroidDebugProvider(),
        providerApple: kReleaseMode
            ? const AppleAppAttestWithDeviceCheckFallbackProvider()
            : const AppleDebugProvider(),
      )
      .catchError((Object _) {}));
}

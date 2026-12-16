import 'dart:async';
import 'dart:io' show Platform;

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../config/env.dart';
import 'auth_service.dart';

/// Firebase seçeneklerini ortam değişkenlerinden kurar. Yapılandırma yoksa null.
FirebaseOptions? firebaseOptionsFromEnv() {
  if (!Env.firebaseConfigured) return null;
  final isIos = !kIsWeb && Platform.isIOS;
  return FirebaseOptions(
    apiKey: Env.firebaseApiKey,
    appId: isIos ? Env.firebaseAppIdIos : Env.firebaseAppIdAndroid,
    messagingSenderId: Env.firebaseSenderId,
    projectId: Env.firebaseProjectId,
    storageBucket:
        Env.firebaseStorageBucket.isEmpty ? null : Env.firebaseStorageBucket,
    iosBundleId: Env.iosBundleId.isEmpty ? null : Env.iosBundleId,
  );
}

/// Firebase'i başlatır ve uygun [AuthService]'i döndürür.
/// Başlatma başarısızsa (ör. yapılandırma yok) misafir modu için
/// [UnconfiguredAuthService] döner; uygulama çökmez.
Future<AuthService> createAuthService() async {
  final options = firebaseOptionsFromEnv();
  if (options == null) return UnconfiguredAuthService();
  try {
    await Firebase.initializeApp(options: options);
    final auth = fb.FirebaseAuth.instance;
    if (Env.useAuthEmulator) {
      await auth.useAuthEmulator(Env.emulatorHost, Env.authEmulatorPort);
    }
    var google = false;
    if (Env.googleConfigured) {
      try {
        await GoogleSignIn.instance.initialize(
          serverClientId: Env.googleServerClientId,
          clientId: Env.googleIosClientId.isEmpty ? null : Env.googleIosClientId,
        );
        google = GoogleSignIn.instance.supportsAuthenticate();
      } catch (e) {
        debugPrint('Google Sign-In başlatılamadı: ${e.runtimeType}');
      }
    }
    return FirebaseAuthService(auth, googleAvailable: google);
  } catch (e) {
    debugPrint('Firebase başlatılamadı: ${e.runtimeType}');
    return UnconfiguredAuthService();
  }
}

class FirebaseAuthService implements AuthService {
  FirebaseAuthService(this._auth, {required this.googleAvailable});

  final fb.FirebaseAuth _auth;

  @override
  final bool googleAvailable;

  @override
  bool get isConfigured => true;

  static AuthUser? _map(fb.User? u) => u == null
      ? null
      : AuthUser(
          uid: u.uid,
          email: u.email,
          emailVerified: u.emailVerified,
          displayName: u.displayName,
          providers: u.providerData.map((p) => p.providerId).toList(),
        );

  @override
  AuthUser? get currentUser => _map(_auth.currentUser);

  @override
  Stream<AuthUser?> userChanges() => _auth.userChanges().map(_map);

  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } on fb.FirebaseAuthException catch (e) {
      throw AuthFailure(mapFirebaseCode(e.code), e.code);
    } on GoogleSignInException catch (e) {
      throw AuthFailure(
        e.code == GoogleSignInExceptionCode.canceled
            ? AuthErrorCode.cancelled
            : AuthErrorCode.googleFailed,
        e.code.name,
      );
    }
  }

  /// Firebase hata kodlarını uygulama hata kodlarına eşler (test edilir).
  static AuthErrorCode mapFirebaseCode(String code) => switch (code) {
        'invalid-email' => AuthErrorCode.invalidEmail,
        'email-already-in-use' => AuthErrorCode.emailInUse,
        'wrong-password' ||
        'invalid-credential' ||
        'invalid-login-credentials' =>
          AuthErrorCode.wrongCredentials,
        'user-not-found' => AuthErrorCode.userNotFound,
        'weak-password' => AuthErrorCode.weakPassword,
        'user-disabled' => AuthErrorCode.userDisabled,
        'network-request-failed' => AuthErrorCode.network,
        'too-many-requests' => AuthErrorCode.tooManyRequests,
        'requires-recent-login' => AuthErrorCode.requiresRecentLogin,
        'account-exists-with-different-credential' =>
          AuthErrorCode.accountExistsWithDifferentCredential,
        'web-context-canceled' || 'popup-closed-by-user' =>
          AuthErrorCode.cancelled,
        _ => AuthErrorCode.unknown,
      };

  @override
  Future<AuthUser> signInWithEmail(String email, String password) =>
      _guard(() async {
        final c = await _auth.signInWithEmailAndPassword(
            email: email.trim(), password: password);
        return _map(c.user)!;
      });

  @override
  Future<AuthUser> signUpWithEmail(String email, String password,
          {String? displayName}) =>
      _guard(() async {
        final c = await _auth.createUserWithEmailAndPassword(
            email: email.trim(), password: password);
        if (displayName != null && displayName.trim().isNotEmpty) {
          await c.user!.updateDisplayName(displayName.trim());
        }
        await c.user!.sendEmailVerification();
        return _map(_auth.currentUser)!;
      });

  @override
  Future<AuthUser> signInWithGoogle() => _guard(() async {
        if (!googleAvailable) {
          throw const AuthFailure(AuthErrorCode.notConfigured);
        }
        final account = await GoogleSignIn.instance.authenticate();
        final idToken = account.authentication.idToken;
        if (idToken == null) {
          throw const AuthFailure(AuthErrorCode.googleFailed, 'no-id-token');
        }
        final cred = fb.GoogleAuthProvider.credential(idToken: idToken);
        final c = await _auth.signInWithCredential(cred);
        return _map(c.user)!;
      });

  @override
  Future<void> sendEmailVerification() => _guard(() async {
        await _auth.currentUser?.sendEmailVerification();
      });

  @override
  Future<AuthUser?> reloadUser() => _guard(() async {
        await _auth.currentUser?.reload();
        return _map(_auth.currentUser);
      });

  @override
  Future<void> sendPasswordReset(String email) =>
      _guard(() => _auth.sendPasswordResetEmail(email: email.trim()));

  @override
  Future<void> signOut() => _guard(() async {
        if (googleAvailable) {
          try {
            await GoogleSignIn.instance.signOut();
          } catch (_) {}
        }
        await _auth.signOut();
      });

  @override
  Future<void> deleteAccount() => _guard(() async {
        final u = _auth.currentUser;
        if (u == null) return;
        await u.delete();
        if (googleAvailable) {
          try {
            await GoogleSignIn.instance.disconnect();
          } catch (_) {}
        }
      });

  @override
  Future<void> reauthenticateWithPassword(String password) => _guard(() async {
        final u = _auth.currentUser;
        if (u == null || u.email == null) {
          throw const AuthFailure(AuthErrorCode.userNotFound);
        }
        await u.reauthenticateWithCredential(
          fb.EmailAuthProvider.credential(email: u.email!, password: password),
        );
      });
}

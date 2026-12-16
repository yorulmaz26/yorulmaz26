import 'dart:async';

/// Kimlik doğrulama sözleşmesi. Gerçek uygulama Firebase'dir; yapılandırma
/// yoksa [UnconfiguredAuthService] dürüstçe "yapılandırılmamış" döner ve
/// uygulama misafir modunda tam çalışır. Asla sahte başarılı giriş üretmez.
abstract class AuthService {
  /// Bu derlemede hesap servisi kullanılabilir mi?
  bool get isConfigured;

  /// Google ile giriş yapılandırılmış mı?
  bool get googleAvailable;

  Stream<AuthUser?> userChanges();
  AuthUser? get currentUser;

  Future<AuthUser> signInWithEmail(String email, String password);
  Future<AuthUser> signUpWithEmail(String email, String password,
      {String? displayName});
  Future<AuthUser> signInWithGoogle();
  Future<void> sendEmailVerification();

  /// Sunucudan kullanıcıyı yeniler (e-posta doğrulandı mı?).
  Future<AuthUser?> reloadUser();
  Future<void> sendPasswordReset(String email);
  Future<void> signOut();

  /// Hesabı kalıcı olarak siler. Yakın tarihli giriş gerekebilir
  /// ([AuthErrorCode.requiresRecentLogin]).
  Future<void> deleteAccount();

  /// Silme öncesi yeniden doğrulama (e-posta hesapları).
  Future<void> reauthenticateWithPassword(String password);
}

class AuthUser {
  const AuthUser({
    required this.uid,
    required this.email,
    required this.emailVerified,
    required this.providers,
    this.displayName,
  });

  final String uid;
  final String? email;
  final bool emailVerified;
  final String? displayName;
  final List<String> providers; // password, google.com

  bool get isPasswordUser => providers.contains('password');

  /// Google hesapları doğrulanmış kabul edilir; e-posta hesapları için doğrulama
  /// zorunludur.
  bool get needsVerification => isPasswordUser && !emailVerified;
}

enum AuthErrorCode {
  notConfigured,
  invalidEmail,
  emailInUse,
  wrongCredentials,
  userNotFound,
  weakPassword,
  userDisabled,
  network,
  cancelled,
  notVerified,
  requiresRecentLogin,
  tooManyRequests,
  googleFailed,
  accountExistsWithDifferentCredential,
  unknown,
}

class AuthFailure implements Exception {
  const AuthFailure(this.code, [this.debugMessage]);
  final AuthErrorCode code;
  final String? debugMessage;

  /// i18n anahtarı.
  String get messageKey => 'auth.error.${code.name}';

  @override
  String toString() => 'AuthFailure($code)';
}

/// Firebase yapılandırması olmayan derlemeler için. Her çağrı açık bir
/// "yapılandırılmamış" hatası verir; misafir modu etkilenmez.
class UnconfiguredAuthService implements AuthService {
  @override
  bool get isConfigured => false;
  @override
  bool get googleAvailable => false;
  @override
  AuthUser? get currentUser => null;
  @override
  Stream<AuthUser?> userChanges() => Stream.value(null);

  Never _fail() => throw const AuthFailure(AuthErrorCode.notConfigured);

  @override
  Future<AuthUser> signInWithEmail(String e, String p) async => _fail();
  @override
  Future<AuthUser> signUpWithEmail(String e, String p,
          {String? displayName}) async =>
      _fail();
  @override
  Future<AuthUser> signInWithGoogle() async => _fail();
  @override
  Future<void> sendEmailVerification() async => _fail();
  @override
  Future<AuthUser?> reloadUser() async => null;
  @override
  Future<void> sendPasswordReset(String email) async => _fail();
  @override
  Future<void> signOut() async {}
  @override
  Future<void> deleteAccount() async => _fail();
  @override
  Future<void> reauthenticateWithPassword(String password) async => _fail();
}

/// Basit e-posta / parola doğrulama kuralları (UI ve testlerde ortak).
abstract final class AuthValidators {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static bool isEmail(String v) => _email.hasMatch(v.trim());

  /// En az 8 karakter, en az bir harf ve bir rakam.
  static bool isStrongPassword(String v) =>
      v.length >= 8 &&
      RegExp(r'[A-Za-zÇĞİÖŞÜçğıöşü]').hasMatch(v) &&
      RegExp(r'\d').hasMatch(v);
}

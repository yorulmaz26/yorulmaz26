import 'dart:async';

import 'package:dolabimda_ne_var/core/auth/auth_service.dart';

/// Test ortamı kimlik servisi. Firebase Auth Emulator yerine birim/widget
/// testlerinde kullanılır; gerçek ortam testi için bkz. integration_test/.
class FakeAuthService implements AuthService {
  FakeAuthService({this.googleAvailable = true, this.offline = false});

  final _users = <String, ({String password, String uid, bool verified})>{};
  final _ctrl = StreamController<AuthUser?>.broadcast();
  AuthUser? _current;
  bool offline;
  bool requireRecentLoginForDelete = false;
  bool googleCancels = false;
  int verificationEmailsSent = 0;
  int resetEmailsSent = 0;

  @override
  final bool googleAvailable;

  @override
  bool get isConfigured => true;

  @override
  AuthUser? get currentUser => _current;

  @override
  Stream<AuthUser?> userChanges() async* {
    yield _current;
    yield* _ctrl.stream;
  }

  void _emit(AuthUser? u) {
    _current = u;
    _ctrl.add(u);
  }

  void _net() {
    if (offline) throw const AuthFailure(AuthErrorCode.network);
  }

  /// Testte doğrulama bağlantısına tıklanmış gibi.
  void markVerified(String email) {
    final u = _users[email]!;
    _users[email] = (password: u.password, uid: u.uid, verified: true);
  }

  void seedUser(String email, String password,
      {String? uid, bool verified = true}) {
    _users[email] =
        (password: password, uid: uid ?? 'uid-$email', verified: verified);
  }

  AuthUser _user(String email) {
    final u = _users[email]!;
    return AuthUser(
      uid: u.uid,
      email: email,
      emailVerified: u.verified,
      providers: const ['password'],
    );
  }

  @override
  Future<AuthUser> signInWithEmail(String email, String password) async {
    _net();
    if (!AuthValidators.isEmail(email)) {
      throw const AuthFailure(AuthErrorCode.invalidEmail);
    }
    final u = _users[email.trim()];
    if (u == null || u.password != password) {
      throw const AuthFailure(AuthErrorCode.wrongCredentials);
    }
    final au = _user(email.trim());
    _emit(au);
    return au;
  }

  @override
  Future<AuthUser> signUpWithEmail(String email, String password,
      {String? displayName}) async {
    _net();
    if (!AuthValidators.isEmail(email)) {
      throw const AuthFailure(AuthErrorCode.invalidEmail);
    }
    if (_users.containsKey(email.trim())) {
      throw const AuthFailure(AuthErrorCode.emailInUse);
    }
    if (!AuthValidators.isStrongPassword(password)) {
      throw const AuthFailure(AuthErrorCode.weakPassword);
    }
    seedUser(email.trim(), password, verified: false);
    verificationEmailsSent++;
    final au = _user(email.trim());
    _emit(au);
    return au;
  }

  @override
  Future<AuthUser> signInWithGoogle() async {
    _net();
    if (googleCancels) throw const AuthFailure(AuthErrorCode.cancelled);
    const au = AuthUser(
      uid: 'uid-google',
      email: 'google.user@example.com',
      emailVerified: true,
      providers: ['google.com'],
    );
    _emit(au);
    return au;
  }

  @override
  Future<void> sendEmailVerification() async {
    _net();
    verificationEmailsSent++;
  }

  @override
  Future<AuthUser?> reloadUser() async {
    _net();
    final e = _current?.email;
    if (e != null && _users.containsKey(e)) _emit(_user(e));
    return _current;
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    _net();
    if (!AuthValidators.isEmail(email)) {
      throw const AuthFailure(AuthErrorCode.invalidEmail);
    }
    resetEmailsSent++;
  }

  @override
  Future<void> signOut() async => _emit(null);

  @override
  Future<void> deleteAccount() async {
    _net();
    if (requireRecentLoginForDelete) {
      throw const AuthFailure(AuthErrorCode.requiresRecentLogin);
    }
    final e = _current?.email;
    if (e != null) _users.remove(e);
    _emit(null);
  }

  @override
  Future<void> reauthenticateWithPassword(String password) async {
    _net();
    final e = _current?.email;
    if (e == null || _users[e]?.password != password) {
      throw const AuthFailure(AuthErrorCode.wrongCredentials);
    }
    requireRecentLoginForDelete = false;
  }
}

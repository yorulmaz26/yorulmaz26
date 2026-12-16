import 'package:dolabimda_ne_var/core/auth/auth_service.dart';
import 'package:dolabimda_ne_var/core/auth/firebase_auth_service.dart';
import 'package:dolabimda_ne_var/core/localization/strings/all_strings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Firebase hata kodları uygulama kodlarına eşlenir', () {
    const cases = {
      'invalid-email': AuthErrorCode.invalidEmail,
      'email-already-in-use': AuthErrorCode.emailInUse,
      'wrong-password': AuthErrorCode.wrongCredentials,
      'invalid-credential': AuthErrorCode.wrongCredentials,
      'user-not-found': AuthErrorCode.userNotFound,
      'weak-password': AuthErrorCode.weakPassword,
      'user-disabled': AuthErrorCode.userDisabled,
      'network-request-failed': AuthErrorCode.network,
      'too-many-requests': AuthErrorCode.tooManyRequests,
      'requires-recent-login': AuthErrorCode.requiresRecentLogin,
      'account-exists-with-different-credential':
          AuthErrorCode.accountExistsWithDifferentCredential,
      'something-new': AuthErrorCode.unknown,
    };
    cases.forEach((code, expected) {
      expect(FirebaseAuthService.mapFirebaseCode(code), expected, reason: code);
    });
  });

  test('her hata kodunun altı dilde mesajı var', () {
    for (final c in AuthErrorCode.values) {
      final key = AuthFailure(c).messageKey;
      expect(allStrings.containsKey(key), isTrue, reason: key);
    }
  });
}

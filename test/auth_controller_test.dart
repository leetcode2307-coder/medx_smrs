import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medx/auth/data/auth_repository.dart';
import 'package:medx/auth/data/auth_service.dart';
import 'package:medx/auth/logic/auth_controller.dart';

class _FakeAuthRepository extends AuthRepository {
  _FakeAuthRepository({
    this.onSignup,
    this.onLogin,
    this.onGoogle,
    this.onReset,
  }) : super(_UnusedAuthService());

  final Future<void> Function(String email, String password, String username)?
      onSignup;
  final Future<void> Function(String email, String password)? onLogin;
  final Future<bool> Function()? onGoogle;
  final Future<void> Function(String email)? onReset;

  @override
  Future<void> signup(String email, String password, String username) async {
    await onSignup?.call(email, password, username);
  }

  @override
  Future<void> login(String email, String password) async {
    await onLogin?.call(email, password);
  }

  @override
  Future<bool> signInWithGoogle() async {
    return (await onGoogle?.call()) ?? true;
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    await onReset?.call(email);
  }
}

class _UnusedAuthService implements AuthService {
  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('AuthController validation', () {
    test('rejects blank/whitespace and invalid emails on signup', () async {
      final controller = AuthController(_FakeAuthRepository());

      expect(await controller.signup('   ', 'secret1', 'Alice'),
          'All fields are required.');
      expect(await controller.signup('not-an-email', 'secret1', 'Alice'),
          'Please enter a valid email address.');
      expect(await controller.signup('alice@example.com', '12345', 'Alice'),
          'Password must be at least 6 characters.');
    });

    test('trims email and username while preserving password', () async {
      String? seenEmail;
      String? seenPassword;
      String? seenUsername;

      final controller = AuthController(_FakeAuthRepository(
        onSignup: (email, password, username) async {
          seenEmail = email;
          seenPassword = password;
          seenUsername = username;
        },
      ));

      final error = await controller.signup(
        '  alice@example.com  ',
        '  pass with spaces  ',
        '  Alice  ',
      );

      expect(error, isNull);
      expect(seenEmail, 'alice@example.com');
      expect(seenPassword, '  pass with spaces  ');
      expect(seenUsername, 'Alice');
    });

    test('validates login and password reset emails', () async {
      final controller = AuthController(_FakeAuthRepository());

      expect(await controller.login(' ', 'secret1'),
          'Email and password are required.');
      expect(await controller.login('bad', 'secret1'),
          'Please enter a valid email address.');
      expect(await controller.sendPasswordReset('  '),
          'Please enter your email first.');
      expect(await controller.sendPasswordReset('bad'),
          'Please enter a valid email address.');
    });
  });

  group('AuthController error mapping', () {
    test('maps FirebaseAuthException codes and null messages safely', () async {
      final controller = AuthController(_FakeAuthRepository(
        onLogin: (_, __) async =>
            throw FirebaseAuthException(code: 'invalid-credential'),
        onGoogle: () async =>
            throw FirebaseAuthException(code: 'unauthorized-domain'),
        onReset: (_) async =>
            throw FirebaseAuthException(code: 'unknown-custom-code'),
      ));

      expect(await controller.login('a@b.com', 'secret1'),
          'Incorrect email or password.');
      expect(
        await controller.signInWithGoogle(),
        'This domain is not authorized for sign-in in Firebase Console.',
      );
      expect(
        await controller.sendPasswordReset('a@b.com'),
        'Authentication failed (unknown-custom-code).',
      );
    });

    test('handles non-Firebase exceptions without crashing', () async {
      final controller = AuthController(_FakeAuthRepository(
        onLogin: (_, __) async => throw StateError('offline'),
      ));

      expect(
        await controller.login('a@b.com', 'secret1'),
        'Unable to complete authentication. Please try again.',
      );
    });

    test('treats cancelled Google sign-in without an error message', () async {
      final controller = AuthController(_FakeAuthRepository(
        onGoogle: () async =>
            throw FirebaseAuthException(code: 'popup-closed-by-user'),
      ));

      expect(await controller.signInWithGoogle(), isNull);
    });
  });
}

import 'package:medx/auth/data/auth_repository.dart';
import 'package:medx/auth/data/auth_service.dart';

class AuthController {
  final AuthRepository authRepository;

  AuthController(this.authRepository);

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static bool isValidEmail(String email) => _emailPattern.hasMatch(email);

  // ================= SIGNUP =================
  Future<String?> signup(
      String email, String password, String username) async {
    final cleanEmail = email.trim();
    final cleanUsername = username.trim();

    if (cleanEmail.isEmpty || password.isEmpty || cleanUsername.isEmpty) {
      return 'All fields are required.';
    }

    if (!isValidEmail(cleanEmail)) {
      return 'Please enter a valid email address.';
    }

    if (password.length < 6) {
      return 'Password must be at least 6 characters.';
    }

    try {
      await authRepository.signup(cleanEmail, password, cleanUsername);
      return null;
    } catch (e) {
      return AuthService.mapError(e);
    }
  }

  // ================= LOGIN =================
  Future<String?> login(String email, String password) async {
    final cleanEmail = email.trim();

    if (cleanEmail.isEmpty || password.isEmpty) {
      return 'Email and password are required.';
    }

    if (!isValidEmail(cleanEmail)) {
      return 'Please enter a valid email address.';
    }

    try {
      await authRepository.login(cleanEmail, password);
      return null;
    } catch (e) {
      return AuthService.mapError(e);
    }
  }

  Future<String?> signInWithGoogle() async {
    try {
      await authRepository.signInWithGoogle();
      return null;
    } catch (e) {
      if (AuthService.isCancellation(e)) {
        return null;
      }
      return AuthService.mapError(e);
    }
  }

  Future<String?> sendPasswordReset(String email) async {
    final cleanEmail = email.trim();

    if (cleanEmail.isEmpty) {
      return 'Please enter your email first.';
    }

    if (!isValidEmail(cleanEmail)) {
      return 'Please enter a valid email address.';
    }

    try {
      await authRepository.sendPasswordReset(cleanEmail);
      return null;
    } catch (e) {
      return AuthService.mapError(e);
    }
  }

  Future<void> logout() async {
    await authRepository.logout();
  }
}
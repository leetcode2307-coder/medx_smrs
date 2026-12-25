import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:medx/HomeScreen.dart';
import 'package:medx/auth/data/auth_service.dart';
import 'package:medx/auth/ui/login_screen.dart';
import 'package:medx/auth/ui/signup_screen.dart';
import 'package:medx/firebase_options.dart';
import 'package:medx/onboarding/onboarding_screen.dart';
import 'package:medx/onboarding/onboarding_service.dart';
import 'package:medx/services/notification_service.dart';
import 'package:medx/services/permission_service.dart';
import 'package:medx/theme/app_theme.dart';
import 'package:medx/theme/theme_controller.dart';

final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await NotificationService.init();
  await PermissionService.requestNotificationPermission();
  await ThemeController.instance.load();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.instance,
      builder: (context, themeMode, _) {
        return MaterialApp(
          scaffoldMessengerKey: _scaffoldMessengerKey,
          debugShowCheckedModeBanner: false,
          title: 'MedX',
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: themeMode,
          home: const AppRoot(),
        );
      },
    );
  }
}

class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  final AuthService _authService = AuthService();
  StreamSubscription<User?>? _authSubscription;

  bool? _isFirstTime;
  bool _authResolved = false;
  bool _showSignup = false;
  User? _user;

  @override
  void initState() {
    super.initState();
    _initApp();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  Future<void> _initApp() async {
    // Check onboarding first
    final firstTime = await OnboardingService.isFirstTime();
    if (!mounted) return;
    setState(() {
      _isFirstTime = firstTime;
    });

    // Listen to auth changes (cancelled in dispose)
    _authSubscription =
        FirebaseAuth.instance.authStateChanges().listen((currentUser) {
      if (!mounted) return;
      setState(() {
        _user = currentUser;
        _authResolved = true;
        if (currentUser != null) {
          _showSignup = false;
        }
      });
    });

    // On web, surface errors from redirect-based Google sign-in fallback
    if (kIsWeb) {
      final redirectError = await _authService.getRedirectError();
      if (!mounted || redirectError == null) return;
      _scaffoldMessengerKey.currentState?.showSnackBar(
        SnackBar(content: Text(redirectError)),
      );
    }
  }

  void _completeOnboarding() {
    if (!mounted) return;
    setState(() {
      _isFirstTime = false;
      _showSignup = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Show splash while checking onboarding or initial auth state
    if (_isFirstTime == null || (!_authResolved && _isFirstTime == false)) {
      return const SplashScreen();
    }

    // Show onboarding if first time (never replaces AppRoot)
    if (_isFirstTime == true) {
      return OnboardingScreen(onComplete: _completeOnboarding);
    }

    // Keyed by uid so switching accounts resets HomeScreen state cleanly
    final currentUser = _user;
    if (currentUser != null) {
      return HomeScreen(key: ValueKey(currentUser.uid));
    }

    // Toggle between login and signup without unmounting AppRoot
    if (_showSignup) {
      return SignupScreen(
        onSwitchToLogin: () => setState(() => _showSignup = false),
      );
    }

    return LoginScreen(
      onSwitchToSignup: () => setState(() => _showSignup = true),
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
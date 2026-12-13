import 'package:flutter/material.dart';

import '../screens/auth/login_signup_screen.dart';

// todo: Listen to FirebaseAuth.instance.authStateChanges() for clean sign-in / sign-out routing
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return const LoginSignupScreen();
  }
}

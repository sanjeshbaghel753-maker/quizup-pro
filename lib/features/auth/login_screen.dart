import 'package:flutter/material.dart';
import '../../core/services/auth_service.dart';
import '../home/home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _auth = AuthService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: () async {

            // ✅ context से पहले navigator & messenger ले लो
            final navigator = Navigator.of(context);
            final messenger = ScaffoldMessenger.of(context);

            try {
              final user = await _auth.signInWithGoogle();

              if (!mounted) return;

              if (user != null) {
                navigator.pushReplacement(
                  MaterialPageRoute(
                    builder: (_) => const HomeScreen(),
                  ),
                );
              } else {
                messenger.showSnackBar(
                  const SnackBar(content: Text("Login cancelled")),
                );
              }

            } catch (e) {
              if (!mounted) return;

              messenger.showSnackBar(
                SnackBar(content: Text("Login failed: $e")),
              );
            }
          },
          child: const Text("Sign in with Google"),
        ),
      ),
    );
  }
}
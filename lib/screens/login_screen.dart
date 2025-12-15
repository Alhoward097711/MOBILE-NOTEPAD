import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  final String? prefilledUsername; // New parameter

  const LoginScreen({super.key, this.prefilledUsername});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late TextEditingController usernameCtrl;
  final TextEditingController passwordCtrl = TextEditingController();
  final userBox = Hive.box('userBox');

  @override
  void initState() {
    super.initState();
    // Prefill username if passed from signup
    usernameCtrl = TextEditingController(text: widget.prefilledUsername ?? '');
  }

  void login() {
    final storedUsername = userBox.get('username');
    final storedPassword = userBox.get('password');

    if (usernameCtrl.text == storedUsername &&
        passwordCtrl.text == storedPassword) {
      userBox.put('loggedIn', true);
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid username or password")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Login")),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            TextField(
              controller: usernameCtrl,
              decoration: const InputDecoration(labelText: "Username"),
            ),
            TextField(
              controller: passwordCtrl,
              decoration: const InputDecoration(labelText: "Password"),
              obscureText: true,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: login,
              child: const Text("Login"),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SignupScreen()),
                );
              },
              child: const Text("Don't have an account? Sign Up"),
            ),
          ],
        ),
      ),
    );
  }
}

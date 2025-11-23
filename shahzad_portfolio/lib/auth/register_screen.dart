import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_repository.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool loading = false;
  late final AuthRepository _repo;

  @override
  void initState() {
    super.initState();
    _repo = AuthRepository(Supabase.instance.client);
  }

  Future<void> _register() async {
    if (loading) return;
    setState(() => loading = true);
    try {
      final email = emailController.text.trim();
      final password = passwordController.text;
      if (email.isEmpty || password.length < 6) {
        _show('Valid email & 6+ char password required');
        return;
      }
      final res = await _repo.signUp(email: email, password: password);
      if (res.user == null) {
        _show('Sign up failed');
      } else {
        _show('Verification email sent (if enabled)');
        Navigator.pop(context);
      }
    } on AuthException catch (e) {
      _show(e.message);
    } catch (e) {
      _show('Unexpected: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void _show(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
            ),
            TextField(
              controller: passwordController,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: loading ? null : _register,
              child: Text(loading ? 'Creating...' : 'Create Account'),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../providers/auth_provider.dart';
import 'package:provider/provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _firstName = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;

  Future<void> _register() async {
    setState(() => _loading = true);
    try {
      await context.read<AuthProvider>().register(
        _username.text, _email.text, _firstName.text, _password.text,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Compte créé ! Connectez-vous.')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(backgroundColor: const Color(0xFF0F172A), foregroundColor: Colors.white),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(controller: _username, style: const TextStyle(color: Colors.white), decoration: _dec('Pseudo')),
            const SizedBox(height: 12),
            TextField(controller: _email, style: const TextStyle(color: Colors.white), decoration: _dec('Email')),
            const SizedBox(height: 12),
            TextField(controller: _firstName, style: const TextStyle(color: Colors.white), decoration: _dec('Prénom')),
            const SizedBox(height: 12),
            TextField(controller: _password, obscureText: true, style: const TextStyle(color: Colors.white), decoration: _dec('Mot de passe')),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _register,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF38BDF8), foregroundColor: const Color(0xFF0F172A), padding: const EdgeInsets.symmetric(vertical: 16)),
                child: _loading ? const CircularProgressIndicator() : const Text('S\'inscrire'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _dec(String l) => InputDecoration(labelText: l, labelStyle: const TextStyle(color: Colors.white70), filled: true, fillColor: const Color(0xFF1E293B), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)));
}

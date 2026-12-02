// lib/screens/auth/register_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vitrine_app/app.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final msg = await context.read<AuthProvider>().register(
          name: _name.text.trim(),
          email: _email.text.trim(),
          password: _password.text,
          phone: _phone.text.trim(),
        );
    if (!mounted) return;
    if (msg != null) showMessage(context, msg);
    // Logged in, or account created: either way go back.
    if (msg == null || msg.startsWith('Account created')) Navigator.pop(context);
  }

  InputDecoration _deco(String label, IconData icon) => InputDecoration(
      labelText: label, prefixIcon: Icon(icon), border: const OutlineInputBorder());

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<AuthProvider>().loading;
    const gap = SizedBox(height: 14);
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _form,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              TextFormField(controller: _name, decoration: _deco('Full name', Icons.person_outline),
                  validator: (v) => v == null || v.trim().length < 3 ? 'Enter your full name' : null),
              gap,
              TextFormField(controller: _email, keyboardType: TextInputType.emailAddress,
                  decoration: _deco('Email', Icons.email_outlined),
                  validator: (v) => v == null || !v.contains('@') || !v.contains('.')
                      ? 'Enter a valid email' : null),
              gap,
              TextFormField(controller: _phone, keyboardType: TextInputType.phone,
                  decoration: _deco('Phone (optional), e.g. +9665...', Icons.phone_outlined),
                  validator: (v) => v != null && v.isNotEmpty && v.length < 9
                      ? 'Enter a valid phone number' : null),
              gap,
              TextFormField(controller: _password, obscureText: true,
                  decoration: _deco('Password', Icons.lock_outline),
                  validator: (v) => v == null || v.length < 6 ? 'At least 6 characters' : null),
              gap,
              TextFormField(controller: _confirm, obscureText: true,
                  decoration: _deco('Confirm password', Icons.lock_outline),
                  validator: (v) => v != _password.text ? 'Passwords do not match' : null),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: loading ? null : _submit,
                child: loading
                    ? const SizedBox(width: 20, height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Register'),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

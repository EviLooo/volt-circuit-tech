// lib/screens/auth/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vitrine_app/app.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  String email = '';
  bool loading = true, saving = false;
  String? error;

  String get _uid => supabase.auth.currentUser!.id;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { loading = true; error = null; });
    try {
      final row = await supabase.from('profiles').select().eq('id', _uid).single();
      _name.text = str(row['full_name']);
      _phone.text = str(row['phone']);
      email = str(row['email']);
    } catch (e) {
      error = friendlyError(e);
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => saving = true);
    try {
      await supabase.from('profiles')
          .update({'full_name': _name.text.trim(), 'phone': _phone.text.trim()})
          .eq('id', _uid);
      if (mounted) showMessage(context, 'Profile saved');
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(e));
    }
    if (mounted) setState(() => saving = false);
  }

  Future<void> _logout() async {
    final auth = context.read<AuthProvider>();
    Navigator.of(context).popUntil((r) => r.isFirst);
    await auth.logout(); // main.dart shows Login automatically
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (loading) {
      body = const LoadingView();
    } else if (error != null) {
      body = ErrorView(message: error!, onRetry: _load);
    } else {
      body = ListView(padding: const EdgeInsets.all(24), children: [
        const CircleAvatar(radius: 40, child: Icon(Icons.person, size: 40)),
        const SizedBox(height: 8),
        Text(email, textAlign: TextAlign.center),
        const SizedBox(height: 24),
        Form(
          key: _form,
          child: Column(children: [
            TextFormField(controller: _name,
                decoration: const InputDecoration(labelText: 'Full name', border: OutlineInputBorder()),
                validator: (v) => v == null || v.trim().length < 3 ? 'Enter your full name' : null),
            const SizedBox(height: 14),
            TextFormField(controller: _phone, keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone', border: OutlineInputBorder()),
                validator: (v) => v != null && v.isNotEmpty && v.length < 9
                    ? 'Enter a valid phone number' : null),
          ]),
        ),
        const SizedBox(height: 20),
        FilledButton(onPressed: saving ? null : _save,
            child: Text(saving ? 'Saving...' : 'Save changes')),
        const SizedBox(height: 12),
        OutlinedButton.icon(onPressed: _logout, icon: const Icon(Icons.logout),
            label: const Text('Log out')),
      ]);
    }
    return Scaffold(appBar: AppBar(title: const Text('My profile')), body: body);
  }
}

// lib/providers/auth_provider.dart
import 'package:flutter/material.dart';
import 'package:vitrine_app/app.dart';

class AuthProvider extends ChangeNotifier {
  bool loading = false;

  /// Each method returns null on success, or a message to show.
  Future<String?> login(String email, String password) => _run(() async {
        await supabase.auth.signInWithPassword(email: email, password: password);
        return null;
      });

  Future<String?> register({required String name, required String email,
          required String password, required String phone}) =>
      _run(() async {
        final res = await supabase.auth.signUp(email: email, password: password, data: {
          'full_name': name,
          'group_code': groupCode, // always GRP02
          if (phone.isNotEmpty) 'phone': phone,
        });
        return res.session == null
            ? 'Account created. Confirm your email if asked, then log in.'
            : null;
      });

  Future<void> logout() => supabase.auth.signOut();

  Future<String?> _run(Future<String?> Function() action) async {
    loading = true;
    notifyListeners();
    try {
      return await action();
    } catch (e) {
      return friendlyError(e);
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}

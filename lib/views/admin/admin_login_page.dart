import 'package:flutter/material.dart';

import '../../models/account_role.dart';
import '../../models/user_profile.dart';
import '../../services/profile_store.dart';
import '../../services/user_repository.dart';
import '../../theme/app_text_styles.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../widgets/form_field_box.dart';
import 'admin_widgets.dart';

/// Sign-in for Admin accounts only.
class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key});

  @override
  State<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _auth = AuthViewModel();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _auth.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);

    String? problem;
    UserProfile? profile;
    final ok = await _auth.signIn(
      email: _email.text.trim(),
      password: _password.text,
    );
    if (!ok) {
      problem = _auth.errorMessage ?? 'Could not sign in.';
    } else {
      try {
        profile = await UserRepository.instance.load();
        if (profile?.role != AccountRole.admin) {
          problem = 'This account is not an Admin account.';
          await UserRepository.instance.signOut();
        }
      } catch (_) {
        problem = 'Could not load your profile. Try again.';
      }
    }

    if (!mounted) return;
    setState(() => _busy = false);
    if (problem != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(problem)));
      return;
    }
    ProfileStore.instance.signIn(profile!);
    Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Login')),
      body: Form(
        key: _form,
        child: AdminPage(
          children: [
            Text('Mentora Admin', style: AppText.greeting),
            const SizedBox(height: 24),
            FormFieldBox(
              label: 'Email address',
              controller: _email,
              hint: 'admin@example.com',
              keyboardType: TextInputType.emailAddress,
              validator: (v) => (v == null || !v.contains('@'))
                  ? 'Enter a valid email'
                  : null,
            ),
            const SizedBox(height: 16),
            FormFieldBox(
              label: 'Password',
              controller: _password,
              hint: 'Enter your password',
              obscureText: true,
              validator: (v) =>
              (v == null || v.isEmpty) ? 'Password is required' : null,
            ),
            const SizedBox(height: 24),
            AdminButton(
              _busy ? 'Signing in...' : 'Sign in',
              onPressed: _busy ? null : _signIn,
            ),
          ],
        ),
      ),
    );
  }
}
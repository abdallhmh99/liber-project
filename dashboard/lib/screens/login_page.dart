import 'package:flutter/material.dart';

import '../services/dashboard_api.dart';
import '../theme/app_theme.dart';
import '../widgets/brand.dart';
import '../widgets/panel.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    required this.api,
    required this.onSignedIn,
    required this.onPreview,
  });

  final DashboardApi api;
  final ValueChanged<String> onSignedIn;
  final VoidCallback onPreview;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final phone = TextEditingController();
  final password = TextEditingController();
  bool hidePassword = true;
  bool signingIn = false;
  String? error;

  @override
  void dispose() {
    phone.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> signIn() async {
    if (signingIn || phone.text.trim().isEmpty || password.text.isEmpty) return;
    setState(() {
      signingIn = true;
      error = null;
    });
    try {
      final token = await widget.api.signIn(phone.text.trim(), password.text);
      if (mounted) widget.onSignedIn(token);
    } on DashboardApiError catch (failure) {
      if (mounted) setState(() => error = failure.message);
    } catch (_) {
      if (mounted) setState(() => error = 'Could not sign in.');
    } finally {
      if (mounted) setState(() => signingIn = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: plum,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 410),
            child: Column(
              children: [
                const LibraryBrand(),
                const SizedBox(height: 30),
                Panel(
                  padding: 24,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('Owner sign in', style: sectionTitle),
                      const SizedBox(height: 8),
                      const Text(
                        'Preview the dashboard without entering your credentials.',
                        style: TextStyle(color: muted),
                      ),
                      const SizedBox(height: 24),
                      TextField(
                        controller: phone,
                        enabled: !signingIn,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Phone number',
                        ),
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: password,
                        enabled: !signingIn,
                        onChanged: (_) => setState(() {}),
                        onSubmitted: (_) => signIn(),
                        obscureText: hidePassword,
                        autocorrect: false,
                        enableSuggestions: false,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          suffixIcon: IconButton(
                            tooltip: hidePassword
                                ? 'Show password'
                                : 'Hide password',
                            onPressed: () =>
                                setState(() => hidePassword = !hidePassword),
                            icon: Icon(
                              hidePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      if (error != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            error!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      FilledButton(
                        onPressed:
                            signingIn ||
                                phone.text.trim().isEmpty ||
                                password.text.isEmpty
                            ? null
                            : signIn,
                        child: Text(signingIn ? 'Signing in…' : 'Sign in'),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton(
                        onPressed: signingIn ? null : widget.onPreview,
                        child: const Text('Preview dashboard'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

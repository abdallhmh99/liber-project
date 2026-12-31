import 'package:flutter/material.dart';
import 'package:mobile/theme/app_background.dart';
import 'package:mobile/theme/app_theme.dart';
import 'package:mobile/widgets/primary_button.dart';
import 'package:mobile/theme/title_design.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});
  @override
  State createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _resetPassword() {
    final phone = _phoneController.text.trim();
    final password = _passwordController.text;
    if (phone.isEmpty || password.isEmpty || _confirmController.text.isEmpty) {
      _showMessage('Please fill in all fields');
      return;
    }

    if (password != _confirmController.text) {
      _showMessage("The two passwords don't match");
      return;
    }

    // UI only: the password is not actually changed.
    _showMessage('Password changed. You can sign in now.');
    Navigator.pop(context);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const BackButton(color: AppColors.gold),
      ),
      body: AppBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OrnamentedTitle(
                    title: 'Reset Password',
                    color: AppColors.goldLight,
                    style: TextStyle(
                      color: AppColors.gold,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Image.asset(
                        'lib/assets/images/login_window.png',
                        width: 350,
                        height: 450,
                        fit: BoxFit.fill,
                      ),
                      Positioned(
                        top: 80,
                        left: 35,
                        right: 35,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              style: const TextStyle(
                                color: AppColors.lightText,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Phone Number',
                                labelStyle: TextStyle(color: AppColors.gold),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _passwordController,
                              obscureText: true,
                              style: const TextStyle(
                                color: AppColors.lightText,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'New Password',
                                labelStyle: TextStyle(color: AppColors.gold),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _confirmController,
                              obscureText: true,
                              style: const TextStyle(
                                color: AppColors.lightText,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Confirm Password',
                                labelStyle: TextStyle(color: AppColors.gold),
                              ),
                            ),

                            const SizedBox(height: 20),
                            PrimaryButton(
                              label: 'Change Password',
                              onPressed: _resetPassword,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

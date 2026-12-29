import 'package:flutter/material.dart';
import 'package:mobile/theme/app_theme.dart';
import 'package:mobile/screens/home_page.dart';

import 'package:mobile/widgets/primary_button.dart';
import 'package:mobile/theme/title_design.dart';
import 'package:mobile/screens/creat_member_page.dart';
import 'package:mobile/models/api_error.dart';
import 'package:mobile/services/auth_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool isPasswordVisible = false;
  bool rememberMe = false;
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService.shared;
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submitLogin() async {
    final phone = _phoneController.text.trim();
    final password = _passwordController.text;

    if (phone.isEmpty || password.isEmpty) {
      _showMessage('Enter your phone number and password');
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _authService.login(phone, password);
      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomePage()),
        (_) => false,
      );
    } on ApiError catch (error) {
      if (!mounted) return;

      _showMessage(error.message);
    } catch (error) {
      debugPrint('Login failed: $error');
      if (!mounted) return;

      _showMessage('Login failed');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Logo and Library Name
                Image.asset(
                  'lib/assets/images/logo.png',
                  width: 80,
                  height: 80,
                ),
                const SizedBox(height: 12),

                Text(
                  'DAMASCUS\nUNIVERSITY',
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 5),
                Text(
                  '✦──✦ LIBRARY ✦──✦',
                  style: TextStyle(color: AppColors.goldLight, fontSize: 14),
                ),

                const SizedBox(height: 20),

                Transform.translate(
                  offset: const Offset(0, 20),
                  child: OrnamentedTitle(
                    title: 'Member Sign In',
                    color: AppColors.goldLight,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.gold,
                    ),
                  ),
                ),
                // Login Panel
                const SizedBox(height: 5),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Image.asset(
                        'lib/assets/images/login_window.png',
                        width: 400,
                        height: 400,
                        fit: BoxFit.fill,
                      ),

                      Positioned(
                        top: 80,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: SizedBox(
                            width: 220,
                            height: 45,
                            child: TextField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              style: const TextStyle(
                                color: AppColors.lightText,
                              ),
                              decoration: InputDecoration(
                                hintText: '  Phone Number',
                                prefixIcon: const Icon(Icons.phone),
                                filled: true,
                                fillColor: AppColors.card,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 150,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: SizedBox(
                            width: 220,
                            height: 45,
                            child: TextField(
                              controller: _passwordController,
                              style: const TextStyle(
                                color: AppColors.lightText,
                              ),
                              obscureText: !isPasswordVisible,
                              decoration: InputDecoration(
                                hintText: 'Password',
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    isPasswordVisible
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      isPasswordVisible = !isPasswordVisible;
                                    });
                                  },
                                ),
                                filled: true,
                                fillColor: AppColors.card,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 190,
                        left: 35,
                        right: 35,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            children: [
                              Checkbox(
                                value: rememberMe,
                                onChanged: (value) {
                                  setState(() {
                                    rememberMe = value!;
                                  });
                                },
                                activeColor: AppColors.gold,
                              ),
                              const Text(
                                'Remember Me',
                                style: TextStyle(
                                  color: AppColors.lightText,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(width: 6),
                              TextButton(
                                onPressed: () {
                                  // TODO: Forget Password
                                },
                                child: const Text(
                                  'Forget Password?',
                                  style: TextStyle(
                                    color: AppColors.lightText,
                                    fontSize: 12,
                                    decoration: TextDecoration.underline,
                                    decorationColor: AppColors.lightText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 240,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: SizedBox(
                            width: 220,
                            height: 50,
                            child: PrimaryButton(
                              label: 'Enter Library',
                              onPressed: _submitLogin,
                              isLoading: _isLoading,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 290,
                        left: 35,
                        right: 35,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'New Reader?',
                                style: TextStyle(
                                  color: AppColors.gold,
                                  fontSize: 13,
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => CreatMemberPage(
                                        authService: _authService,
                                      ),
                                    ),
                                  );
                                },
                                child: const Text(
                                  'Create Library Card',
                                  style: TextStyle(
                                    color: AppColors.gold,
                                    fontSize: 13,
                                    decoration: TextDecoration.underline,
                                    decorationColor: AppColors.gold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const HomePage()),
                  ),
                  child: const Text(
                    'Preview Library',
                    style: TextStyle(color: AppColors.goldLight),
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

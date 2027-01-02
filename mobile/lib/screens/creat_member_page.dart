import 'package:flutter/material.dart';
import 'package:mobile/theme/app_background.dart';
import 'package:mobile/theme/app_theme.dart';
import 'package:mobile/widgets/primary_button.dart';
import 'package:mobile/theme/title_design.dart';
import 'package:mobile/screens/home_page.dart';
import 'package:mobile/models/api_error.dart';
import 'package:mobile/services/auth_service.dart';

class CreatMemberPage extends StatefulWidget {
  const CreatMemberPage({super.key, required this.authService});

  final AuthService authService;

  @override
  State<CreatMemberPage> createState() => _CreatMemberPageState();
}

class _CreatMemberPageState extends State<CreatMemberPage> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isCreating = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _createAccount() async {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmation = _confirmPasswordController.text;

    if (name.isEmpty || phone.isEmpty || password.isEmpty) {
      _showMessage('Enter Your Phone ,Name and password');
      return;
    }

    if (password != confirmation) {
      _showMessage('The Tow password dont Match');
      return;
    }

    setState(() => _isCreating = true);

    try {
      await widget.authService.register(
        DateTime.now().microsecondsSinceEpoch,
        name,
        phone,
        'borrower',
        'ar',
        '',
        '',
        email,
      );

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomePage()),
        (route) => false,
      );
    } on ApiError catch (error) {
      if (mounted) _showMessage(error.message);
    } catch (error) {
      debugPrint('Registration failed: $error');
      if (mounted) _showMessage('Registration failed');
    } finally {
      if (mounted) {
        setState(() => _isCreating = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.gold),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: AppBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 20),

                  const Text(
                    'CREATE YOUR',
                    style: TextStyle(
                      color: AppColors.gold,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),

                  const Text(
                    'LIBRARY CARD',
                    style: TextStyle(
                      color: AppColors.gold,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 3,
                    ),
                  ),

                  const SizedBox(height: 20),

                  OrnamentedTitle(
                    title: 'Your next chapter begins here',
                    color: AppColors.goldLight,
                    style: TextStyle(
                      color: AppColors.goldGlow,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Image.asset(
                        'lib/assets/images/login_window.png',
                        width: 350,
                        height: 550,
                        fit: BoxFit.fill,
                      ),

                      Positioned(
                        top: 65,
                        left: 35,
                        right: 35,
                        child: Column(
                          children: [
                            const SizedBox(height: 10),
                            TextField(
                              controller: _nameController,
                              style: const TextStyle(
                                color: AppColors.lightText,
                              ),
                              decoration: InputDecoration(
                                labelText: 'Full Name',
                                labelStyle: TextStyle(color: AppColors.gold),
                              ),
                            ),

                            const SizedBox(height: 10),

                            TextField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              style: const TextStyle(
                                color: AppColors.lightText,
                              ),
                              decoration: InputDecoration(
                                labelText: 'Phone Number',
                                labelStyle: TextStyle(color: AppColors.gold),
                              ),
                            ),

                            const SizedBox(height: 10),

                            TextField(
                              controller: _emailController,
                              style: const TextStyle(
                                color: AppColors.lightText,
                              ),
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                labelText: 'Email',
                                labelStyle: TextStyle(color: AppColors.gold),
                              ),
                            ),

                            const SizedBox(height: 10),

                            TextField(
                              controller: _passwordController,
                              style: const TextStyle(
                                color: AppColors.lightText,
                              ),
                              obscureText: true,
                              decoration: InputDecoration(
                                labelText: 'Password',
                                labelStyle: TextStyle(color: AppColors.gold),
                              ),
                            ),

                            const SizedBox(height: 10),

                            TextField(
                              controller: _confirmPasswordController,
                              style: const TextStyle(
                                color: AppColors.lightText,
                              ),
                              obscureText: true,
                              decoration: InputDecoration(
                                labelText: 'Confirm Password',
                                labelStyle: TextStyle(color: AppColors.gold),
                              ),
                            ),
                            const SizedBox(height: 15),

                            SizedBox(
                              width: 220,
                              height: 48,
                              child: PrimaryButton(
                                label: 'Create Account',
                                onPressed: _createAccount,
                                isLoading: _isCreating,
                              ),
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

import 'package:flutter/material.dart';
import 'package:mobile/theme/app_theme.dart';
import 'package:mobile/widgets/primary_button.dart';
import 'package:mobile/theme/title_design.dart';
import 'package:mobile/screens/creat_member_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool isPasswordVisible = false;
  bool rememberMe = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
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

                _loginPanel(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _loginPanel() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 390,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Background Image
              Image.asset(
                'lib/assets/images/login_window.png',
                width: 400,
                height: 400,
                fit: BoxFit.fill,
              ),
              Positioned(
                top: 80,
                left: 70,
                child: SizedBox(
                  width: 220,
                  height: 45,
                  child: TextField(
                    style: const TextStyle(color: AppColors.lightText),
                    decoration: InputDecoration(
                      hintText: '  Email/Phone Number',
                      prefixIcon: const Icon(Icons.person_outline),
                      filled: true,
                      fillColor: AppColors.card,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 150,
                left: 70,
                child: SizedBox(
                  width: 220,
                  height: 45,
                  child: TextField(
                    style: const TextStyle(color: AppColors.lightText),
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
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 190,
                left: 70,
                width: 240,
                child: _loginOptions(),
              ),
              Positioned(
                top: 240,
                left: 70,
                child: SizedBox(
                  width: 220,
                  height: 50,
                  child: PrimaryButton(
                    label: 'Enter Library',
                    onPressed: () {
                      // In the UI preview, return to the library without signing in.
                      Navigator.maybePop(context);
                    },
                  ),
                ),
              ),
              Positioned(
                top: 290,
                left: 90,
                right: 90,
                child: _registrationLink(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _loginOptions() {
    return FittedBox(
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
            style: TextStyle(color: AppColors.lightText, fontSize: 12),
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
    );
  }

  Widget _registrationLink() {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'New Reader?',
            style: TextStyle(color: AppColors.gold, fontSize: 13),
          ),
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CreatMemberPage(),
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
    );
  }
}

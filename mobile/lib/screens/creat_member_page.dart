import 'package:flutter/material.dart';
import 'package:mobile/theme/app_background.dart';
import 'package:mobile/theme/app_theme.dart';
import 'package:mobile/widgets/primary_button.dart';
import 'package:mobile/theme/title_design.dart';

class CreatMemberPage extends StatelessWidget {
  const CreatMemberPage({super.key});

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
                                onPressed: () {
                                  // TODO: Create Member
                                  // home pageبتودي ع نفس الصفحة الاساسية
                                },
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

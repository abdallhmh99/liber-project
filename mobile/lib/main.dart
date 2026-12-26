import 'package:flutter/material.dart';

import 'package:mobile/theme/app_background.dart';
import 'package:mobile/theme/app_theme.dart';
import 'package:mobile/widgets/app_card.dart';
import 'package:mobile/widgets/primary_button.dart';
import 'package:mobile/screens/home_page.dart';
import 'package:mobile/screens/login_page.dart';
import 'package:mobile/services/local_json.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Damascus University Library',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      builder: (context, child) => AppBackground(child: child!),
      home: const LoginPage(),
    );
  }
}

class LibraryPreviewPage extends StatelessWidget {
  const LibraryPreviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: AppCard(
              title: 'Damascus University Library',
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Welcome to the library',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'This is a preview of the shared card and button widgets.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: AppColors.lightText),
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: 'Enter Library',
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('PrimaryButton works!')),
                      );
                    },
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

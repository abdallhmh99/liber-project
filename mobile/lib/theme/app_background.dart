// =============================================================================
//  app_background.dart  —  خلفية تطبيق Damascus University Library
//  ملف مستقل: ألوان الخلفية + التدرج + ودجت AppBackground
//
//  لا يحتاج أي مكتبة خارجية (Flutter فقط).
//
//  الاستخدام في main.dart:
//    MaterialApp(
//      theme: AppTheme.build(),   // مع transparentScaffold: true (الافتراضي)
//      builder: (context, child) => AppBackground(child: child!),
//    )
//
//  ملاحظة: يجب أن يكون scaffoldBackgroundColor شفافاً (Colors.transparent)
//  حتى تظهر هذه الخلفية خلف كل الشاشات، وهذا ما يفعله AppTheme.build()
//  افتراضياً.
// =============================================================================

import 'package:flutter/material.dart';

class AppBackgroundColors {
  AppBackgroundColors._();

  static const bgTop = Color(0xFF361726); // أعلى الشاشة (ثابت حتى ~25%)
  static const bgMid = Color(0xFF28101E);
  static const bgBottom = Color(0xFF1C0B16); // أسفل الشاشة
}

class AppBackgroundGradient {
  AppBackgroundGradient._();

  static const background = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF361726),
      Color(0xFF361726),
      Color(0xFF321322),
      AppBackgroundColors.bgMid,
      Color(0xFF240E1B),
      Color(0xFF210D18),
      Color(0xFF1D0B17),
      AppBackgroundColors.bgBottom,
    ],
    stops: [0.0, 0.25, 0.375, 0.5, 0.625, 0.75, 0.875, 1.0],
  );
}

class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          // لون احتياطي تحت التدرج (يظهر لو تأخر الرسم لأي سبب)
          color: AppBackgroundColors.bgBottom,
          gradient: AppBackgroundGradient.background,
        ),
        child: child,
      ),
    );
  }
}

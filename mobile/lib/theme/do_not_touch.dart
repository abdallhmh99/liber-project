// =============================================================================
//  app_theme.dart  —  ثيم مبسّط
//  الألوان + ThemeData في ملف واحد، بدون أي مكتبات خارجية.
//
//  الاستخدام في main.dart:
//    MaterialApp(
//      theme: AppTheme.build(),
//      builder: (context, child) => AppBackground(child: child!),
//    )
// =============================================================================

import 'package:flutter/material.dart';

// -----------------------------------------------------------------------------
//  الألوان
//  عدّلها هنا فقط وتتغير في كل التطبيق.
// -----------------------------------------------------------------------------
class AppColors {
  AppColors._();

  // --- الخلفية ---
  static const bgTop = Color(0xFF361726);
  static const bgMid = Color(0xFF28101E);
  static const bgBottom = Color(0xFF1C0B16);

  // --- الأسطح ---
  static const paper = Color(0xFFE5B587); // لون البطاقات الورقية
  static const button = Color(0xFF48231D); // لون الزر البني
  static const card = Color(0xFF2B151F);

  // --- النصوص ---
  static const ink = Color(0xFF2E1208); // نص داكن فوق الورق
  static const lightText = Color(0xFFEBCFA8); // نص فاتح فوق الداكن
  static const goldText = Color(0xFFCBA29C); // الكتابة الذهبية

  // --- الذهبي والإطارات ---
  static const gold = Color(0xFFC9985C); // الذهبي الأساسي
  static const goldGlow = Color(0xFFFFDC9F); // الإطار / اللمعة
}

// -----------------------------------------------------------------------------
//  ThemeData
// -----------------------------------------------------------------------------
class AppTheme {
  AppTheme._();
  /* يمنع إنشاء نسخة 
  (instance)
   من الكلاس بالخطأ؛
   لأن الهدف منه هو العمل كـ 
   namespace 
   للثوابت فقط.*/

  /// [transparentScaffold]: اتركها true عند استخدام AppBackground خلف الشاشات
  static ThemeData build({bool transparentScaffold = true}) {
    const scheme = ColorScheme.dark(
      primary: AppColors.gold,
      onPrimary: AppColors.ink,
      secondary: AppColors.paper,
      onSecondary: AppColors.ink,
      surface: AppColors.bgMid,
      onSurface: AppColors.lightText,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: transparentScaffold
          ? Colors.transparent
          : AppColors.bgBottom,
      canvasColor: AppColors.bgBottom,
    );
  }
}

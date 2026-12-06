// =============================================================================
//  app_theme.dart — ألوان وخطوط التطبيق فقط
//
//  المتطلبات في pubspec.yaml:
//    dependencies:
//      google_fonts: ^6.2.1
//
//  الاستخدام في main.dart:
//    MaterialApp(
//      theme: AppTheme.build(),                 // الإنجليزية
//      // theme: AppTheme.build(arabic: true),  // العربية
//      home: const HomeScreen(),
//    )
//
//  الاستخدام داخل الشاشات:
//    Container(color: AppColors.gold)
//    Text('مرحبا', style: Theme.of(context).textTheme.titleLarge)
// =============================================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// -----------------------------------------------------------------------------
//  الألوان — عدّلها هنا فقط وتتغير في كل التطبيق
// -----------------------------------------------------------------------------
class AppColors {
  AppColors._();

  // الخلفية
  static const bgTop = Color(0xFF361726);
  static const bgMid = Color(0xFF28101E);
  static const bgBottom = Color(0xFF1C0B16);

  // الأسطح الداكنة
  static const card = Color(0xFF2B151F);
  static const cardDark = Color(0xFF1A0D13);
  static const labelBar = Color(0xFF1B0E16);
  static const navBar = Color(0xFF1F0F19);
  static const chipDark = Color(0xFF180E0F);
  static const profileBg = Color(0xFF2A1720);

  // الورق القديم
  static const parchmentLight = Color(0xFFE8BF93);
  static const parchment = Color(0xFFDDB080);
  static const parchmentWarm = Color(0xFFD9A682);
  static const parchmentDark = Color(0xFFC99A68);

  // النصوص
  static const ink = Color(0xFF2E1208); // نص داكن فوق الورق
  static const inkSoft = Color(0xFF4A2A14); // نص ثانوي فوق الورق
  static const placeholder = Color(0xFF7A4A2A); // نص البحث الباهت
  static const lightText = Color(0xFFEBCFA8); // نص فاتح فوق الداكن
  static const lightTextSoft = Color(0xFFD8BC9A); // نص فاتح ثانوي

  // الذهبي (الإطارات)
  static const goldGlow = Color(0xFFFFDC9F);
  static const goldLight = Color(0xFFE8BE82);
  static const gold = Color(0xFFC9985C);
  static const goldDark = Color(0xFF8B5A33);

  // زر Borrow
  static const btnTop = Color(0xFF54281E);
  static const btnBottom = Color(0xFF3A1514);

  // التنقل
  static const navActive = Color(0xFFF2A33A);
  static const navActiveLabel = Color(0xFFF5CCA4);
  static const navInactive = Color(0xFFD8B898);

  // شارة الحالة
  static const badgeBg = Color(0xFFA19F76);
  static const badgeBorder = Color(0xFF85874F);
  static const badgeText = Color(0xFF1B2411);

  // متفرقات
  static const notifDot = Color(0xFFC73333); // نقطة الإشعار
  static const potionPurple = Color(0xFF8B3FD0); // أيقونة الدورق
}

// -----------------------------------------------------------------------------
//  الثيم: الألوان + الخطوط
// -----------------------------------------------------------------------------
class AppTheme {
  AppTheme._();

  /// [arabic] = true يبدّل الخطوط إلى خطوط عربية
  static ThemeData build({bool arabic = false}) {
    // اسم الخط لكل نوع نص
    final titleFont = arabic ? 'Reem Kufi' : 'Cinzel'; // العناوين الكبيرة
    final headingFont = arabic
        ? 'Aref Ruqaa'
        : 'Cormorant Garamond'; // التسميات
    final bodyFont = arabic ? 'Amiri' : 'EB Garamond'; // النصوص العادية

    // دالة صغيرة تصنع نمط الخط
    TextStyle font(String family, double size, FontWeight weight, Color color) {
      return GoogleFonts.getFont(
        family,
        fontSize: size,
        fontWeight: weight,
        color: color,
      );
    }

    return ThemeData(
      useMaterial3: true,

      // الألوان
      colorScheme: const ColorScheme.dark(
        primary: AppColors.gold,
        onPrimary: AppColors.ink,
        secondary: AppColors.parchment,
        onSecondary: AppColors.ink,
        surface: AppColors.card,
        onSurface: AppColors.lightText,
        error: AppColors.notifDot,
        onError: Colors.white,
      ),
      scaffoldBackgroundColor: Colors.transparent,

      // الخطوط: Theme.of(context).textTheme.titleLarge ...
      textTheme: TextTheme(
        // عنوان التطبيق
        titleLarge: font(
          titleFont,
          24,
          FontWeight.w600,
          AppColors.parchmentLight,
        ),
        // عناوين الشرائط (Featured Books)
        titleMedium: font(headingFont, 20, FontWeight.w700, AppColors.ink),
        // اسم التصنيف
        titleSmall: font(headingFont, 15, FontWeight.w600, AppColors.lightText),
        // نص الترحيب فوق الورق
        bodyLarge: font(bodyFont, 15, FontWeight.w600, AppColors.ink),
        // تفاصيل الطلب
        bodyMedium: font(bodyFont, 14, FontWeight.w500, AppColors.inkSoft),
        // اسم المؤلف
        bodySmall: font(bodyFont, 12, FontWeight.w400, AppColors.lightTextSoft),
        // نص زر Borrow
        labelLarge: font(headingFont, 17, FontWeight.w700, AppColors.lightText),
        // نص شريط التنقل
        labelMedium: font(
          headingFont,
          12,
          FontWeight.w700,
          AppColors.navInactive,
        ),
        // شريحة المخزون
        labelSmall: font(bodyFont, 13, FontWeight.w500, AppColors.lightText),
      ),
    );
  }
}

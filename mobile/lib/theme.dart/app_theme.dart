// =============================================================================
//  app_theme.dart  —  ثيم تطبيق Damascus University Library
//  الألوان + التدرجات + الخطوط + المقاسات + الزخارف في ملف واحد
//
//  المتطلبات في pubspec.yaml:
//    dependencies:
//      google_fonts: ^6.2.1
//
//  الاستخدام في main.dart:
//    MaterialApp(
//      theme: AppTheme.build(),                 // الإنجليزية
//      // theme: AppTheme.build(arabic: true),  // العربية
//      builder: (context, child) => AppBackground(child: child!),
//    )
// =============================================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// -----------------------------------------------------------------------------
//  1) الألوان
//  القيم مأخوذة من قياس بكسلات الصورة، وبعضها (الظلال والإضاءات) مقدّر
//  بسبب ضغط الصورة. عدّلها هنا فقط وتتغير في كل التطبيق.
// -----------------------------------------------------------------------------
class AppColors {
  AppColors._();

  // --- الخلفية (مقيسة من الصورة) ---
  static const bgTop = Color(0xFF361726); // أعلى الشاشة (ثابت حتى ~25%)
  static const bgMid = Color(0xFF28101E);
  static const bgBottom = Color(0xFF1C0B16); // أسفل الشاشة

  // --- الأسطح الداكنة ---
  static const card = Color(0xFF2B151F); // داخل أزرار التصنيفات
  static const cardDark = Color(0xFF1A0D13); // داخل بطاقة الكتاب
  static const labelBar = Color(0xFF1B0E16); // شريط اسم التصنيف
  static const navBar = Color(0xFF1F0F19); // شريط التنقل السفلي
  static const chipDark = Color(0xFF180E0F); // شريحة "12 left"
  static const profileBg = Color(0xFF2A1720); // دائرة الحساب

  // --- الورق القديم (Parchment) ---
  static const parchmentLight = Color(0xFFE8BF93); // إضاءة
  static const parchment = Color(0xFFDDB080); // الأساسي
  static const parchmentWarm = Color(0xFFD9A682); // بطاقة الطلب (أميل للوردي)
  static const parchmentDark = Color(0xFFC99A68); // الحواف

  // --- النصوص ---
  static const ink = Color(0xFF2E1208); // نص داكن فوق الورق
  static const inkSoft = Color(0xFF4A2A14); // نص ثانوي فوق الورق
  static const placeholder = Color(0xFF7A4A2A); // نص البحث الباهت
  static const lightText = Color(0xFFEBCFA8); // نص فاتح فوق الداكن
  static const lightTextSoft = Color(0xFFD8BC9A); // نص فاتح ثانوي

  // --- الذهبي والنحاسي (الإطارات) ---
  static const goldGlow = Color(0xFFFFDC9F); // لمعة / أيقونة نشطة
  static const goldLight = Color(0xFFE8BE82); // إضاءة الإطار
  static const gold = Color(0xFFC9985C); // الإطار الأساسي
  static const goldDark = Color(0xFF8B5A33); // ظل الإطار

  // --- زر Borrow (مقيس) ---
  static const btnTop = Color(0xFF54281E);
  static const btnBottom = Color(0xFF3A1514);

  // --- التنقل ---
  static const navActive = Color(0xFFF2A33A);
  static const navActiveLabel = Color(0xFFF5CCA4);
  static const navInactive = Color(0xFFD8B898);

  // --- شارة الحالة On the Way (مقيسة: زيتونية) ---
  static const badgeBg = Color(0xFFA19F76);
  static const badgeBorder = Color(0xFF85874F);
  static const badgeText = Color(0xFF1B2411);

  // --- متفرقات ---
  static const notifDot = Color(0xFFC73333); // نقطة الإشعار (مقيسة)
  static const potionPurple = Color(0xFF8B3FD0); // أيقونة الدورق
}

// -----------------------------------------------------------------------------
//  2) التدرجات
// -----------------------------------------------------------------------------
class AppGradients {
  AppGradients._();

  /// خلفية الشاشة: ثابتة في الربع الأعلى ثم تغمق تدريجياً
  static const background = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF361726),
      Color(0xFF361726),
      Color(0xFF321322),
      AppColors.bgMid,
      Color(0xFF240E1B),
      Color(0xFF210D18),
      Color(0xFF1D0B17),
      AppColors.bgBottom,
    ],
    stops: [0.0, 0.25, 0.375, 0.5, 0.625, 0.75, 0.875, 1.0],
  );

  /// زر Borrow
  static const borrowButton = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.btnTop, AppColors.btnBottom],
  );

  /// ورق: تدرج خفيف يعطي إحساس الورق القديم
  static const parchment = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.parchmentLight,
      AppColors.parchment,
      AppColors.parchmentDark,
    ],
  );

  /// داخل زر التصنيف
  static const categoryCard = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF33191D), AppColors.card, AppColors.labelBar],
  );

  /// الإطار الذهبي
  static const goldFrame = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.goldLight, AppColors.gold, AppColors.goldDark],
  );
}

// -----------------------------------------------------------------------------
//  3) الخطوط  (Google Fonts)
//
//  الإنجليزية:  Cinzel (عناوين) + Cormorant Garamond (تسميات) + EB Garamond (نص)
//  العربية:     Reem Kufi (عناوين) + Aref Ruqaa (تسميات) + Amiri (نص)
//
//  ملاحظة: letterSpacing يُلغى تلقائياً في العربية لأنه يكسر اتصال الحروف.
// -----------------------------------------------------------------------------
class AppTextStyles {
  final bool arabic;
  const AppTextStyles({this.arabic = false});

  static const en = AppTextStyles();
  static const ar = AppTextStyles(arabic: true);

  // أوزان الخطوط العربية محدودة (400 و700 غالباً)
  FontWeight _w(FontWeight w) => arabic
      ? (w.index >= FontWeight.w600.index ? FontWeight.w700 : FontWeight.w400)
      : w;

  double _ls(double v) => arabic ? 0 : v;

  TextStyle _display(double size, FontWeight w, Color c, {double ls = 0}) =>
      arabic
      ? GoogleFonts.reemKufi(
          fontSize: size,
          fontWeight: _w(w),
          color: c,
          letterSpacing: 0,
        )
      : GoogleFonts.cinzel(
          fontSize: size,
          fontWeight: w,
          color: c,
          letterSpacing: ls,
        );

  TextStyle _heading(double size, FontWeight w, Color c, {double ls = 0}) =>
      arabic
      ? GoogleFonts.arefRuqaa(
          fontSize: size,
          fontWeight: _w(w),
          color: c,
          letterSpacing: 0,
        )
      : GoogleFonts.cormorantGaramond(
          fontSize: size,
          fontWeight: w,
          color: c,
          letterSpacing: ls,
        );

  TextStyle _body(double size, FontWeight w, Color c, {double ls = 0}) => arabic
      ? GoogleFonts.amiri(
          fontSize: size,
          fontWeight: _w(w),
          color: c,
          letterSpacing: 0,
        )
      : GoogleFonts.ebGaramond(
          fontSize: size,
          fontWeight: w,
          color: c,
          letterSpacing: _ls(ls),
        );

  // --- الرأس ---
  /// DAMASCUS UNIVERSITY
  TextStyle get appTitle =>
      _display(24, FontWeight.w600, AppColors.parchmentLight, ls: 1.5);

  /// LIBRARY
  TextStyle get appSubtitle =>
      _display(12, FontWeight.w400, AppColors.lightTextSoft, ls: 3);

  // --- الورق ---
  /// نص الترحيب في الفقاعة
  TextStyle get bubbleText => _body(15, FontWeight.w600, AppColors.ink);

  /// نص البحث الباهت
  TextStyle get searchHint => _body(15, FontWeight.w500, AppColors.placeholder);

  /// عناوين الشرائط: Featured Books / My Requests
  TextStyle get ribbonTitle => _heading(20, FontWeight.w700, AppColors.ink);

  // --- التصنيفات ---
  TextStyle get categoryLabel =>
      _heading(15, FontWeight.w600, AppColors.lightText);

  // --- الكتب ---
  TextStyle get bookCoverTitle =>
      _display(13, FontWeight.w400, AppColors.parchmentLight, ls: 0.5);
  TextStyle get bookCoverAuthor =>
      _body(12, FontWeight.w400, AppColors.lightTextSoft);
  TextStyle get stockChip => _body(13, FontWeight.w500, AppColors.lightText);
  TextStyle get borrowButton =>
      _heading(17, FontWeight.w700, AppColors.lightText, ls: 0.5);
  TextStyle get seeAll => _body(14, FontWeight.w500, AppColors.lightTextSoft);

  // --- بطاقة الطلب ---
  TextStyle get requestTitle => _heading(18, FontWeight.w700, AppColors.ink);
  TextStyle get requestMeta => _body(14, FontWeight.w500, AppColors.inkSoft);
  TextStyle get badgeLabel => _body(13, FontWeight.w600, AppColors.badgeText);

  // --- التنقل ---
  TextStyle get navLabel =>
      _heading(12, FontWeight.w700, AppColors.navInactive);
  TextStyle get navLabelActive =>
      _heading(12, FontWeight.w700, AppColors.navActiveLabel);
}

// -----------------------------------------------------------------------------
//  4) المقاسات
//
//  القيم بوحدة "بكسل التصميم" (الصورة بعرض 714 بكسل). تُحوَّل لشاشة المستخدم
//  بـ context.px(...) فتتناسب مع كل الأحجام.
//  مثال: SizedBox(height: context.px(AppDimens.searchBarHeight))
// -----------------------------------------------------------------------------
class AppDimens {
  AppDimens._();

  static const designWidth = 714.0;

  static const screenPaddingH = 52.0; // الهامش الجانبي
  static const logoSize = 130.0; // الشعار (كتاب + نجمة)
  static const avatarSize = 64.0; // دائرة الحساب
  static const guideWidth = 82.0; // الباب المقوس (المرشد)
  static const searchBarHeight = 62.0;
  static const categoryCardWidth = 120.0;
  static const categoryCardHeight = 140.0;
  static const ribbonHeight = 56.0;
  static const bookCardWidth = 197.0;
  static const bookCardHeight = 322.0;
  static const bookCoverWidth = 160.0;
  static const borrowButtonHeight = 46.0;
  static const requestCardHeight = 92.0;
  static const requestThumb = 82.0;
  static const bottomNavHeight = 105.0;

  static const radiusSmall = 10.0;
  static const radiusCard = 16.0;
  static const radiusPill = 40.0;
}

extension AppScale on BuildContext {
  /// يحوّل بكسل التصميم إلى بكسل منطقي حسب عرض الشاشة
  double px(double designPx) =>
      designPx * MediaQuery.sizeOf(this).width / AppDimens.designWidth;
}

// -----------------------------------------------------------------------------
//  5) الزخارف الجاهزة (BoxDecoration)
//  الإطارات الذهبية الزخرفية الحقيقية تحتاج صور PNG (انظر AppAssets)،
//  وهذه بدائل بالكود تعطي نفس الطابع.
// -----------------------------------------------------------------------------
class AppDecorations {
  AppDecorations._();

  /// صندوق ورقي: الفقاعة، شريط البحث، بطاقة الطلب
  static BoxDecoration parchmentBox({double radius = AppDimens.radiusCard}) =>
      BoxDecoration(
        gradient: AppGradients.parchment,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.gold, width: 1.6),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      );

  /// بطاقة داكنة بإطار ذهبي: بطاقة الكتاب
  static BoxDecoration darkCard({double radius = AppDimens.radiusCard}) =>
      BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.goldDark, width: 1.6),
      );

  /// بطاقة التصنيف
  static BoxDecoration categoryCard({double radius = AppDimens.radiusCard}) =>
      BoxDecoration(
        gradient: AppGradients.categoryCard,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.gold, width: 1.6),
      );

  /// زر Borrow
  static BoxDecoration borrowButton() => BoxDecoration(
    gradient: AppGradients.borrowButton,
    borderRadius: BorderRadius.circular(AppDimens.radiusPill),
    border: Border.all(color: AppColors.goldLight, width: 1.6),
    boxShadow: const [
      BoxShadow(color: Color(0x55000000), blurRadius: 4, offset: Offset(0, 2)),
    ],
  );

  /// شارة الحالة On the Way
  static BoxDecoration statusBadge() => BoxDecoration(
    color: AppColors.badgeBg,
    borderRadius: BorderRadius.circular(AppDimens.radiusPill),
    border: Border.all(color: AppColors.badgeBorder, width: 1.4),
  );

  /// شريط التنقل السفلي
  static BoxDecoration bottomNav() => BoxDecoration(
    color: AppColors.navBar,
    borderRadius: BorderRadius.circular(36),
    border: Border.all(color: AppColors.gold, width: 1.6),
  );

  /// دائرة الحساب
  static BoxDecoration avatar() => BoxDecoration(
    color: AppColors.profileBg,
    shape: BoxShape.circle,
    border: Border.all(color: AppColors.goldLight, width: 1.8),
  );
}

// -----------------------------------------------------------------------------
//  6) مسارات الأصول (Assets) المطلوبة — صدّرها من أداة التصميم PNG شفاف
//  وسجّل المجلد في pubspec.yaml:
//    flutter:
//      assets:
//        - assets/images/
// -----------------------------------------------------------------------------
class AppAssets {
  AppAssets._();
  static const _p = 'assets/images';

  static const logo = '$_p/logo.png'; // كتاب مفتوح + نجمة داخل قوس
  static const guide = '$_p/guide_door.png'; // المرشد (الباب المقوس)
  static const parchmentTexture = '$_p/parchment.png'; // نسيج الورق
  static const frameBook = '$_p/frame_book.png'; // إطار بطاقة الكتاب
  static const frameCategory = '$_p/frame_category.png'; // إطار التصنيف
  static const frameNav = '$_p/frame_nav.png'; // إطار شريط التنقل + النجمة
  static const ribbon = '$_p/ribbon.png'; // الشريط الورقي للعناوين

  // أيقونات التصنيفات
  static const iconHistory = '$_p/icon_history.png'; // ساعة رملية
  static const iconScience = '$_p/icon_science.png'; // دورق بنفسجي
  static const iconNovels = '$_p/icon_novels.png'; // رق وريشة
  static const iconPoetry = '$_p/icon_poetry.png'; // قيثارة

  // أيقونات التنقل
  static const navHome = '$_p/nav_home.png';
  static const navExplore = '$_p/nav_explore.png';
  static const navLibrary = '$_p/nav_library.png';
  static const navNotifications = '$_p/nav_notifications.png';
  static const navSettings = '$_p/nav_settings.png';
}

// -----------------------------------------------------------------------------
//  7) ThemeData
// -----------------------------------------------------------------------------
class AppTheme {
  AppTheme._();

  /// [arabic]: يبدّل عائلة الخطوط للعربية
  /// [transparentScaffold]: اجعلها true عند استخدام AppBackground خلف كل الشاشات
  static ThemeData build({
    bool arabic = false,
    bool transparentScaffold = true,
  }) {
    final t = AppTextStyles(arabic: arabic);

    final scheme = const ColorScheme.dark(
      primary: AppColors.gold,
      onPrimary: AppColors.ink,
      secondary: AppColors.parchment,
      onSecondary: AppColors.ink,
      surface: AppColors.card,
      onSurface: AppColors.lightText,
      error: AppColors.notifDot,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: transparentScaffold
          ? Colors.transparent
          : AppColors.bgBottom,
      canvasColor: AppColors.bgBottom,
      splashColor: AppColors.gold.withAlpha(40),
      highlightColor: Colors.transparent,
      iconTheme: const IconThemeData(color: AppColors.lightText),
      dividerColor: AppColors.goldDark,

      textTheme: TextTheme(
        titleLarge: t.appTitle,
        titleMedium: t.ribbonTitle,
        titleSmall: t.categoryLabel,
        bodyLarge: t.bubbleText,
        bodyMedium: t.requestMeta,
        bodySmall: t.bookCoverAuthor,
        labelLarge: t.borrowButton,
        labelMedium: t.navLabel,
        labelSmall: t.stockChip,
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: t.appTitle,
        iconTheme: const IconThemeData(color: AppColors.lightText),
      ),

      // حقل البحث (ورقي بحواف دائرية)
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.parchment,
        hintStyle: t.searchHint,
        prefixIconColor: AppColors.ink,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusPill),
          borderSide: const BorderSide(color: AppColors.gold, width: 1.6),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusPill),
          borderSide: const BorderSide(color: AppColors.gold, width: 1.6),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusPill),
          borderSide: const BorderSide(color: AppColors.goldLight, width: 2),
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.card,
        contentTextStyle: t.bubbleText.copyWith(color: AppColors.lightText),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

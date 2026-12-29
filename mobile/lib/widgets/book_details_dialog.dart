
import 'package:flutter/material.dart';
import 'package:mobile/models/book.dart';
import 'package:mobile/theme/app_theme.dart';

class BookDetailsDialog extends StatefulWidget {
  final Book book;
  final Locale? locale;

  const BookDetailsDialog({
    super.key,
    required this.book,
    this.locale,
  });

  @override
  State<BookDetailsDialog> createState() =>
      _BookDetailsDialogState();
}

class _BookDetailsDialogState extends State<BookDetailsDialog> {
  late bool isFavorite;
  bool isBorrowed = false;

  String get _languageCode {
    final currentLocale = widget.locale ??
        Localizations.maybeLocaleOf(context) ??
        const Locale('en');

    return currentLocale.languageCode;
  }

  bool get _isArabic => _languageCode == 'ar';

  String _text(String english, String arabic) {
    return _isArabic ? arabic : english;
  }

  @override
  void initState() {
    super.initState();
    isFavorite = widget.book.isFavorite;
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    final screenSize = MediaQuery.sizeOf(context);

    // Read book information using the original team models.
    final translation =
    _isArabic ? null : book.translations['en'];

    final bookTitle = translation?.title ?? book.title;
    final bookAuthor = translation?.author ?? book.author;
    final bookDescription =
        translation?.description ?? book.description;
    final bookCover = translation?.coverUrl ?? book.coverUrl;

    final coverPath = 'lib/assets/catalog/$bookCover';

    final categoryName = _isArabic
        ? book.category.nameAr
        : book.category.nameEn;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 24,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 520,
          maxHeight: screenSize.height * 0.86,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Main dialog panel
            Container(
              margin: const EdgeInsets.only(top: 14),
              decoration: BoxDecoration(
                color: AppColors.cardDark,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.gold.withValues(alpha: 0.20),
                    blurRadius: 24,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: CustomPaint(
                painter: _OrnateFramePainter(),
                child: Directionality(
                  textDirection: _isArabic
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 42, 24, 32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Decorative heading
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(
                              width: 22,
                              child: Divider(
                                color: AppColors.goldDark,
                                thickness: 1,
                              ),
                            ),
                            const SizedBox(width: 9),
                            const Icon(
                              Icons.auto_stories_rounded,
                              color: AppColors.goldLight,
                              size: 23,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  _text('BOOK DETAILS', 'تفاصيل الكتاب'),
                                  style: const TextStyle(
                                    color: AppColors.goldLight,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.3,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 9),
                            const SizedBox(
                              width: 22,
                              child: Divider(
                                color: AppColors.goldDark,
                                thickness: 1,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 30),

                        // Cover and book information
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: screenSize.width < 380 ? 100 : 116,
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: AppColors.gold,
                                  width: 1.4,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.gold.withValues(
                                      alpha: 0.13,
                                    ),
                                    blurRadius: 9,
                                  ),
                                ],
                              ),
                              child: AspectRatio(
                                aspectRatio: 0.68,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: Image.asset(
                                    coverPath,
                                    fit: BoxFit.cover,
                                    errorBuilder: (
                                        context,
                                        error,
                                        stackTrace,
                                        ) {
                                      return const Icon(
                                        Icons.menu_book,
                                        color: AppColors.gold,
                                        size: 55,
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(width: 13),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    bookTitle,
                                    softWrap: true,
                                    style: const TextStyle(
                                      color: AppColors.goldLight,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      height: 1.3,
                                    ),
                                  ),

                                  const SizedBox(height: 7),

                                  Text(
                                    _isArabic
                                        ? 'تأليف: $bookAuthor'
                                        : 'By $bookAuthor',
                                    softWrap: true,
                                    style: const TextStyle(
                                      color: AppColors.lightText,
                                      fontSize: 13,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),

                                  const SizedBox(height: 14),

                                  _detailItem(
                                    Icons.category_outlined,
                                    _text('Category', 'التصنيف'),
                                    categoryName,
                                  ),
                                  _detailItem(
                                    Icons.calendar_month_outlined,
                                    _text('Published', 'سنة النشر'),
                                    book.originalPublicationYear,
                                  ),
                                  _detailItem(
                                    Icons.sell_outlined,
                                    _text('Price', 'السعر'),
                                    '\$${book.price}',
                                  ),
                                  _detailItem(
                                    Icons.inventory_2_outlined,
                                    _text('Available', 'المتاح'),
                                    '${book.quantity}',
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 21),

                        // Description heading
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(
                              width: 22,
                              child: Divider(
                                color: AppColors.goldDark,
                                thickness: 1,
                              ),
                            ),
                            const SizedBox(width: 9),
                            const Icon(
                              Icons.auto_stories_rounded,
                              color: AppColors.gold,
                              size: 20,
                            ),
                            const SizedBox(width: 7),
                            Text(
                              _text('DESCRIPTION', 'الوصف'),
                              style: const TextStyle(
                                color: AppColors.goldLight,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.1,
                              ),
                            ),
                            const SizedBox(width: 9),
                            const SizedBox(
                              width: 22,
                              child: Divider(
                                color: AppColors.goldDark,
                                thickness: 1,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // Description text
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(
                              color: AppColors.goldDark,
                              width: 1,
                            ),
                          ),
                          child: Text(
                            bookDescription,
                            textAlign: TextAlign.justify,
                            style: const TextStyle(
                              color: AppColors.lightText,
                              fontSize: 14,
                              height: 1.55,
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Favorite and Borrow buttons
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 135,
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  setState(() {
                                    isFavorite = !isFavorite;
                                  });
                                },
                                icon: Icon(
                                  isFavorite
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  size: 23,
                                ),
                                label: Text(
                                  isFavorite
                                      ? _text('Favorited', 'تمت الإضافة')
                                      : _text('Favorite', 'المفضلة'),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.goldLight,
                                  side: const BorderSide(
                                    color: AppColors.gold,
                                    width: 1.4,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 13,
                                    horizontal: 3,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(width: 12),

                            SizedBox(
                              width: 135,
                              child: ElevatedButton.icon(
                                onPressed: book.quantity <= 0 || isBorrowed
                                    ? null
                                    : () {
                                  setState(() {
                                    isBorrowed = true;
                                  });

                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        _text(
                                          'Borrow request recorded locally.',
                                          'تم تسجيل طلب الاستعارة محلياً.',
                                        ),
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(
                                  Icons.bookmark_add_rounded,
                                  size: 23,
                                ),
                                label: Text(
                                  isBorrowed
                                      ? _text('Requested', 'تم الطلب')
                                      : _text('Borrow', 'استعارة'),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.gold,
                                  foregroundColor: AppColors.ink,
                                  disabledBackgroundColor:
                                  AppColors.goldDark,
                                  disabledForegroundColor: AppColors.ink,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 13,
                                    horizontal: 3,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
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

            // Close button always stays at the top-right
            Positioned(
              top: -1,
              right: -5,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Material(
                  color: AppColors.cardDark,
                  shape: const CircleBorder(),
                  child: InkWell(
                    onTap: () => Navigator.pop(context),
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.gold,
                          width: 1.5,
                        ),
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        color: AppColors.goldLight,
                        size: 21,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailItem(
      IconData icon,
      String label,
      String value,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: AppColors.gold,
            size: 17,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: const TextStyle(
                      color: AppColors.goldLight,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextSpan(
                    text: value,
                    style: const TextStyle(
                      color: AppColors.lightText,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Ornate vintage frame painter
class _OrnateFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final goldPaint = Paint()
      ..color = AppColors.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    final darkGoldPaint = Paint()
      ..color = AppColors.goldDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..strokeCap = StrokeCap.round;

    // Outer and inner frames
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(3, 3, size.width - 6, size.height - 6),
        const Radius.circular(22),
      ),
      goldPaint,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(9, 9, size.width - 18, size.height - 18),
        const Radius.circular(17),
      ),
      darkGoldPaint,
    );

    // Four decorative corners
    _drawCorner(canvas, size, goldPaint, 18, 18, 1, 1);
    _drawCorner(
      canvas,
      size,
      goldPaint,
      size.width - 18,
      18,
      -1,
      1,
    );
    _drawCorner(
      canvas,
      size,
      goldPaint,
      18,
      size.height - 18,
      1,
      -1,
    );
    _drawCorner(
      canvas,
      size,
      goldPaint,
      size.width - 18,
      size.height - 18,
      -1,
      -1,
    );

    // Decorative center ornaments
    _drawCenterOrnament(
      canvas,
      size.width / 2,
      5,
      goldPaint,
    );
    _drawCenterOrnament(
      canvas,
      size.width / 2,
      size.height - 5,
      goldPaint,
    );
  }

  void _drawCorner(
      Canvas canvas,
      Size size,
      Paint paint,
      double x,
      double y,
      double dx,
      double dy,
      ) {
    final path = Path()
      ..moveTo(x, y + 34 * dy)
      ..cubicTo(
        x,
        y + 9 * dy,
        x + 9 * dx,
        y,
        x + 34 * dx,
        y,
      )
      ..moveTo(x + 4 * dx, y + 25 * dy)
      ..cubicTo(
        x + 4 * dx,
        y + 11 * dy,
        x + 11 * dx,
        y + 4 * dy,
        x + 25 * dx,
        y + 4 * dy,
      )
      ..moveTo(x + 8 * dx, y + 17 * dy)
      ..cubicTo(
        x + 8 * dx,
        y + 11 * dy,
        x + 11 * dx,
        y + 8 * dy,
        x + 17 * dx,
        y + 8 * dy,
      )
      ..moveTo(x + 13 * dx, y + 13 * dy)
      ..quadraticBezierTo(
        x + 19 * dx,
        y + 7 * dy,
        x + 25 * dx,
        y + 13 * dy,
      );

    canvas.drawPath(path, paint);

    final leaf = Path()
      ..moveTo(x + 27 * dx, y + 3 * dy)
      ..quadraticBezierTo(
        x + 39 * dx,
        y - 2 * dy,
        x + 35 * dx,
        y + 10 * dy,
      )
      ..quadraticBezierTo(
        x + 29 * dx,
        y + 11 * dy,
        x + 27 * dx,
        y + 3 * dy,
      );

    canvas.drawPath(leaf, paint);

    final smallLeaf = Path()
      ..moveTo(x + 3 * dx, y + 27 * dy)
      ..quadraticBezierTo(
        x - 2 * dx,
        y + 39 * dy,
        x + 10 * dx,
        y + 35 * dy,
      )
      ..quadraticBezierTo(
        x + 11 * dx,
        y + 29 * dy,
        x + 3 * dx,
        y + 27 * dy,
      );

    canvas.drawPath(smallLeaf, paint);

    final diamond = Path()
      ..moveTo(x + 34 * dx, y)
      ..lineTo(x + 39 * dx, y + 5 * dy)
      ..lineTo(x + 34 * dx, y + 10 * dy)
      ..lineTo(x + 29 * dx, y + 5 * dy)
      ..close();

    canvas.drawPath(diamond, paint);
  }

  void _drawCenterOrnament(
      Canvas canvas,
      double x,
      double y,
      Paint paint,
      ) {
    final path = Path()
      ..moveTo(x - 25, y)
      ..quadraticBezierTo(x - 13, y - 10, x, y)
      ..quadraticBezierTo(x + 13, y + 10, x + 25, y)
      ..moveTo(x - 13, y)
      ..quadraticBezierTo(x - 6, y + 9, x, y)
      ..quadraticBezierTo(x + 6, y - 9, x + 13, y);

    canvas.drawPath(path, paint);

    final diamond = Path()
      ..moveTo(x, y - 5)
      ..lineTo(x + 5, y)
      ..lineTo(x, y + 5)
      ..lineTo(x - 5, y)
      ..close();

    canvas.drawPath(diamond, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

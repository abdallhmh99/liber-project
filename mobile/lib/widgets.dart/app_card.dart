import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// الكارد الكبير: إطار ذهبي + شريط عنوان اختياري.
/// الألوان والخط من app_theme.dart، هون بس الشكل.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.title,
    this.width,
    this.height,
    this.padding = const EdgeInsets.all(24),
  });

  final Widget child;
  final String? title;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry padding;

  static const double _ribbonHeight = 64;
  static const double _ribbonOverlap = 28;

  @override
  Widget build(BuildContext context) {
    final hasTitle = title != null;

    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: EdgeInsets.only(
              top: hasTitle ? _ribbonHeight - _ribbonOverlap : 0,
            ),
            child: Container(
              width: double.infinity,
              padding: padding.add(
                EdgeInsets.only(top: hasTitle ? _ribbonOverlap : 0),
              ),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(AppDimens.radiusCard),
                border: Border.all(color: AppColors.gold, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: child,
            ),
          ),
          if (hasTitle)
            Positioned(
              top: 0,
              left: 12,
              right: 12,
              child: CustomPaint(
                painter: _RibbonPainter(),
                child: SizedBox(
                  height: _ribbonHeight,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Center(
                      child: Text(
                        title!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// شكل الشريط بأطراف مقصوصة على شكل V
class _RibbonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final notch = size.height * 0.28;

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width - notch, size.height / 2)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..lineTo(notch, size.height / 2)
      ..close();

    final fill = Paint()
      ..shader = const LinearGradient(
        colors: [
          AppColors.parchment,
          AppColors.parchmentLight,
          AppColors.parchment,
        ],
      ).createShader(Offset.zero & size);

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round
      ..color = AppColors.gold;

    canvas.drawPath(path, fill);
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
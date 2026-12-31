import 'package:flutter/material.dart';
class OrnamentedTitle extends StatelessWidget {
  const OrnamentedTitle({
    super.key,
    required this.title,
    this.color = const Color(0xFFD8B17A),
    this.style,
  });

  final String title;
  final Color color;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    Widget ornament({bool mirrored = false}) {
      return Flexible(
        child: CustomPaint(
          size: const Size(76, 20),
          painter: _GoldFlourish(
            color,
            mirrored: mirrored,
          ),
        ),
      );
    }

    return Row(
      textDirection: TextDirection.ltr,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ornament(),
        const SizedBox(width: 8),
        Flexible(
          flex: 3,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: style ?? TextStyle(
              color: color,
              fontSize: 24,
            ),
          ),
        ),
        const SizedBox(width: 8),
        ornament(mirrored: true),
      ],
    );
  }
}

class _GoldFlourish extends CustomPainter {
  const _GoldFlourish(
      this.color, {
        required this.mirrored,
      });

  final Color color;
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();

    if (mirrored) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }

    canvas.scale(
      size.width / 76,
      size.height / 20,
    );

    final stroke = Paint()
      ..color = color
      ..strokeWidth = 1.25
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final curls = Path()
      ..moveTo(30, 11)
      ..cubicTo(32, 4, 41, 3, 46, 9)
      ..cubicTo(50, 14, 54, 17, 61, 16)
      ..cubicTo(68, 15, 73, 10, 70, 6)
      ..cubicTo(67, 2, 60, 5, 62, 9)
      ..cubicTo(63, 11, 66, 11, 67, 8)
      ..moveTo(49, 13)
      ..cubicTo(45, 16, 39, 16, 36, 12)
      ..cubicTo(33, 8, 39, 6, 40, 10);

    canvas.drawLine(
      const Offset(2, 10),
      const Offset(23, 10),
      stroke,
    );

    canvas.drawCircle(
      const Offset(23, 10),
      2,
      Paint()..color = color,
    );

    canvas.drawPath(curls, stroke);
    canvas.restore();
  }

  @override
  bool shouldRepaint(
      covariant _GoldFlourish oldDelegate,
      ) =>
      oldDelegate.color != color ||
          oldDelegate.mirrored != mirrored;
}

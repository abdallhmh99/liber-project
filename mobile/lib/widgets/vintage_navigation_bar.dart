
import 'dart:math' as math;

import 'package:flutter/material.dart';

class VintageNavigationBar extends StatelessWidget {
  const VintageNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.showNotificationDot = false,
    this.labels = defaultLabels,
  }) : assert(currentIndex >= 0 && currentIndex < 5),
        assert(labels.length == 5);

  static const defaultLabels = [
    'Home',
    'Explore',
    'My Library',
    'Notifications',
    'Settings',
  ];

  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool showNotificationDot;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, box) {
            final scale = (box.maxWidth / 338).clamp(.94, 1.45);
            final font = 9.4 * scale;
            final extra = math.max(
              0.0,
              MediaQuery.textScalerOf(context).scale(font) - font,
            );

            return SizedBox(
              height: 72 * scale + extra,
              child: CustomPaint(
                painter: _GildedFrame(currentIndex, scale),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    7 * scale,
                    17 * scale,
                    7 * scale,
                    5 * scale,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (int i = 0; i < 5; i++)
                        Expanded(
                          child: Semantics(
                            selected: i == currentIndex,
                            button: true,
                            child: InkResponse(
                              onTap: () => onTap(i),
                              containedInkWell: true,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CustomPaint(
                                    size: Size.square(24 * scale),
                                    painter: _Emblem(
                                      i,
                                      i == currentIndex,
                                      i == 3 && showNotificationDot,
                                    ),
                                  ),
                                  SizedBox(height: scale),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      labels[i],
                                      maxLines: 1,
                                      style: TextStyle(
                                        fontFamily: 'serif',
                                        fontSize: font,
                                        height: 1.2,
                                        color: i == currentIndex
                                            ? const Color(0xffffe0a3)
                                            : const Color(0xffdbb29a),
                                        shadows: i == currentIndex
                                            ? const [
                                          Shadow(
                                            color: Color(0xffffa844),
                                            blurRadius: 6,
                                          ),
                                        ]
                                            : null,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _GildedFrame extends CustomPainter {
  const _GildedFrame(this.index, this.scale);

  final int index;
  final double scale;

  @override
  void paint(Canvas c, Size size) {
    c.scale(scale);
    final w = size.width / scale, h = size.height / scale, x = w / 2;
    final b = h - 6;

    final frame = Path()
      ..moveTo(0, 42)
      ..quadraticBezierTo(0, 15, 22, 15)
      ..lineTo(x - 57, 15)
      ..cubicTo(x - 36, 15, x - 33, 5, x, 5)
      ..cubicTo(x + 33, 5, x + 36, 15, x + 57, 15)
      ..lineTo(w - 22, 15)
      ..quadraticBezierTo(w, 15, w, 42)
      ..quadraticBezierTo(w, b, w - 22, b)
      ..lineTo(22, b)
      ..quadraticBezierTo(0, b, 0, 42)
      ..close();

    final bounds = Rect.fromLTWH(0, 0, w, h);

    c.drawPath(
      frame,
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0xff140912),
            Color(0xff321a24),
            Color(0xff170a13),
          ],
        ).createShader(bounds),
    );

    final center = Offset(7 + (w - 14) * (index + .5) / 5, 48);

    c.save();
    c.clipPath(frame);

    c.drawCircle(
      center,
      46,
      Paint()
        ..shader = const RadialGradient(
          colors: [
            Color(0x997e4217),
            Color(0x00532b10),
          ],
        ).createShader(
          Rect.fromCircle(center: center, radius: 46),
        ),
    );

    c.restore();

    final gold = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..shader = const LinearGradient(
        colors: [
          Color(0xffac673e),
          Color(0xffffdc9a),
          Color(0xff965c40),
          Color(0xfff1c88c),
          Color(0xff8b4d33),
          Color(0xffefbc80),
        ],
      ).createShader(bounds);

    c.drawPath(
      frame,
      Paint()
        ..color = const Color(0xff10050a)
        ..strokeWidth = 3.5
        ..style = PaintingStyle.stroke,
    );

    c.drawPath(frame, gold);

    c.drawLine(
      Offset(center.dx - 22, b),
      Offset(center.dx + 22, b),
      Paint()
        ..strokeWidth = 3
        ..color = const Color(0xffffaa38)
        ..maskFilter = const MaskFilter.blur(
          BlurStyle.normal,
          4,
        ),
    );

    c.drawLine(
      Offset(center.dx - 19, b),
      Offset(center.dx + 19, b),
      Paint()
        ..color = const Color(0xffffdd97)
        ..strokeWidth = 1.35,
    );

    for (final mirror in [false, true]) {
      c.save();

      if (mirror) {
        c.translate(w, 0);
        c.scale(-1, 1);
      }

      final curl = Path()
        ..moveTo(1, 31)
        ..quadraticBezierTo(0, 13, 12, 16)
        ..quadraticBezierTo(16, 13, 24, 15)
        ..moveTo(0, b - 14)
        ..quadraticBezierTo(0, b + 3, 9, b - 1)
        ..quadraticBezierTo(15, b + 3, 26, b)
        ..moveTo(2, b - 6)
        ..quadraticBezierTo(8, b - 6, 5, b - 2)
        ..moveTo(0, 37)
        ..lineTo(3, 40)
        ..lineTo(0, 43);

      c.drawPath(curl, gold..strokeWidth = .85);
      c.restore();
    }

    c.translate(x, 10);

    final star = Path()
      ..moveTo(0, -9)
      ..lineTo(2, -2)
      ..lineTo(8, 0)
      ..lineTo(2, 2)
      ..lineTo(0, 11)
      ..lineTo(-2, 2)
      ..lineTo(-8, 0)
      ..lineTo(-2, -2)
      ..close();

    c.drawPath(
      star,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 2
        ..color = const Color(0xff210f16),
    );

    c.drawPath(
      star,
      Paint()..color = const Color(0xff9e5738),
    );

    for (final length in [9.0, 8.0, 11.0, 8.0]) {
      c.drawPath(
        Path()
          ..moveTo(-2, -2)
          ..lineTo(0, -length)
          ..lineTo(0, 0)
          ..close(),
        Paint()..color = const Color(0xffffdea0),
      );

      c.rotate(math.pi / 2);
    }
  }

  @override
  bool shouldRepaint(_GildedFrame old) =>
      old.index != index || old.scale != scale;
}

class _Emblem extends CustomPainter {
  const _Emblem(this.index, this.active, this.badge);

  final int index;
  final bool active, badge;

  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 24);

    final metal = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: active
            ? const [
          Color(0xffffe6a5),
          Color(0xffffbd49),
          Color(0xffffedbd),
        ]
            : const [
          Color(0xffffdbaf),
          Color(0xffb27c61),
          Color(0xffe3b99b),
        ],
      ).createShader(const Rect.fromLTWH(2, 2, 20, 20));

    final dark = Paint()..color = const Color(0xff431f19);

    if (active) {
      c.drawCircle(
        const Offset(12, 13),
        9,
        Paint()
          ..color = const Color(0x99ffb22f)
          ..maskFilter = const MaskFilter.blur(
            BlurStyle.normal,
            6,
          ),
      );
    }

    switch (index) {
      case 0:
        c.drawPath(
          Path()
            ..moveTo(1, 12)
            ..lineTo(12, 1)
            ..lineTo(23, 12)
            ..lineTo(21, 14)
            ..lineTo(12, 5)
            ..lineTo(3, 14)
            ..close()
            ..moveTo(4, 14)
            ..lineTo(12, 6)
            ..lineTo(20, 14)
            ..lineTo(20, 21)
            ..lineTo(14, 21)
            ..lineTo(14, 15)
            ..lineTo(10, 15)
            ..lineTo(10, 21)
            ..lineTo(4, 21)
            ..close(),
          metal,
        );

      case 1:
        metal
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round;

        c.drawCircle(const Offset(10, 10), 6.4, metal);

        c.drawLine(
          const Offset(15, 15),
          const Offset(21, 21),
          metal..strokeWidth = 2.6,
        );

      case 2:
        for (int i = 0; i < 3; i++) {
          c.save();
          c.translate(1 + i * 6.6, 21);

          if (i == 2) c.rotate(-.21);

          final top = i == 1 ? -18.0 : -15.0;

          c.drawRRect(
            RRect.fromLTRBR(
              0,
              top,
              5,
              0,
              const Radius.circular(.7),
            ),
            metal,
          );

          for (final y in [top + 2, top + 4, -3.0]) {
            c.drawRect(
              Rect.fromLTWH(.6, y, 3.8, 1),
              dark,
            );
          }

          c.restore();
        }

      case 3:
        c.drawPath(
          Path()
            ..moveTo(3, 18)
            ..cubicTo(8, 13, 2, 7, 11, 5)
            ..lineTo(11, 3)
            ..lineTo(14, 3)
            ..lineTo(14, 5)
            ..cubicTo(22, 7, 16, 13, 21, 18)
            ..close(),
          metal,
        );

        c.drawArc(
          const Rect.fromLTWH(9, 16, 6, 6),
          0,
          math.pi,
          true,
          metal,
        );

        if (badge) {
          c.drawCircle(const Offset(21, 5), 4.6, dark);

          c.drawCircle(
            const Offset(21, 5),
            3.7,
            Paint()
              ..shader = const RadialGradient(
                center: Alignment.topLeft,
                radius: 1.2,
                colors: [
                  Color(0xffff9271),
                  Color(0xffba2834),
                ],
              ).createShader(
                const Rect.fromLTWH(17, 1, 8, 8),
              ),
          );
        }

      case 4:
        c.translate(12, 12);

        for (int i = 0; i < 8; i++) {
          c.drawRRect(
            RRect.fromLTRBR(
              -1.7,
              -10,
              1.7,
              -6,
              const Radius.circular(.7),
            ),
            metal,
          );

          c.rotate(math.pi / 4);
        }

        c.drawCircle(
          Offset.zero,
          5.7,
          metal
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4,
        );
    }
  }

  @override
  bool shouldRepaint(_Emblem old) =>
      old.index != index ||
          old.active != active ||
          old.badge != badge;
}


import 'dart:math' as math;

import 'package:flutter/material.dart';

class VintageSearchBar extends StatelessWidget {
  const VintageSearchBar({
    super.key,
    required this.onChanged,
    this.controller,
    this.hintText = 'Search for a book or category...',
    this.onFilterPressed,
  });

  final ValueChanged<String> onChanged;
  final TextEditingController? controller;
  final String hintText;
  final VoidCallback? onFilterPressed;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scale =
          (constraints.maxWidth / 310).clamp(.9, 1.5).toDouble();

          final fontSize = 12.0 * scale;

          final height = math.max(
            44.0 * scale,
            MediaQuery.textScalerOf(context).scale(fontSize) * 1.6 + 12,
          ).toDouble();

          const ink = Color(0xff38151c);

          final style = TextStyle(
            fontFamily: 'serif',
            color: ink,
            fontSize: fontSize,
            height: 1.2,
          );

          return SizedBox(
            height: math.max(72.0, height).toDouble(),
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: double.infinity,
                  height: height,
                  child: const RepaintBoundary(
                    child: CustomPaint(
                      painter: _FramePainter(),
                    ),
                  ),
                ),

                TextField(
                  controller: controller,
                  onChanged: onChanged,
                  textInputAction: TextInputAction.search,
                  textAlignVertical: TextAlignVertical.center,
                  cursorColor: ink,
                  style: style,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isCollapsed: true,
                    contentPadding: EdgeInsets.only(
                      left: 47 * scale,
                      right: 48 * scale,
                    ),
                    hintText: hintText,
                    hintStyle: style.copyWith(
                      color: const Color(0xff593329),
                    ),
                  ),
                ),

                if (onFilterPressed != null)
                  Positioned(
                    right: 7 * scale,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: Material(
                        color: const Color(0xffe0ab7c),
                        shape: CircleBorder(
                          side: BorderSide(
                            color: const Color(0xffefbd7f),
                            width: 1.2,
                          ),
                        ),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: onFilterPressed,
                          child: SizedBox(
                            width: 32 * scale,
                            height: 32 * scale,
                            child: Icon(
                              Icons.tune,
                              color: ink,
                              size: 17 * scale,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _FramePainter extends CustomPainter {
  const _FramePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final s = (size.width / 310).clamp(.9, 1.5).toDouble();

    canvas.scale(s, s);

    final w = size.width / s;
    final mid = h / (2 * s);
    final bounds = Rect.fromLTWH(0, 0, w, mid * 2);

    final frame = Path()
      ..moveTo(14, 2)
      ..lineTo(w - 14, 2)
      ..quadraticBezierTo(w - 13, 6, w - 7, 6)
      ..lineTo(w - 4, mid - 3)
      ..lineTo(w - 1, mid)
      ..lineTo(w - 4, mid + 3)
      ..lineTo(w - 7, mid * 2 - 6)
      ..quadraticBezierTo(w - 13, mid * 2 - 6, w - 14, mid * 2 - 2)
      ..lineTo(14, mid * 2 - 2)
      ..quadraticBezierTo(13, mid * 2 - 6, 7, mid * 2 - 6)
      ..lineTo(4, mid + 3)
      ..lineTo(1, mid)
      ..lineTo(4, mid - 3)
      ..lineTo(7, 6)
      ..quadraticBezierTo(13, 6, 14, 2)
      ..close();

    canvas.drawShadow(
      frame,
      const Color(0xff16060e),
      4,
      false,
    );

    canvas.drawPath(
      frame,
      Paint()..color = const Color(0xff271019),
    );

    final paper = RRect.fromRectAndRadius(
      Rect.fromLTRB(6, 3.4, w - 41, mid * 2 - 3.4),
      const Radius.circular(13),
    );

    canvas.drawRRect(
      paper,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xffa46139),
            Color(0xffe0ab7c),
            Color(0xffecc399),
            Color(0xffe5b587),
            Color(0xffac6741),
          ],
          stops: [0, .14, .52, .86, 1],
        ).createShader(paper.outerRect),
    );

    // Fixed seed keeps the parchment grain still while typing.
    canvas.save();
    canvas.clipRRect(paper);

    final random = math.Random(17);
    final grain = Paint();

    for (var i = 0; i < 1100; i++) {
      grain.color = i.isEven
          ? const Color(0x0b743514)
          : const Color(0x10fff2ca);

      canvas.drawCircle(
        Offset(
          random.nextDouble() * w,
          random.nextDouble() * mid * 2,
        ),
        random.nextDouble() * 1.7,
        grain,
      );
    }

    canvas.restore();

    final gold = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xffefbd7f),
          Color(0xff835035),
          Color(0xffffd89d),
          Color(0xff774325),
          Color(0xffe2aa69),
        ],
      ).createShader(bounds);

    canvas.drawPath(
      frame,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = const Color(0xff50261c),
    );

    canvas.drawPath(frame, gold);
    canvas.drawRRect(paper, gold..strokeWidth = .8);

    final ink = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xff33121c);

    // Search icon on the left.
    canvas.drawCircle(Offset(26, mid - 1.5), 5.7, ink);

    canvas.drawLine(
      Offset(30.3, mid + 2.8),
      Offset(35, mid + 7.5),
      ink..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(_FramePainter oldDelegate) => false;
}

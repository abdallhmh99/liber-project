import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class OverviewBanner extends StatelessWidget {
  const OverviewBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, size) {
        final compact = size.maxWidth < 715;
        final height = (size.maxWidth * 0.21).clamp(155.0, 256.0);
        return ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: SizedBox(
            height: height,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: Transform.flip(
                    flipX: true,
                    child: Image.asset(
                      'assets/courtyard.png',
                      width: size.maxWidth * (compact ? 1 : 0.71),
                      height: height,
                      alignment: Alignment.bottomLeft,
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: const [plum, Color(0x00340D20)],
                      stops: compact ? const [0.18, 1.0] : const [0.30, 0.57],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: compact ? 18 : 36),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Overview',
                          style: TextStyle(
                            color: paper,
                            fontFamily: 'Lora',
                            fontSize: compact ? 32 : 48,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Damascus University Library',
                          style: TextStyle(
                            color: gold,
                            fontSize: compact ? 14 : 18,
                            fontWeight: FontWeight.w500,
                            shadows: const [Shadow(blurRadius: 4, color: plum)],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

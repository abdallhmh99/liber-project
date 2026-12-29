import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'panel.dart';

class OverviewStats extends StatelessWidget {
  const OverviewStats({super.key, required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          card(Icons.menu_book_outlined, 'Total books'),
          SizedBox(width: compact ? 8 : 18),
          card(Icons.layers_outlined, 'Available copies'),
          SizedBox(width: compact ? 8 : 18),
          card(Icons.assignment_outlined, 'Pending requests'),
        ],
      ),
    );
  }

  Widget card(IconData icon, String label) {
    final symbol = Container(
      padding: EdgeInsets.all(compact ? 8 : 13),
      decoration: BoxDecoration(
        color: blush,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: wine, size: compact ? 23 : 33),
    );
    final title = Text(
      label,
      textAlign: compact ? TextAlign.center : TextAlign.left,
      style: TextStyle(
        fontSize: compact ? 13 : 15,
        fontWeight: FontWeight.w500,
      ),
    );
    final number = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        '—',
        style: TextStyle(
          fontSize: compact ? 21 : 29,
          color: wine,
          fontWeight: FontWeight.bold,
        ),
      ),
    );

    return Expanded(
      child: Panel(
        padding: compact ? 6 : 14,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: compact ? 128 : 80),
          child: compact
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    symbol,
                    Expanded(child: Center(child: title)),
                    number,
                  ],
                )
              : Row(
                  children: [
                    symbol,
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [title, const SizedBox(height: 4), number],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

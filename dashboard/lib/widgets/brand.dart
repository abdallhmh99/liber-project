import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class LibraryBrand extends StatelessWidget {
  const LibraryBrand({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset('assets/logo.png', width: 66, height: 66),
        const SizedBox(width: 11),
        const Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                child: Text(
                  'LIBER',
                  style: TextStyle(
                    color: paper,
                    fontSize: 38,
                    height: 1.15,
                    fontFamily: 'Lora',
                    letterSpacing: 2,
                  ),
                ),
              ),
              Text(
                'Damascus University',
                style: TextStyle(color: gold, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class GoldDivider extends StatelessWidget {
  const GoldDivider({super.key, this.icon = Icons.auto_awesome});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    const rule = Expanded(
      child: Divider(color: Color(0xB3F2CC80), thickness: 1),
    );
    return Row(
      children: [
        rule,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Icon(icon, size: 20, color: gold),
        ),
        rule,
      ],
    );
  }
}

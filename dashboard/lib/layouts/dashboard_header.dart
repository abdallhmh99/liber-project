import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class DashboardHeader extends StatelessWidget {
  const DashboardHeader({
    super.key,
    required this.onMenu,
    required this.onSignOut,
  });

  final VoidCallback onMenu;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 3,
      shadowColor: const Color(0x40340D20),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Toggle navigation',
                onPressed: onMenu,
                icon: const Icon(Icons.menu_rounded, size: 26),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Owner dashboard',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Account',
                onSelected: (_) => onSignOut(),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'exit', child: Text('Sign out')),
                ],
                child: Row(
                  children: [
                    if (MediaQuery.sizeOf(context).width > 540)
                      const Text(
                        'Library owner',
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                    const Icon(Icons.keyboard_arrow_down, size: 20),
                    const SizedBox(width: 8),
                    const CircleAvatar(
                      backgroundColor: wine,
                      child: Icon(Icons.person_rounded, color: paper, size: 26),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

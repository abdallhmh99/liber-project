import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/brand.dart';

enum Section {
  dashboard('Dashboard', Icons.home_outlined),
  books('Books', Icons.menu_book_outlined),
  categories('Categories', Icons.grid_view_outlined),
  requests('Borrow requests', Icons.assignment_outlined);

  const Section(this.label, this.icon);
  final String label;
  final IconData icon;
}

class Sidebar extends StatelessWidget {
  const Sidebar({
    super.key,
    required this.current,
    required this.onSelect,
    required this.onSignOut,
  });

  final Section current;
  final ValueChanged<Section> onSelect;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: plum,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(top: 32),
                  children: [
                    const Center(child: LibraryBrand()),
                    const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 22,
                      ),
                      child: GoldDivider(),
                    ),
                    for (final section in Section.values)
                      _navigationItem(section),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 14),
                child: GoldDivider(icon: Icons.account_balance_outlined),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: ListTile(
                  leading: const Icon(Icons.logout_rounded, color: gold),
                  title: const Text('Sign out', style: TextStyle(color: paper)),
                  onTap: onSignOut,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navigationItem(Section section) {
    final active = current == section;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        onTap: () => onSelect(section),
        selected: active,
        selectedTileColor: const Color(0xFF69223D),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
        leading: Icon(section.icon, color: gold, size: 25),
        title: Text(
          section.label,
          style: TextStyle(
            color: paper,
            fontWeight: active ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        trailing: active
            ? Container(
                width: 4,
                height: 25,
                decoration: BoxDecoration(
                  color: gold,
                  borderRadius: BorderRadius.circular(3),
                ),
              )
            : null,
      ),
    );
  }
}

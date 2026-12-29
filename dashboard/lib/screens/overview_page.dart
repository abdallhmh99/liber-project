import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/overview_banner.dart';
import '../widgets/overview_stats.dart';
import '../widgets/panel.dart';
import '../widgets/request_list.dart';

class OverviewPage extends StatelessWidget {
  const OverviewPage({
    super.key,
    required this.onAddBook,
    required this.onViewBooks,
    required this.onViewRequests,
  });

  final VoidCallback onAddBook;
  final VoidCallback onViewBooks;
  final VoidCallback onViewRequests;

  @override
  Widget build(BuildContext context) {
    final recent = Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PanelTitle(
            'Recent requests',
            action: TextButton(
              onPressed: onViewRequests,
              child: const Text('View all', style: TextStyle(color: bronze)),
            ),
          ),
          const SizedBox(height: 14),
          const RequestList(),
        ],
      ),
    );

    final actions = Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Quick actions', style: sectionTitle),
          const SizedBox(height: 28),
          FilledButton.icon(
            onPressed: onAddBook,
            icon: const Icon(Icons.add, size: 22),
            label: const Text('Add book'),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: onViewBooks,
            icon: const Icon(Icons.menu_book_outlined),
            label: const Text('View books'),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: onViewRequests,
            icon: const Icon(Icons.assignment_outlined),
            label: const Text('Manage requests'),
          ),
        ],
      ),
    );

    return LayoutBuilder(
      builder: (context, size) {
        final narrow = size.maxWidth < 780;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const OverviewBanner(),
            const SizedBox(height: 20),
            OverviewStats(compact: size.maxWidth < 680),
            const SizedBox(height: 20),
            if (narrow) ...[
              recent,
              const SizedBox(height: 16),
              actions,
            ] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 2, child: recent),
                  const SizedBox(width: 20),
                  Expanded(child: actions),
                ],
              ),
          ],
        );
      },
    );
  }
}

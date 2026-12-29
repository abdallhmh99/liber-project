import 'package:flutter/material.dart';

import '../widgets/panel.dart';

class BooksPage extends StatelessWidget {
  const BooksPage({super.key, required this.onAddBook});

  final VoidCallback onAddBook;

  void previewDetails(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Book details'),
        content: const SizedBox(
          width: 440,
          child: Column(
            children: [
              DetailRow('Title', '—'),
              DetailRow('Author', '—'),
              DetailRow('Category', '—'),
              DetailRow('Available copies', '—'),
              DetailRow('Price', '—'),
              DetailRow('Description', '—'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PanelTitle(
            'Books',
            action: FilledButton.icon(
              onPressed: onAddBook,
              icon: const Icon(Icons.add),
              label: const Text('Add book'),
            ),
          ),
          const SizedBox(height: 20),
          const _BookFilters(),
          const EmptyState(Icons.menu_book_outlined, 'No books yet'),
          Center(
            child: OutlinedButton.icon(
              onPressed: () => previewDetails(context),
              icon: const Icon(Icons.visibility_outlined),
              label: const Text('Preview details'),
            ),
          ),
        ],
      ),
    );
  }
}

class _BookFilters extends StatelessWidget {
  const _BookFilters();

  @override
  Widget build(BuildContext context) {
    const search = TextField(
      decoration: InputDecoration(
        prefixIcon: Icon(Icons.search),
        labelText: 'Search books',
        hintText: 'Title, author or category',
      ),
    );

    // Display labels only. The dashboard has no catalog connection yet.
    const labels = [
      'All categories',
      'Fantasy',
      'Classic Fiction',
      'Adventure',
      'Drama & Family',
    ];
    final category = DropdownButtonFormField<String>(
      initialValue: labels.first,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'Category',
        prefixIcon: Icon(Icons.filter_list),
      ),
      items: [
        for (final label in labels)
          DropdownMenuItem(
            value: label,
            child: Text(label, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (_) {},
    );

    return LayoutBuilder(
      builder: (context, size) {
        if (size.maxWidth < 560) {
          return Column(
            children: [search, const SizedBox(height: 16), category],
          );
        }
        return Row(
          children: [
            const Expanded(child: search),
            const SizedBox(width: 16),
            SizedBox(width: 240, child: category),
          ],
        );
      },
    );
  }
}

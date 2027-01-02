import 'package:flutter/material.dart';

import '../models/book.dart';
import '../widgets/panel.dart';

class BooksPage extends StatefulWidget {
  const BooksPage({
    super.key,
    required this.onAddBook,
    this.catalog,
    this.onRetry,
  });

  final VoidCallback onAddBook;
  final Future<List<Book>>? catalog;
  final VoidCallback? onRetry;

  @override
  State<BooksPage> createState() => _BooksPageState();
}

class _BooksPageState extends State<BooksPage> {
  String query = '';
  int? categoryId;

  void showDetails(Book? book) {
    String value(String? text) => text == null || text.isEmpty ? '—' : text;

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Book details'),
        content: SizedBox(
          width: 440,
          child: Column(
            children: [
              if (book?.coverUrl?.isNotEmpty == true)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Image.network(
                    book!.coverUrl!,
                    height: 132,
                    errorBuilder: (_, _, _) =>
                        const Icon(Icons.image_not_supported_outlined),
                  ),
                ),
              DetailRow('Title', value(book?.title)),
              DetailRow('Author', value(book?.author)),
              DetailRow('Category', value(book?.category)),
              DetailRow('Available copies', value(book?.quantity.toString())),
              DetailRow('Price', value(book?.price)),
              DetailRow('Description', value(book?.description)),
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

  Widget buildCatalog(List<Book> books) {
    final categories = {
      for (final book in books) book.categoryId: book.category,
    };
    final chosen = categories.containsKey(categoryId) ? categoryId : null;
    final results = books.where(
      (book) =>
          (chosen == null || chosen == book.categoryId) &&
          (book.title.toLowerCase().contains(query) ||
              book.author.toLowerCase().contains(query) ||
              book.category.toLowerCase().contains(query)),
    );

    final search = TextField(
      onChanged: (value) => setState(() => query = value.trim().toLowerCase()),
      decoration: const InputDecoration(
        prefixIcon: Icon(Icons.search),
        labelText: 'Search books',
        hintText: 'Title, author or category',
      ),
    );
    final filter = DropdownButtonFormField<int>(
      key: ValueKey(chosen),
      initialValue: chosen,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'Category',
        prefixIcon: Icon(Icons.filter_list),
      ),
      items: [
        const DropdownMenuItem(child: Text('All categories')),
        for (final entry in categories.entries)
          DropdownMenuItem(
            value: entry.key,
            child: Text(entry.value, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: categories.isEmpty
          ? null
          : (value) => setState(() => categoryId = value),
    );

    return Column(
      children: [
        LayoutBuilder(
          builder: (context, size) {
            if (size.maxWidth < 560) {
              return Column(
                children: [search, const SizedBox(height: 16), filter],
              );
            }
            return Row(
              children: [
                Expanded(child: search),
                const SizedBox(width: 16),
                SizedBox(width: 240, child: filter),
              ],
            );
          },
        ),
        if (results.isEmpty)
          EmptyState(
            Icons.menu_book_outlined,
            books.isEmpty ? 'No books yet' : 'No matching books',
          ),
        for (final book in results)
          ListTile(
            leading: const Icon(Icons.menu_book_outlined),
            title: Text(book.title),
            subtitle: Text('${book.author} • ${book.category}'),
            trailing: Text('${book.quantity} available'),
            onTap: () => showDetails(book),
          ),
      ],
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
              onPressed: widget.onAddBook,
              icon: const Icon(Icons.add),
              label: const Text('Add book'),
            ),
          ),
          const SizedBox(height: 20),
          if (widget.catalog == null) ...[
            buildCatalog(const []),
            Center(
              child: OutlinedButton.icon(
                onPressed: () => showDetails(null),
                icon: const Icon(Icons.visibility_outlined),
                label: const Text('Preview details'),
              ),
            ),
          ] else
            FutureBuilder<List<Book>>(
              future: widget.catalog,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Column(
                    children: [
                      const EmptyState(
                        Icons.error_outline,
                        'Could not load books',
                      ),
                      TextButton(
                        onPressed: widget.onRetry,
                        child: const Text('Retry'),
                      ),
                    ],
                  );
                }
                return buildCatalog(snapshot.data ?? const []);
              },
            ),
        ],
      ),
    );
  }
}

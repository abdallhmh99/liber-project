
import 'package:flutter/material.dart';
import 'package:mobile/theme/app_theme.dart';
import 'package:mobile/widgets/book_card.dart';
import 'package:mobile/widgets/vintage_navigation_bar.dart';
import 'package:mobile/widgets/ornamented_title.dart';
import 'package:mobile/widgets/vintage_search_bar.dart';

class BooksCollectionPage extends StatefulWidget {
  const BooksCollectionPage({super.key});

  static const List<Map<String, String>> books = [
    {
      'title': 'Alice’s Adventures in Wonderland',
      'author': 'Lewis Carroll',
      'category': 'Fantasy',
      'thumbnailUrl': 'lib/assets/images/books/alice-en-256.webp',
    },
    {
      'title': 'The Wonderful Wizard of Oz',
      'author': 'L. Frank Baum',
      'category': 'Fantasy',
      'thumbnailUrl': 'lib/assets/images/books/oz-en-256.webp',
    },
    {
      'title': 'A Christmas Carol',
      'author': 'Charles Dickens',
      'category': 'Classic Fiction',
      'thumbnailUrl': 'lib/assets/images/books/carol-en-256.webp',
    },
    {
      'title': 'Anne of Green Gables',
      'author': 'L. M. Montgomery',
      'category': 'Classic Fiction',
      'thumbnailUrl': 'lib/assets/images/books/anne-en-256.webp',
    },
    {
      'title': 'Heidi',
      'author': 'Johanna Spyri',
      'category': 'Adventure',
      'thumbnailUrl': 'lib/assets/images/books/heidi-en-256.webp',
    },
    {
      'title': 'The Secret Garden',
      'author': 'Frances Hodgson Burnett',
      'category': 'Adventure',
      'thumbnailUrl': 'lib/assets/images/books/secret-garden-en-256.webp',
    },
    {
      'title': 'The Railway Children',
      'author': 'E. Nesbit',
      'category': 'Drama & Family',
      'thumbnailUrl': 'lib/assets/images/books/railway-en-256.webp',
    },
    {
      'title': 'Black Beauty',
      'author': 'Anna Sewell',
      'category': 'Drama & Family',
      'thumbnailUrl': 'lib/assets/images/books/beauty-en-256.webp',
    },
    {
      'title': 'Little Women',
      'author': 'Louisa May Alcott',
      'category': 'Drama & Family',
      'thumbnailUrl': 'lib/assets/images/books/little-women-en-256.webp',
    },
    {
      'title': 'The Wind in the Willows',
      'author': 'Kenneth Grahame',
      'category': 'Adventure',
      'thumbnailUrl': 'lib/assets/images/books/willows-en-256.webp',
    },
  ];

  // Book Categories
  static const List<String> categories = [
    'All',
    'Fantasy',
    'Classic Fiction',
    'Adventure',
    'Drama & Family',
  ];

  @override
  State<BooksCollectionPage> createState() =>
      _BooksCollectionPageState();
}

class _BooksCollectionPageState extends State<BooksCollectionPage> {
  final TextEditingController _searchController =
  TextEditingController();

  String _searchQuery = '';
  String _selectedCategory = 'All';
  int _currentIndex = 1;

  List<Map<String, String>> get filteredBooks {
    return BooksCollectionPage.books.where((book) {
      final title = book['title']!.toLowerCase();
      final author = book['author']!.toLowerCase();
      final query = _searchQuery.toLowerCase();
      final category = book['category'];

      final matchesSearch =
          title.contains(query) || author.contains(query);

      final matchesCategory =
          _selectedCategory == 'All' ||
              category == _selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  void _showCategoryFilter() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Filter by Category',
                style: TextStyle(
                  color: AppColors.goldLight,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ...BooksCollectionPage.categories.map((category) {
                return ListTile(
                  title: Text(
                    category,
                    style: const TextStyle(
                      color: AppColors.lightText,
                    ),
                  ),
                  trailing: _selectedCategory == category
                      ? const Icon(
                    Icons.check,
                    color: AppColors.goldLight,
                  )
                      : null,
                  onTap: () {
                    setState(() {
                      _selectedCategory = category;
                    });
                    Navigator.pop(context);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () {
                    Navigator.maybePop(context);
                  },
                  icon: const Icon(Icons.arrow_back),
                  color: AppColors.goldLight,
                  tooltip: 'Back',
                ),
              ),

              // Library Header
              Row(
                children: [
                  Image.asset(
                    'lib/assets/images/logo.png',
                    width: 80,
                    height: 80,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'DAMASCUS\nUNIVERSITY',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontSize: 22),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '✦──',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(fontSize: 12),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'LIBRARY',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '──✦',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Image.asset(
                    'lib/assets/images/user.png',
                    width: 60,
                    height: 60,
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // Books Collection Title
              OrnamentedTitle(
                title: 'Books Collection',
                color: AppColors.gold,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontSize: 20),
              ),

              const SizedBox(height: 20),

              // Search Bar with integrated Filter Button
              VintageSearchBar(
                controller: _searchController,
                hintText: 'Search for books, authors...',
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value.trim();
                  });
                },
                onFilterPressed: _showCategoryFilter,
              ),

              const SizedBox(height: 20),

              // Books Grid
              Expanded(
                child: filteredBooks.isEmpty
                    ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.menu_book_rounded,
                        color: AppColors.goldLight,
                        size: 52,
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'No books found',
                        style: TextStyle(
                          color: AppColors.goldLight,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                )
                    : GridView.builder(
                  itemCount: filteredBooks.length,
                  gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 6,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.50,
                  ),
                  itemBuilder: (context, index) {
                    final book = filteredBooks[index];

                    return BookCard(
                      title: book['title']!,
                      author: book['author']!,
                      thumbnailUrl: book['thumbnailUrl'],
                      onViewDetails: () {},
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),

      // Bottom Navigation
      bottomNavigationBar: SafeArea(
        child: VintageNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
        ),
      ),
    );
  }
}

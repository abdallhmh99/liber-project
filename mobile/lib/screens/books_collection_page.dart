
import 'package:flutter/material.dart';

import 'package:mobile/theme/app_theme.dart';
import 'package:mobile/widgets/book_card.dart';
import 'package:mobile/widgets/vintage_navigation_bar.dart';
import 'package:mobile/widgets/ornamented_title.dart';
import 'package:mobile/widgets/vintage_search_bar.dart';
import 'package:mobile/models/book.dart';
import 'package:mobile/models/category.dart';
import 'package:mobile/services/book_service.dart';
import 'package:mobile/services/category_service.dart';
import 'package:mobile/widgets/book_details_dialog.dart';

class BooksCollectionPage extends StatefulWidget {
  final Locale? locale;

  const BooksCollectionPage({
    super.key,
    this.locale,
  });

  @override
  State<BooksCollectionPage> createState() =>
      _BooksCollectionPageState();
}

class _BooksCollectionPageState extends State<BooksCollectionPage> {
  final TextEditingController _searchController =
  TextEditingController();

  String _searchQuery = '';

  List<Book> _books = [];
  List<Category> _categories = [];

  bool _isLoading = true;

  // null means all categories.
  int? _selectedCategoryId;

  // Explore is the active navigation item.
  int _currentIndex = 1;

  Locale get _currentLocale {
    return widget.locale ??
        Localizations.maybeLocaleOf(context) ??
        const Locale('en');
  }

  String get _languageCode => _currentLocale.languageCode;

  bool get _isArabic => _languageCode == 'ar';

  String get _allCategoriesLabel => _isArabic ? 'الكل' : 'All';

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  // Load books and categories using the original project services.
  Future<void> _loadBooks() async {
    try {
      final books = await BookService().fetchBooks();
      final categories = await CategoryService().fetchCategories();

      if (!mounted) return;

      setState(() {
        _books = books;
        _categories = categories;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      debugPrint('Error loading books: $error');
    }
  }

  // Get the localized book title.
  String _bookTitle(Book book) {
    if (_isArabic) return book.title;
    return book.translations['en']?.title ?? book.title;
  }

  // Get the localized book author.
  String _bookAuthor(Book book) {
    if (_isArabic) return book.author;
    return book.translations['en']?.author ?? book.author;
  }

  // Get the localized thumbnail path.
  String _bookThumbnail(Book book) {
    final relativePath = _isArabic
        ? book.thumbnailUrl
        : (book.translations['en']?.thumbnailUrl ??
        book.thumbnailUrl);

    return _assetPath(relativePath);
  }

  String _assetPath(String relativePath) {
    if (relativePath.startsWith('lib/assets/')) {
      return relativePath;
    }

    return 'lib/assets/catalog/$relativePath';
  }

  // Get the localized category name.
  String _categoryName(Category category) {
    return _isArabic ? category.nameAr : category.nameEn;
  }

  List<Book> get filteredBooks {
    final query = _searchQuery.toLowerCase();

    return _books.where((book) {
      final title = _bookTitle(book).toLowerCase();
      final author = _bookAuthor(book).toLowerCase();

      final matchesSearch =
          title.contains(query) || author.contains(query);

      final matchesCategory =
          _selectedCategoryId == null ||
              book.category.id == _selectedCategoryId;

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
        return Directionality(
          textDirection:
          _isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _isArabic
                      ? 'تصفية حسب التصنيف'
                      : 'Filter by Category',
                  style: const TextStyle(
                    color: AppColors.goldLight,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 16),

                ListTile(
                  title: Text(
                    _allCategoriesLabel,
                    style: const TextStyle(
                      color: AppColors.lightText,
                    ),
                  ),
                  trailing: _selectedCategoryId == null
                      ? const Icon(
                    Icons.check,
                    color: AppColors.goldLight,
                  )
                      : null,
                  onTap: () {
                    setState(() {
                      _selectedCategoryId = null;
                    });

                    Navigator.pop(context);
                  },
                ),

                ..._categories.map((category) {
                  final categoryName = _categoryName(category);

                  return ListTile(
                    title: Text(
                      categoryName,
                      style: const TextStyle(
                        color: AppColors.lightText,
                      ),
                    ),
                    trailing: _selectedCategoryId == category.id
                        ? const Icon(
                      Icons.check,
                      color: AppColors.goldLight,
                    )
                        : null,
                    onTap: () {
                      setState(() {
                        _selectedCategoryId = category.id;
                      });

                      Navigator.pop(context);
                    },
                  );
                }),
              ],
            ),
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
    final keyboardHeight =
        MediaQuery.of(context).viewInsets.bottom;

    final isKeyboardOpen = keyboardHeight > 0;

    return Scaffold(
      body: Directionality(
        textDirection:
        _isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: IconButton(
                    onPressed: () {
                      Navigator.maybePop(context);
                    },
                    icon: Icon(
                      _isArabic
                          ? Icons.arrow_forward
                          : Icons.arrow_back,
                    ),
                    color: AppColors.goldLight,
                    tooltip: _isArabic ? 'رجوع' : 'Back',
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
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _isArabic
                                ? 'جامعة\nدمشق'
                                : 'DAMASCUS\nUNIVERSITY',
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
                                _isArabic ? 'مكتبة' : 'LIBRARY',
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
                  title: _isArabic
                      ? 'مجموعة الكتب'
                      : 'Books Collection',
                  color: AppColors.gold,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontSize: 20),
                ),

                const SizedBox(height: 20),

                // Search Bar with circular Filter Button
                VintageSearchBar(
                  controller: _searchController,
                  hintText: _isArabic
                      ? 'ابحث عن كتاب أو مؤلف...'
                      : 'Search for books, authors...',
                  isArabic: _isArabic,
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
                  child: _isLoading
                      ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.goldLight,
                    ),
                  )
                      : filteredBooks.isEmpty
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

                        Text(
                          _isArabic
                              ? 'لم يتم العثور على كتب'
                              : 'No books found',
                          style: const TextStyle(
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
                        title: _bookTitle(book),
                        author: _bookAuthor(book),
                        thumbnailUrl: _bookThumbnail(book),
                        detailsButtonText: _isArabic
                            ? 'عرض التفاصيل'
                            : 'View Details',
                        onViewDetails: () {
                          showDialog(
                            context: context,
                            builder: (context) {
                              return BookDetailsDialog(
                                book: book,
                                locale: _currentLocale,
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

      bottomNavigationBar: isKeyboardOpen
          ? null
          : SafeArea(
        child: VintageNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          labels: _isArabic
              ? const [
            'الرئيسية',
            'بحث',
            'مكتبتي',
            'الإشعارات',
            'الإعدادات',
          ]
              : const [
            'Home',
            'Explore',
            'My Library',
            'Notifications',
            'Settings',
          ],
        ),
      ),
    );
  }
}

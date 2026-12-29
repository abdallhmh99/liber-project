import 'package:mobile/config/api_config.dart';
import 'package:mobile/models/book.dart';
import 'package:mobile/services/local_json.dart';

class BookService {
  List<Book> books = [];

  Future<List<Book>> fetchBooks() async {
    final data = await LocalJson.readList(ApiConfig.books);

    books = data
        .map((book) => Book.fromJson(book as Map<String, dynamic>))
        .toList();

    return books;
  }

  Future<List<Book>> fetchFeaturedBooks() async {
    if (books.isEmpty) {
      await fetchBooks();
    }

    final featuredBooks = books.where((book) => book.quantity > 0).toList()
      ..sort((a, b) {
        final borrowCountComparison = b.borrowCount.compareTo(a.borrowCount);
        if (borrowCountComparison != 0) {
          return borrowCountComparison;
        }
        return a.id.compareTo(b.id);
      });

    return featuredBooks.take(4).toList();
  }

  Future<Book?> fetchBookById(int id) async {
    if (books.isEmpty) {
      await fetchBooks();
    }

    for (final book in books) {
      if (book.id == id) {
        return book;
      }
    }

    return null;
  }

  Future<List<Book>> fetchBooksByCategory(int categoryId) async {
    if (books.isEmpty) {
      await fetchBooks();
    }

    return books.where((book) => book.category.id == categoryId).toList();
  }

  Future<List<Book>> searchBooks(String query) async {
    if (books.isEmpty) {
      await fetchBooks();
    }

    final normalizedQuery = query.trim().toLowerCase();

    return books.where((book) {
      final searchableValues = <String>[
        book.title,
        book.author,
        book.category.nameAr,
        book.category.nameEn,
        for (final translation in book.translations.values) ...[
          translation.title,
          translation.author,
        ],
      ];

      return searchableValues.any(
        (value) => value.toLowerCase().contains(normalizedQuery),
      );
    }).toList();
  }
}

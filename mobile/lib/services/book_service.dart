import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mobile/config/api_config.dart';
import 'package:mobile/models/api_error.dart';
import 'package:mobile/models/book.dart';

class BookService {
  List<Book> books = [];

  Future<List<Book>> fetchBooks() async {
    final response = await _get('books');
    final data = _readJson(response) as List<dynamic>;

    books = data
        .map((book) => Book.fromJson(book as Map<String, dynamic>))
        .toList();

    return books;
  }

  Future<List<Book>> fetchFeaturedBooks() async {
    if (books.isEmpty) {
      await fetchBooks();
    }

    // Laravel already returns the latest books first.
    return books.where((book) => book.quantity > 0).take(4).toList();
  }

  Future<Book?> fetchBookById(int id) async {
    final response = await _get('books/$id');
    if (response.statusCode == 404) return null;

    return Book.fromJson(_readJson(response) as Map<String, dynamic>);
  }

  Future<http.Response> _get(String path) async {
    final baseUrl = ApiConfig.booksApiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    try {
      return await http
          .get(
            Uri.parse('$baseUrl/$path'),
            headers: {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 10));
    } on TimeoutException {
      throw const ApiError.timeout();
    } on http.ClientException {
      throw ApiError(statusCode: null, message: 'تعذّر الاتصال بالخادم');
    }
  }

  dynamic _readJson(http.Response response) {
    if (response.statusCode != 200) {
      throw ApiError(
        statusCode: response.statusCode,
        message: 'تعذّر جلب بيانات الكتب من الخادم',
      );
    }

    return jsonDecode(utf8.decode(response.bodyBytes));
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

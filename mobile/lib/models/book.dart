import 'package:mobile/models/category.dart';
import 'package:mobile/models/book_translation.dart';

class Book {
  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.coverUrl,
    required this.description,
    required this.thumbnailUrl,
    required this.originalPublicationYear,
    required this.quantity,
    required this.price,
    required this.borrowCount,
    required this.isFavorite,
    required this.category,
    required this.translations,
  });

  final int id;
  final String title;
  final String author;
  final String coverUrl;
  final String description;
  final String thumbnailUrl;
  final String originalPublicationYear;
  final int quantity;
  final String price;
  final int borrowCount;
  final bool isFavorite;
  final Category category;
  final Map<String, BookTranslation> translations;

  factory Book.fromJson(Map<String, dynamic> json) {
    final coverUrl = json['cover_url'] as String? ?? '';
    final translations =
        json['translations'] as Map<String, dynamic>? ?? const {};

    return Book(
      id: json['id'],
      title: json['title'],
      author: json['author'],
      coverUrl: coverUrl,
      description: json['description'] as String? ?? '',
      thumbnailUrl: json['thumbnail_url'] as String? ?? coverUrl,
      originalPublicationYear:
          json['original_publication_year']?.toString() ?? '',
      quantity: json['quantity'],
      price: (json['price'] as Object).toString(),
      borrowCount: json['borrow_count'] as int? ?? 0,
      isFavorite: json['is_favorite'] as bool? ?? false,
      category: Category.fromJson(json['category']),
      translations: translations.map((language, data) {
        return MapEntry(
          language,
          BookTranslation.fromJson(data as Map<String, dynamic>),
        );
      }),
    );
  }
}

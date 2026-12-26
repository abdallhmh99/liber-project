import 'dart:convert';
import 'package:flutter/services.dart';

class Book {
  final int id;

  // Arabic and English book information
  final String titleAr;
  final String titleEn;
  final String authorAr;
  final String authorEn;
  final String descriptionAr;
  final String descriptionEn;

  // Category information
  final int categoryId;
  final String categoryAr;
  final String categoryEn;

  // Other book information
  final String publicationYear;
  final int quantity;
  final String price;
  final bool isFavorite;

  // Arabic and English cover paths
  final String coverUrlAr;
  final String coverUrlEn;
  final String thumbnailUrlAr;
  final String thumbnailUrlEn;

  const Book({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.authorAr,
    required this.authorEn,
    required this.descriptionAr,
    required this.descriptionEn,
    required this.categoryId,
    required this.categoryAr,
    required this.categoryEn,
    required this.publicationYear,
    required this.quantity,
    required this.price,
    required this.isFavorite,
    required this.coverUrlAr,
    required this.coverUrlEn,
    required this.thumbnailUrlAr,
    required this.thumbnailUrlEn,
  });

  // Keep the old properties temporarily compatible.
  String get title => titleEn;
  String get author => authorEn;
  String get description => descriptionEn;
  String get category => categoryEn;
  String get coverUrl => coverUrlEn;
  String get thumbnailUrl => thumbnailUrlEn;

  // Return information according to the selected language.
  String titleFor(String languageCode) =>
      languageCode == 'ar' ? titleAr : titleEn;

  String authorFor(String languageCode) =>
      languageCode == 'ar' ? authorAr : authorEn;

  String descriptionFor(String languageCode) =>
      languageCode == 'ar' ? descriptionAr : descriptionEn;

  String categoryFor(String languageCode) =>
      languageCode == 'ar' ? categoryAr : categoryEn;

  String coverUrlFor(String languageCode) =>
      languageCode == 'ar' ? coverUrlAr : coverUrlEn;

  String thumbnailUrlFor(String languageCode) =>
      languageCode == 'ar' ? thumbnailUrlAr : thumbnailUrlEn;

  factory Book.fromJson(Map<String, dynamic> json) {
    final english =
    json['translations']['en'] as Map<String, dynamic>;

    final categoryData =
    json['category'] as Map<String, dynamic>;

    return Book(
      id: json['id'] as int,

      titleAr: json['title'] as String,
      titleEn: english['title'] as String,

      authorAr: json['author'] as String,
      authorEn: english['author'] as String,

      descriptionAr: json['description'] as String,
      descriptionEn: english['description'] as String,

      categoryId: categoryData['id'] as int,
      categoryAr: categoryData['name_ar'] as String,
      categoryEn: categoryData['name_en'] as String,

      publicationYear:
      json['original_publication_year'].toString(),

      quantity: json['quantity'] as int,
      price: json['price'].toString(),

      isFavorite: json['is_favorite'] as bool? ?? false,

      coverUrlAr: 'catalog/${json['cover_url']}',
      coverUrlEn: 'catalog/${english['cover_url']}',

      thumbnailUrlAr: 'catalog/${json['thumbnail_url']}',
      thumbnailUrlEn: 'catalog/${english['thumbnail_url']}',
    );
  }

  static Future<List<Book>> loadBooks() async {
    final jsonString = await rootBundle.loadString(
      'catalog/books.json',
    );

    final List<dynamic> data = jsonDecode(jsonString);

    return data
        .map((item) => Book.fromJson(
      item as Map<String, dynamic>,
    ))
        .toList();
  }
}
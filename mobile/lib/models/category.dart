
import 'dart:convert';
import 'package:flutter/services.dart';

class Category {
  final int id;
  final String nameAr;
  final String nameEn;

  const Category({
    required this.id,
    required this.nameAr,
    required this.nameEn,
  });

  // Return the category name according to the selected language.
  String nameFor(String languageCode) {
    return languageCode == 'ar' ? nameAr : nameEn;
  }

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as int,
      nameAr: json['name_ar'] as String,
      nameEn: json['name_en'] as String,
    );
  }

  static Future<List<Category>> loadCategories() async {
    final jsonString = await rootBundle.loadString(
      'catalog/categories.json',
    );

    final List<dynamic> data = jsonDecode(jsonString);

    return data
        .map((item) => Category.fromJson(
      item as Map<String, dynamic>,
    ))
        .toList();
  }
}

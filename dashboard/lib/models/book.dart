class Book {
  const Book({
    required this.id,
    required this.categoryId,
    required this.category,
    required this.title,
    required this.author,
    required this.quantity,
    required this.price,
    required this.description,
    this.coverUrl,
  });

  final int id;
  final int categoryId;
  final String category;
  final String title;
  final String author;
  final int quantity;
  final String price;
  final String description;
  final String? coverUrl;

  factory Book.fromJson(Map<String, dynamic> json) {
    final category = json['category'] as Map<String, dynamic>?;
    final nameEn = category?['name_en'] as String?;
    final nameAr = category?['name_ar'] as String?;

    return Book(
      id: json['id'] as int,
      categoryId: int.parse(json['category_id'].toString()),
      category: nameEn?.trim().isNotEmpty == true
          ? nameEn!
          : nameAr ?? json['category_id'].toString(),
      title: json['title'] as String,
      author: json['author'] as String,
      quantity: json['quantity'] as int,
      price: (json['price'] as Object).toString(),
      description: json['description'] as String? ?? '',
      coverUrl: json['cover_url'] as String?,
    );
  }
}

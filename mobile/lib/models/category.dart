class Category {
  final int id;
  final String nameAr;
  final String nameEn;

  const Category({
    required this.id,
    required this.nameAr,
    required this.nameEn,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    final nameAr = json['name_ar'] as String;
    final nameEn = (json['name_en'] as String?)?.trim() ?? '';

    return Category(
      id: json['id'],
      nameAr: nameAr,
      nameEn: nameEn.isEmpty ? nameAr : nameEn,
    );
  }
}

class BookTranslation {
  final String title;
  final String author;
  final String coverUrl;
  final String description;
  final String thumbnailUrl;

  const BookTranslation({
    required this.title,
    required this.author,
    required this.coverUrl,
    required this.description,
    required this.thumbnailUrl,
  });

  factory BookTranslation.fromJson(Map<String, dynamic> json) {
    return BookTranslation(
      title: json['title'],
      author: json['author'],
      coverUrl: json['cover_url'],
      description: json['description'],
      thumbnailUrl: json['thumbnail_url'],
    );
  }
}

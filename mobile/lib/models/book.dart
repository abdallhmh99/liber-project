class Book {
  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.coverUrl,
  });

  final int id;
  final String title;
  final String author;
  final String coverUrl;
}

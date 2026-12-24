import 'package:mobile/models/book.dart';

class BookService {
  Future<List<Book>> fetchBooks() async {
    // Keep the four frames empty until the catalog API is available.
    return const <Book>[];
  }
}

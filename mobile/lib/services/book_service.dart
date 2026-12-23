import 'package:mobile/models/book.dart';

class BookService {
  Future<List<Book>> fetchBooks() async {
    await Future.delayed(Duration(seconds: 2));

    List<Book> books = [
      Book(
        id: 1,
        title: 'a',
        author: 'a',
        coverUrl: 'lib/assets/images/1111.png',
      ),
      Book(
        id: 2,
        title: 'b',
        author: 'b',
        coverUrl: 'lib/assets/images/1111.png',
      ),
      Book(
        id: 3,
        title: 'c',
        author: 'c',
        coverUrl: 'lib/assets/images/1111.png',
      ),
      Book(
        id: 4,
        title: 'd',
        author: 'd',
        coverUrl: 'lib/assets/images/1111.png',
      ),
    ];
    return books;
  }
}

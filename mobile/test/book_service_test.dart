import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/services/book_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late BookService service;

  setUp(() {
    service = BookService();
  });

  test('fetches a book by id and returns null for an unknown id', () async {
    expect((await service.fetchBookById(1))?.id, 1);
    expect(await service.fetchBookById(-1), isNull);
  });

  test('filters books by category id', () async {
    final books = await service.fetchBooksByCategory(1);

    expect(books, isNotEmpty);
    expect(books.every((book) => book.category.id == 1), isTrue);
  });

  test('searches Arabic and English book and category text', () async {
    expect(await service.searchBooks('أليس'), isNotEmpty);
    expect(await service.searchBooks('Lewis Carroll'), isNotEmpty);
    expect(await service.searchBooks('Fantasy'), isNotEmpty);
    expect(await service.searchBooks('Alice'), isNotEmpty);
  });
}

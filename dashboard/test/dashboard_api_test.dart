import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:liber_dashboard/services/dashboard_api.dart';

void main() {
  test('sends the owner token, book fields and cover as multipart', () async {
    final api = DashboardApi(
      baseUrl: 'https://library.example.test/api/',
      client: MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/books');
        expect(request.headers['authorization'], 'Bearer owner-session');
        expect(
          request.headers['content-type'],
          startsWith('multipart/form-data;'),
        );

        final body = utf8.decode(request.bodyBytes);
        expect(body, contains('name="title"'));
        expect(body, contains('\r\n\r\nكتاب تجريبي\r\n'));
        expect(body, contains('name="category_id"\r\n\r\n7'));
        expect(body, contains('name="description"\r\n\r\nBook description'));
        expect(body, contains('name="cover"; filename="cover.png"'));
        expect(body, contains('cover-bytes'));

        return http.Response(
          jsonEncode({
            'id': 5,
            'title': 'كتاب تجريبي',
            'author': 'Reader',
            'category_id': '7',
            'category': {'name_ar': 'قصص', 'name_en': 'Fiction'},
            'quantity': 3,
            'price': '12.00',
            'description': 'Book description',
            'cover_url': 'https://library.example.test/storage/books/cover.png',
          }),
          201,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    );

    final book = await api.addBook(
      token: 'owner-session',
      title: 'كتاب تجريبي',
      author: 'Reader',
      categoryId: 7,
      quantity: 3,
      price: '12.00',
      description: 'Book description',
      coverName: 'cover.png',
      cover: Uint8List.fromList(utf8.encode('cover-bytes')),
    );
    expect(book.title, 'كتاب تجريبي');
    expect(book.category, 'Fiction');
    expect(book.categoryId, 7);
    expect(book.coverUrl, endsWith('cover.png'));
  });
}

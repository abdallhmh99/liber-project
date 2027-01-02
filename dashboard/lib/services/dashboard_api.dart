import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../models/book.dart';

class DashboardApi {
  DashboardApi({this._client, String baseUrl = _defaultBaseUrl})
    : _baseUrl = baseUrl.replaceFirst(RegExp(r'/+$'), '');

  static const _defaultBaseUrl = String.fromEnvironment(
    'DASHBOARD_API_URL',
    defaultValue: 'http://127.0.0.1:8000/api',
  );

  final http.Client? _client;
  final String _baseUrl;

  Uri _url(String path) => Uri.parse('$_baseUrl/$path');

  Future<String> signIn(String phone, String password) async {
    final request = http.Request('POST', _url('login'))
      ..headers['Content-Type'] = 'application/json; charset=UTF-8'
      ..body = jsonEncode({'phone': phone, 'password': password});
    final response = await _send(request);
    final data = _object(response);
    final user = data['user'];
    final token = data['token'];
    if (user is! Map<String, dynamic> || user['role'] != 'admin') {
      throw const DashboardApiError('A library owner account is required.');
    }
    if (token is! String || token.isEmpty) {
      throw const DashboardApiError('The server did not return a session.');
    }
    return token;
  }

  Future<void> signOut(String token) async {
    final request = http.Request('POST', _url('logout'))
      ..headers['Authorization'] = 'Bearer $token';
    try {
      await _send(request);
    } on DashboardApiError catch (error) {
      if (error.statusCode != 401) rethrow;
    }
  }

  Future<List<Book>> fetchBooks() async {
    final response = await _send(http.Request('GET', _url('books')));
    final data = jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
    return data
        .map((row) => Book.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<Book> addBook({
    required String token,
    required String title,
    required String author,
    required int categoryId,
    required int quantity,
    required String price,
    required String description,
    required String coverName,
    required Uint8List cover,
  }) async {
    final request = http.MultipartRequest('POST', _url('books'))
      ..headers['Authorization'] = 'Bearer $token'
      ..fields.addAll({
        'title': title,
        'author': author,
        'category_id': categoryId.toString(),
        'quantity': quantity.toString(),
        'price': price,
        'description': description,
      })
      ..files.add(
        http.MultipartFile.fromBytes('cover', cover, filename: coverName),
      );
    final response = await _send(request);
    return Book.fromJson(_object(response));
  }

  Future<http.Response> _send(http.BaseRequest request) async {
    request.headers['Accept'] = 'application/json';
    try {
      final streamed = _client?.send(request) ?? request.send();
      final response = await streamed
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 15));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return response;
      }

      var message = switch (response.statusCode) {
        401 => 'Please sign in again.',
        403 => 'Your account cannot perform this action.',
        _ => 'Could not complete the request.',
      };
      if (response.statusCode == 422) {
        final data = _object(response);
        if (data['message'] is String) message = data['message'] as String;
      }
      throw DashboardApiError(message, statusCode: response.statusCode);
    } on TimeoutException {
      throw const DashboardApiError('The server took too long to respond.');
    } on http.ClientException {
      throw const DashboardApiError('Could not connect to the server.');
    } on FormatException {
      throw const DashboardApiError(
        'The server returned an unexpected response.',
      );
    }
  }

  Map<String, dynamic> _object(http.Response response) {
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Expected a JSON object');
    }
    return data;
  }
}

class DashboardApiError implements Exception {
  const DashboardApiError(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mobile/config/api_config.dart';
import 'package:mobile/models/api_error.dart';
import 'package:mobile/models/auth_response.dart';
import 'package:mobile/models/user.dart';

class AuthService {
  AuthResponse? _session;
  int _authAttempt = 0;

  String? get token => _session?.token;
  bool get isLoggedIn => _session != null;

  User? getCurrentUser() => _session?.user;

  Future<AuthResponse> login(String phone, String password) {
    return _authenticate('login', {
      'phone': phone.trim(),
      'password': password,
    });
  }

  Future<User?> fetchCurrentUser() async {
    final session = _session;
    if (session == null) return null;

    try {
      final response = await _send(
        http.get(_url('user'), headers: _sessionHeaders(session.token)),
      );
      final user = User.fromJson(_readJson(response));
      if (token != session.token) return null;

      _session = AuthResponse(
        message: session.message,
        user: user,
        token: session.token,
      );
      return user;
    } on ApiError catch (error) {
      if (error.statusCode != 401) rethrow;
      if (token == session.token) _session = null;
      return null;
    }
  }

  Future<void> logout() async {
    // A pending auth response must not restore the session after logout.
    _authAttempt++;
    final currentToken = token;
    if (currentToken == null) return;

    try {
      await _send(
        http.post(_url('logout'), headers: _sessionHeaders(currentToken)),
      );
    } on ApiError catch (error) {
      if (error.statusCode != 401) rethrow;
    }

    if (token == currentToken) _session = null;
  }

  Future<AuthResponse> register({
    required String name,
    required String phone,
    required String password,
    String locale = 'en',
    String? borrowerHomeAddress,
    String? paymentInfo,
  }) {
    return _authenticate('register', {
      'name': name.trim(),
      'phone': phone.trim(),
      'password': password,
      'locale': locale,
      if (borrowerHomeAddress != null)
        'borrower_home_address': borrowerHomeAddress.trim(),
      if (paymentInfo != null) 'payment_info': paymentInfo.trim(),
    });
  }

  Future<AuthResponse> _authenticate(
    String path,
    Map<String, String> data,
  ) async {
    final attempt = ++_authAttempt;
    final response = await _send(
      http.post(
        _url(path),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(data),
      ),
    );

    final session = AuthResponse.fromJson(_readJson(response));
    if (attempt != _authAttempt) {
      throw ApiError(message: 'أُلغي طلب الحساب');
    }

    _session = session;
    return session;
  }

  Uri _url(String path) {
    final baseUrl = ApiConfig.booksApiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    return Uri.parse('$baseUrl/$path');
  }

  Map<String, String> _sessionHeaders(String token) => {
    'Accept': 'application/json',
    'Authorization': 'Bearer $token',
  };

  Future<http.Response> _send(Future<http.Response> request) async {
    try {
      final response = await request.timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return response;
      }

      throw _readError(response);
    } on TimeoutException {
      throw const ApiError.timeout();
    } on http.ClientException {
      throw ApiError(message: 'تعذّر الاتصال بالخادم');
    }
  }

  Map<String, dynamic> _readJson(http.Response response) {
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    if (data is! Map<String, dynamic>) {
      throw const FormatException('The server must return a JSON object.');
    }
    return data;
  }

  ApiError _readError(http.Response response) {
    try {
      return ApiError.fromResponse(
        statusCode: response.statusCode,
        body: _readJson(response),
      );
    } on FormatException {
      return ApiError(
        statusCode: response.statusCode,
        message: 'تعذّر إكمال طلب الحساب',
      );
    }
  }
}

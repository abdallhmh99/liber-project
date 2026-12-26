import 'dart:convert';

import 'package:mobile/config/api_config.dart';
import 'package:mobile/models/api_error.dart';
import 'package:mobile/models/auth_response.dart';
import 'package:mobile/models/user.dart';
import 'package:mobile/services/local_json.dart';

class AuthService {
  AuthService({this.sessionDuration = const Duration(minutes: 30)});

  final Duration sessionDuration;
  List<Map<String, dynamic>> _users = [];
  bool _usersLoaded = false;
  User? _currentUser;
  DateTime? _sessionExpiresAt;

  Future<String> register(
    int id,
    String name,
    String phone,
    String role,
    String locale,
    String borrowerHomeAddress,
    String paymentInfo,
    String emailAddress,
  ) async {
    await _loadUsers();

    final user = User(
      id: id,
      name: name,
      phone: phone,
      role: role,
      locale: locale,
      borrowerHomeAddress: borrowerHomeAddress,
      paymentInfo: paymentInfo,
      emailAddress:emailAddress,
      createdAt: DateTime.now(),
      updatedAt: null,
    );

    _users.add(user.toJson());
    return jsonEncode(_users);
  }

  Future<AuthResponse> login(String phone, String password) async {
    final rawCredentials = await LocalJson.readList(
      ApiConfig.loginCredentials,
    );
    final credentials = rawCredentials.map((entry) {
      if (entry is! Map<String, dynamic>) {
        throw const FormatException(
          'Each login credential must be a JSON object.',
        );
      }
      return Map<String, dynamic>.from(entry);
    }).toList();

    final matchingCredentials = credentials
        .where((credential) => credential['phone'] == phone)
        .toList();

    if (matchingCredentials.isEmpty) {
      throw await _readMockError('unknown_phone');
    }
    if (matchingCredentials.length > 1) {
      throw await _readMockError('duplicate_phone');
    }

    final credential = matchingCredentials.single;
    if (credential['password'] != password) {
      throw await _readMockError('wrong_password');
    }

    final userId = credential['user_id'];
    if (userId is! int) {
      throw const FormatException('Login credentials must contain a user_id.');
    }

    await _loadUsers();
    Map<String, dynamic>? userData;
    for (final user in _users) {
      if (user['id'] == userId) {
        userData = user;
        break;
      }
    }
    if (userData == null) {
      throw FormatException('No user found for user_id $userId.');
    }

    final user = User.fromJson(userData);
    final mockResponse = await LocalJson.readObject(ApiConfig.authResponse);
    final message = mockResponse['message'];
    final token = mockResponse['token'];
    if (message is! String || token is! String) {
      throw const FormatException(
        'Mock auth response must contain a message and token.',
      );
    }

    _currentUser = user;
    _sessionExpiresAt = DateTime.now().add(sessionDuration);

    return AuthResponse(message: message, user: user, token: token);
  }

  void logout() {
    _clearSession();
  }

  User? getCurrentUser() {
    return isLoggedIn ? _currentUser : null;
  }

  bool get isLoggedIn {
    final expiresAt = _sessionExpiresAt;
    if (_currentUser == null || expiresAt == null) {
      return false;
    }

    if (!DateTime.now().isBefore(expiresAt)) {
      _clearSession();
      return false;
    }

    return true;
  }

  void _clearSession() {
    _currentUser = null;
    _sessionExpiresAt = null;
  }

  Future<ApiError> _readMockError(String scenarioName) async {
    final scenarios = await LocalJson.readObject(ApiConfig.errors);
    final scenario = scenarios[scenarioName];
    if (scenario is! Map<String, dynamic>) {
      throw FormatException('Mock error "$scenarioName" was not found.');
    }

    final statusCode = scenario['http_status'];
    final body = scenario['body'];
    if (statusCode is! int || body is! Map<String, dynamic>) {
      throw FormatException('Mock error "$scenarioName" is malformed.');
    }

    return ApiError.fromResponse(statusCode: statusCode, body: body);
  }

  Future<void> _loadUsers() async {
    if (_usersLoaded) {
      return;
    }

    final decoded = await LocalJson.read(ApiConfig.users);

    if (decoded is List) {
      _users = decoded.map((entry) {
        if (entry is! Map<String, dynamic>) {
          throw const FormatException('Each user entry must be a JSON object.');
        }
        return Map<String, dynamic>.from(entry);
      }).toList();
    } else if (decoded is Map<String, dynamic>) {
      _users = [Map<String, dynamic>.from(decoded)];
    } else {
      throw const FormatException('User data must be a JSON object or list.');
    }

    _usersLoaded = true;
  }
}

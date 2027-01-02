import 'package:mobile/config/api_config.dart';
import 'package:mobile/models/api_error.dart';
import 'package:mobile/models/auth_response.dart';
import 'package:mobile/models/user.dart';
import 'package:mobile/services/local_json.dart';

class AuthService {
  AuthService({
    this.sessionDuration = const Duration(minutes: 30),
    this._readResponse = LocalJson.readObject,
  });

  final Duration sessionDuration;
  final Future<Map<String, dynamic>> Function(String) _readResponse;
  // Mock accounts live only for the lifetime of this service.
  final Map<String, User> _users = {};
  final Map<String, String> _passwords = {};
  Future<void>? _loading;
  int _nextId = 1;
  User? _currentUser;
  DateTime? _sessionExpiresAt;

  Future<AuthResponse> register({
    required String name,
    required String phone,
    required String password,
    String ?emailAddress , //لازم نضيفو بعدين 
    String locale = 'en',
    String? borrowerHomeAddress,
    String? paymentInfo,
  }) async {
    name = name.trim();
    phone = phone.trim();
    final errors = <String, List<String>>{};
    if (name.isEmpty || name.runes.length > 255) {
      errors['name'] = ['Name must contain 1 to 255 characters.'];
    }
    if (phone.isEmpty || phone.runes.length > 20) {
      errors['phone'] = ['Phone must contain 1 to 20 characters.'];
    }
    if (password.trim().isEmpty || password.runes.length < 6) {
      errors['password'] = ['Password must contain at least 6 characters.'];
    }
    if (locale != 'en' && locale != 'ar') {
      errors['locale'] = ['Locale must be en or ar.'];
    }
    if ((borrowerHomeAddress?.runes.length ?? 0) > 255) {
      errors['borrower_home_address'] = ['Address exceeds 255 characters.'];
    }
    if ((paymentInfo?.runes.length ?? 0) > 255) {
      errors['payment_info'] = ['Payment info exceeds 255 characters.'];
    }
    if (errors.isNotEmpty) {
      throw ApiError(
        statusCode: 422,
        message: errors.values.first.first,
        errors: errors,
      );
    }

    await _ensureLoaded();
    final response = await _mockResponse();
    // No await between checking uniqueness and saving both records.
    if (_users.containsKey(phone)) {
      throw await _readMockError('duplicate_phone');
    }
    final user = User(
      id: _nextId++,
      name: name,
      phone: phone,
      role: 'borrower',
      locale: locale,
      borrowerHomeAddress: borrowerHomeAddress,
      paymentInfo: paymentInfo,
      emailAddress:emailAddress,
      createdAt: DateTime.now(),
    );
    _users[phone] = user;
    _passwords[phone] = password;
    return _startSession(user, 'registered successfully', response.token);
  }

  Future<AuthResponse> login(String phone, String password) async {
    await _ensureLoaded();
    phone = phone.trim();
    final user = _users[phone];
    if (user == null || !_passwords.containsKey(phone)) {
      throw await _readMockError('unknown_phone');
    }
    if (_passwords[phone] != password) {
      throw await _readMockError('wrong_password');
    }
    final response = await _mockResponse();
    return _startSession(user, response.message, response.token);
  }

  Future<({String message, String token})> _mockResponse() async {
    final data = await _readResponse(ApiConfig.authResponse);
    final message = data['message'];
    final token = data['token'];
    if (message is! String || token is! String || token.isEmpty) {
      throw const FormatException(
        'Mock auth response must contain a message and token.',
      );
    }
    return (message: message, token: token);
  }

  AuthResponse _startSession(User user, String message, String token) {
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

  Future<void> _ensureLoaded() => _loading ??= _loadAccounts();//بحمل حسابات مرة وحدة من جيسون وبيسمح باعادة المحاولة

  Future<void> _loadAccounts() async {
    try {
      final decoded = await LocalJson.read(ApiConfig.users);
      final rows = decoded is List ? decoded : [decoded];
      final users = <String, User>{};
      final passwords = <String, String>{};
      var nextId = 1;
      for (final row in rows) {
        if (row is! Map<String, dynamic>) {
          throw const FormatException('Each user entry must be a JSON object.');
        }
        final user = User.fromJson(row);
        final phone = user.phone.trim();
        if (users.containsKey(phone)) {
          throw await _readMockError('duplicate_phone');
        }
        users[phone] = user;
        if (user.id >= nextId) nextId = user.id + 1;
      }
      final credentials = await LocalJson.readList(ApiConfig.loginCredentials);
      for (final entry in credentials) {
        if (entry is! Map<String, dynamic> ||
            entry['phone'] is! String ||
            entry['password'] is! String) {
          throw const FormatException('Invalid login credential.');
        }
        final phone = (entry['phone'] as String).trim();
        if (entry['user_id'] is! int || users[phone]?.id != entry['user_id']) {
          throw const FormatException('Credential does not match a user.');
        }
        if (passwords.containsKey(phone)) {
          throw await _readMockError('duplicate_phone');
        }
        passwords[phone] = entry['password'] as String;
      }
      _users.addAll(users);
      _passwords.addAll(passwords);
      _nextId = nextId;
    } catch (_) {
      _loading = null;
      rethrow;
    }
  }
}

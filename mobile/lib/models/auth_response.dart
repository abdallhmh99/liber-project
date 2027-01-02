import 'package:mobile/models/user.dart';

class AuthResponse {
  final String message;
  final User user;
  final String token;

  const AuthResponse({
    required this.message,
    required this.user,
    required this.token,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    final message = json['message'];
    final user = json['user'];
    final token = json['token'];
    if (message is! String ||
        user is! Map<String, dynamic> ||
        token is! String ||
        token.trim().isEmpty) {
      throw const FormatException('Invalid response from the login API.');
    }

    return AuthResponse(
      message: message,
      user: User.fromJson(user),
      token: token,
    );
  }
}

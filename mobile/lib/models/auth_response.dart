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
}

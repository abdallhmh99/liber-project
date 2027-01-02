class ApiConfig {
  // Use --dart-define=BOOKS_API_URL=... to change the Laravel address.
  static const String booksApiBaseUrl = String.fromEnvironment(
    'BOOKS_API_URL',
    defaultValue: 'http://127.0.0.1:8000/api',
  );

  static const String baseUrl = 'mobile/lib/assets/catalog/';
  static const String imageBaseUrl = 'lib/assets/catalog/';
  static const String books = 'lib/assets/catalog/books.json';
  static const String featuredBooks = '';
  static const String categories = 'lib/assets/catalog/categories.json';
  static const String searchBooks = '';
  static const String users = 'lib/assets/mock/user.json';
  static const String loginCredentials = 'lib/assets/mock/delet_password.json';
  static const String authResponse = 'lib/assets/mock/auth_response.json';
  static const String errors = 'lib/assets/mock/errors.json';
  static const String orders = 'lib/assets/mock/orders.json';
  static const bool isApiEnabled = false;
}

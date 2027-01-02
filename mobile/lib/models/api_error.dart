class ApiError {
  final int? statusCode;
  final String message;
  final Map<String, List<String>>? errors;

  ApiError({this.statusCode, required this.message, this.errors});

  factory ApiError.fromResponse({
    required int? statusCode,
    required Map<String, dynamic> body,
  }) {
    final message = body['message'];
    if (message is! String) {
      throw const FormatException('API error response must contain a message.');
    }

    final rawErrors = body['errors'];
    Map<String, List<String>>? parsedErrors;

    if (rawErrors != null) {
      if (rawErrors is! Map<String, dynamic>) {
        throw const FormatException('API error "errors" must be an object.');
      }

      parsedErrors = rawErrors.map((field, value) {
        if (value is! List || value.any((item) => item is! String)) {
          throw FormatException(
            'API error messages for "$field" must be a list of strings.',
          );
        }
        return MapEntry(field, value.cast<String>());
      });
    }

    return ApiError(
      statusCode: statusCode,
      message: message,
      errors: parsedErrors,
    );
  }

  const ApiError.timeout()
    : statusCode = null,
      message = 'انتهت مهلة الاتصال',
      errors = null;
}

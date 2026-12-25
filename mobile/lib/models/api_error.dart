class ApiError {
  final int status;
  final String message;
  final Map<String, List<String>> errors;

  ApiError({required this.status, required this.message, required this.errors});
}

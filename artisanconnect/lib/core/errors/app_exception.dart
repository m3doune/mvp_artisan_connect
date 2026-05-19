/// Base exception class for ArtisanConnect.
class AppException implements Exception {
  final String message;
  final String? code;

  const AppException(this.message, {this.code});

  @override
  String toString() => 'AppException: $message${code != null ? ' ($code)' : ''}';
}

/// Authentication-related exceptions (Google sign-in, Nhost auth errors).
class AuthException extends AppException {
  const AuthException(super.message, {super.code});
}

/// Network connectivity issues (no internet, timeout).
class NetworkException extends AppException {
  const NetworkException(super.message, {super.code});
}

/// Form validation failures.
class ValidationException extends AppException {
  const ValidationException(super.message, {super.code});
}

/// Resource not found.
class NotFoundException extends AppException {
  const NotFoundException(super.message, {super.code});
}

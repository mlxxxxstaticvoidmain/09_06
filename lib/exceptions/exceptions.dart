class AppException implements Exception {
  final String message;
  AppException(this.message);

  @override
  String toString() => message;
}

class ValidationException extends AppException {
  ValidationException(String message) : super(message);
}

class NotFoundException extends AppException {
  NotFoundException(String message) : super(message);
}

class StorageException extends AppException {
  StorageException(String message) : super(message);
}

class LogFileException extends AppException {
  LogFileException(String message) : super(message);
}

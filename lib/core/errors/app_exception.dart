class AppException implements Exception {
  final String message;

  const AppException(this.message);

  @override
  String toString() => message;
}

class LocalDataException extends AppException {
  const LocalDataException(super.message);
}

class DatabaseException extends AppException {
  const DatabaseException(super.message);
}

class ValidationException extends AppException {
  const ValidationException(super.message);
}

class SyncException extends AppException {
  const SyncException(super.message);
}

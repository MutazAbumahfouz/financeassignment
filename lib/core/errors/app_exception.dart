sealed class AppException implements Exception {
  const AppException();
}

// The phone could not connect to the server.

final class OfflineException extends AppException {
  const OfflineException();
}

// No answer came back, so the request may have worked.

final class NoResponseException extends AppException {
  const NoResponseException();
}

// The server failed or sent something we can't read.

final class ServerException extends AppException {
  const ServerException();
}

// Server said no, for example the limit is reached.

final class RejectedException extends AppException {
  const RejectedException(this.message);

  final String message;
}

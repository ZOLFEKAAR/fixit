sealed class AppException implements Exception {
  const AppException();
}

class NetworkException extends AppException {
  const NetworkException();
}

class AccountSuspendedException extends AppException {
  const AccountSuspendedException();
}

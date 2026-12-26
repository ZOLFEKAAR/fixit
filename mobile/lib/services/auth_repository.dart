import '../models/session.dart';

/// The API implementation will replace the mock without any UI change.
abstract interface class AuthRepository {
  /// Returns null when nobody is signed in.
  /// Returns an offline [Session] when the server is unreachable but a stored
  /// session exists.
  /// Throws [AppException] when the session cannot be restored.
  Future<Session?> restoreSession();

  Future<void> signOut();
}

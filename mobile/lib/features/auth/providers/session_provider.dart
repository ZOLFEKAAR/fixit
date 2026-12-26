import 'package:flutter/foundation.dart';

import '../../../models/app_exception.dart';
import '../../../models/session.dart';
import '../../../services/auth_repository.dart';

enum SessionStatus { restoring, signedOut, signedIn, restoreFailed, suspended }

class SessionProvider extends ChangeNotifier {
  SessionProvider(this._repository);

  final AuthRepository _repository;

  /// The splash screen must never wait forever.
  static const _timeout = Duration(seconds: 10);

  SessionStatus _status = SessionStatus.restoring;
  Session? _session;
  bool _busy = false;

  SessionStatus get status => _status;
  Session? get session => _session;

  Future<void> restore() async {
    if (_busy) return;
    _busy = true;
    _set(SessionStatus.restoring);
    try {
      final session = await _repository.restoreSession().timeout(_timeout);
      _set(
        session == null ? SessionStatus.signedOut : SessionStatus.signedIn,
        session,
      );
    } on AccountSuspendedException {
      _set(SessionStatus.suspended);
    } catch (error) {
      debugPrint('Session restore failed: ${error.runtimeType}');
      _set(SessionStatus.restoreFailed);
    } finally {
      _busy = false;
    }
  }

  Future<void> signOut() async {
    try {
      await _repository.signOut();
    } finally {
      // Signing out locally must work even if the server call fails.
      _set(SessionStatus.signedOut);
    }
  }

  void _set(SessionStatus status, [Session? session]) {
    _status = status;
    _session = session;
    notifyListeners();
  }
}

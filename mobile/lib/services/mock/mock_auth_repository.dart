import '../../models/app_exception.dart';
import '../../models/app_user.dart';
import '../../models/session.dart';
import '../auth_repository.dart';

/// Choose a case with: flutter run --dart-define=MOCK_SESSION=offline
enum MockSession { signedOut, slow, customer, offline, error, suspended }

class MockAuthRepository implements AuthRepository {
  MockAuthRepository(this.scenario);

  factory MockAuthRepository.fromEnvironment() {
    const name = String.fromEnvironment('MOCK_SESSION');
    return MockAuthRepository(
      MockSession.values.asNameMap()[name] ?? MockSession.signedOut,
    );
  }

  final MockSession scenario;
  int _attempts = 0;

  static const _customer = AppUser(
    id: 'mock-1',
    fullName: 'رنا الخطيب',
    role: UserRole.customer,
  );

  @override
  Future<Session?> restoreSession() async {
    await Future<void>.delayed(
      Duration(milliseconds: scenario == MockSession.slow ? 4000 : 600),
    );
    _attempts++;
    switch (scenario) {
      case MockSession.signedOut || MockSession.slow:
        return null;
      case MockSession.customer:
        return const Session(user: _customer);
      case MockSession.offline:
        return const Session(user: _customer, isOffline: true);
      case MockSession.error:
        // Fails once, so Retry can be tried.
        if (_attempts == 1) throw const NetworkException();
        return null;
      case MockSession.suspended:
        throw const AccountSuspendedException();
    }
  }

  @override
  Future<void> signOut() async {}
}

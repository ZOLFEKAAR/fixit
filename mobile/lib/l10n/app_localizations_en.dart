// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'FixIt';

  @override
  String get loading => 'Loading';

  @override
  String get retry => 'Retry';

  @override
  String get signOut => 'Sign out';

  @override
  String get restoreFailedTitle => 'We couldn\'t open your account';

  @override
  String get restoreFailedBody =>
      'Check your internet connection and try again.';

  @override
  String get suspendedTitle => 'Account suspended';

  @override
  String get suspendedBody =>
      'Your account has been suspended. Contact FixIt support.';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get homeTitle => 'Home';

  @override
  String get screenComingNext => 'This screen is not built yet.';

  @override
  String get offlineNotice => 'You\'re offline.';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusAccepted => 'Accepted';

  @override
  String get statusOnTheWay => 'On the way';

  @override
  String get statusInProgress => 'In progress';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusCancelled => 'Cancelled';
}

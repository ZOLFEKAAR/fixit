import 'package:flutter/foundation.dart';

import 'app_user.dart';

@immutable
class Session {
  const Session({required this.user, this.isOffline = false});

  final AppUser user;

  /// True when restored from the device because the server was unreachable.
  final bool isOffline;
}

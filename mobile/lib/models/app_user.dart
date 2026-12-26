import 'package:flutter/foundation.dart';

enum UserRole { customer, technician, admin }

@immutable
class AppUser {
  const AppUser({required this.id, required this.fullName, required this.role});

  final String id;
  final String fullName;
  final UserRole role;
}

import 'package:flutter/material.dart';

import 'app.dart';
import 'services/mock/mock_auth_repository.dart';

void main() {
  runApp(FixItApp(authRepository: MockAuthRepository.fromEnvironment()));
}

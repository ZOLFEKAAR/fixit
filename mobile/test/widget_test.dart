import 'dart:async';

import 'package:fixit/app.dart';
import 'package:fixit/models/app_exception.dart';
import 'package:fixit/models/session.dart';
import 'package:fixit/services/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(this.onRestore);

  Future<Session?> Function() onRestore;

  @override
  Future<Session?> restoreSession() => onRestore();

  @override
  Future<void> signOut() async {}
}

void main() {
  Future<void> start(WidgetTester tester, AuthRepository repository) async {
    tester.platformDispatcher.localesTestValue = const [Locale('en')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(FixItApp(authRepository: repository));
    await tester.pump();
  }

  testWidgets('shows a spinner only after one second, then sign in', (tester) async {
    final result = Completer<Session?>();
    await start(tester, FakeAuthRepository(() => result.future));
    expect(find.byType(CircularProgressIndicator), findsNothing);

    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    result.complete(null);
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('offers Retry when restoring fails', (tester) async {
    final repository = FakeAuthRepository(() async => throw const NetworkException());
    await start(tester, repository);
    await tester.pumpAndSettle();

    repository.onRestore = () async => null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('explains a suspended account', (tester) async {
    await start(
      tester,
      FakeAuthRepository(() async => throw const AccountSuspendedException()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Account suspended'), findsOneWidget);
  });
}

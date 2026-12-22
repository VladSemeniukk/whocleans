import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:whocleans/core/firebase/firebase_call.dart';
import 'package:whocleans/core/result/failure.dart';
import 'package:whocleans/core/result/result.dart';

void main() {
  test('a value comes back as Ok', () async {
    expect(await firebaseCall(() async => 214), const Ok(214));
  });

  for (final (code, failure) in <(String, Failure)>[
    ('unavailable', const NetworkFailure()),
    ('deadline-exceeded', const NetworkFailure()),
    ('network-request-failed', const NetworkFailure()),
    ('unauthenticated', const UnauthorizedFailure()),
    ('permission-denied', const ForbiddenFailure()),
    ('not-found', const NotFoundFailure()),
    ('already-exists', const ConflictFailure()),
    ('aborted', const ConflictFailure()),
    ('failed-precondition', const UnexpectedFailure()),
  ]) {
    test('$code is $failure', () async {
      final result = await firebaseCall<int>(
        () async => throw FirebaseException(plugin: 'test', code: code),
      );
      expect(result, Err<int>(failure));
    });
  }

  test('a timeout is NetworkFailure', () async {
    final result = await firebaseCall<int>(
      () async => throw TimeoutException('slow'),
    );
    expect(result, const Err<int>(NetworkFailure()));
  });

  test('any other error is UnexpectedFailure', () async {
    final result = await firebaseCall<int>(
      () async => throw const FormatException('bad document'),
    );
    expect(result, const Err<int>(UnexpectedFailure()));
  });
}

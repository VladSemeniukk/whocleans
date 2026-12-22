import 'dart:async';
import 'dart:developer' as developer;

import 'package:firebase_core/firebase_core.dart';

import '../result/failure.dart';
import '../result/result.dart';

/// Runs a Firebase request and turns its exceptions into a [Failure]. The
/// only place that catches them: every repository in `data/` goes through it.
Future<Result<T>> firebaseCall<T>(Future<T> Function() request) async {
  try {
    return Ok(await request());
  } on FirebaseException catch (e, stackTrace) {
    final failure = _failureFor(e.code);
    if (failure is UnexpectedFailure) _log(e, stackTrace);
    return Err(failure);
  } on TimeoutException {
    return Err(const NetworkFailure());
  } catch (e, stackTrace) {
    // E.g. a document that could not be parsed.
    _log(e, stackTrace);
    return Err(const UnexpectedFailure());
  }
}

/// Codes of Firestore, plus `network-request-failed` of Firebase Auth.
Failure _failureFor(String code) => switch (code) {
  'unavailable' ||
  'deadline-exceeded' ||
  'network-request-failed' => const NetworkFailure(),
  'unauthenticated' => const UnauthorizedFailure(),
  'permission-denied' => const ForbiddenFailure(),
  'not-found' => const NotFoundFailure(),
  'already-exists' || 'aborted' => const ConflictFailure(),
  _ => const UnexpectedFailure(),
};

void _log(Object error, StackTrace stackTrace) => developer.log(
  'Firebase request failed',
  name: 'firebase',
  error: error,
  stackTrace: stackTrace,
);

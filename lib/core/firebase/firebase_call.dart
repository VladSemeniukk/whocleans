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
  } catch (e, stackTrace) {
    return Err(_failureOf(e, stackTrace));
  }
}

/// The same for a live query: an error comes as an [Err] event.
Stream<Result<T>> firebaseStream<T>(Stream<T> source) => source
    .map<Result<T>>(Ok.new)
    .transform(
      StreamTransformer.fromHandlers(
        handleError: (e, stackTrace, sink) =>
            sink.add(Err(_failureOf(e, stackTrace))),
      ),
    );

/// Without a network a transaction would try for 30 seconds.
const transactionTimeout = Duration(seconds: 15);

Failure _failureOf(Object error, StackTrace stackTrace) {
  final failure = switch (error) {
    FirebaseException(:final code) => _failureFor(code),
    TimeoutException() => const NetworkFailure(),
    // E.g. a document that could not be parsed.
    _ => const UnexpectedFailure(),
  };
  if (failure is UnexpectedFailure) _log(error, stackTrace);
  return failure;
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

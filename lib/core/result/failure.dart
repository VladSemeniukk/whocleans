import 'package:equatable/equatable.dart';

/// Why an operation failed. The mapping from Firebase errors is in
/// core/firebase/firebase_call.dart.
///
/// Being `sealed`, a `switch` over it must handle every case. Failures are
/// compared by value, which `bloc_test` relies on when comparing states.
/// A screen shows `failure.text` (core/ui/failure_text.dart).
sealed class Failure extends Equatable {
  const Failure();

  @override
  List<Object?> get props => [];

  @override
  bool get stringify => true;
}

/// No connection or timeout.
final class NetworkFailure extends Failure {
  const NetworkFailure();
}

/// Nobody is signed in, or the session is over.
final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure();
}

/// The security rules don't allow it.
final class ForbiddenFailure extends Failure {
  const ForbiddenFailure();
}

/// No such document, e.g. a wrong room code.
final class NotFoundFailure extends Failure {
  const NotFoundFailure();
}

/// It already exists, or someone changed it at the same moment.
final class ConflictFailure extends Failure {
  const ConflictFailure();
}

/// Everything else: a bug on our side. The details are in the log.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure();
}

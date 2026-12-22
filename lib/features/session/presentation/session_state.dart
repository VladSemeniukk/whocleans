import 'package:equatable/equatable.dart';

import '../../../core/result/failure.dart';
import '../../auth/domain/entities/auth_user.dart';
import '../../profile/domain/entities/profile.dart';

/// How far the user got: the router picks the screens by it.
sealed class SessionState extends Equatable {
  const SessionState();

  @override
  List<Object?> get props => [];
}

/// Firebase has not answered yet.
final class SessionLoading extends SessionState {
  const SessionLoading();
}

final class SessionFailed extends SessionState {
  const SessionFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

final class SessionSignedOut extends SessionState {
  const SessionSignedOut();
}

/// Signed in for the first time: no name and pig yet.
final class SessionNeedsProfile extends SessionState {
  const SessionNeedsProfile(this.user);

  final AuthUser user;

  @override
  List<Object?> get props => [user];
}

final class SessionNeedsRoom extends SessionState {
  const SessionNeedsRoom(this.profile);

  final Profile profile;

  @override
  List<Object?> get props => [profile];
}

final class SessionInRoom extends SessionState {
  const SessionInRoom(this.profile, this.roomId);

  final Profile profile;
  final String roomId;

  @override
  List<Object?> get props => [profile, roomId];
}

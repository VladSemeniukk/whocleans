import '../../features/session/presentation/session_state.dart';
import 'routes.dart';

/// Where the user belongs at this point of the session, or `null` when
/// [location] is fine. The screens only change the session; this moves
/// between them.
String? sessionRedirect(SessionState session, String location) {
  final target = switch (session) {
    SessionLoading() || SessionFailed() => Routes.start,
    SessionSignedOut() => Routes.signIn,
    SessionNeedsProfile() => Routes.profileSetup,
    SessionNeedsRoom() => switch (location) {
      Routes.createRoom || Routes.joinRoom => location,
      _ => Routes.roomChoice,
    },
    SessionInRoom() => switch (location) {
      Routes.createRoom => Routes.invite,
      Routes.joinRoom => Routes.welcome,
      Routes.start ||
      Routes.signIn ||
      Routes.profileSetup ||
      Routes.roomChoice => Routes.home,
      _ => location,
    },
  };
  return target == location ? null : target;
}

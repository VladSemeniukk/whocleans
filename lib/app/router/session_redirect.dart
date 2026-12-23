import '../../features/session/presentation/session_state.dart';
import 'routes.dart';

/// Where the user belongs at this point of the session, or `null` when
/// [location] is fine. The screens only change the session; this moves
/// between them.
///
/// [onboarded]: this phone has seen the onboarding.
String? sessionRedirect(
  SessionState session,
  String location, {
  required bool onboarded,
}) {
  final target = switch (session) {
    SessionLoading() || SessionFailed() => Routes.start,
    SessionSignedOut() when onboarded => Routes.signIn,
    SessionSignedOut() => switch (location) {
      Routes.meet || Routes.demoWheel => location,
      _ => Routes.onboarding,
    },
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

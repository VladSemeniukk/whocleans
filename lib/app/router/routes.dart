/// All paths in one place. Screens navigate by these constants and never
/// import pages of other features.
abstract final class Routes {
  static const home = '/home';
  static const rating = '/rating';
  static const chores = '/chores';

  /// Opens over the tabs, full screen. Takes the id of a chore as `extra`, or
  /// nothing for the most urgent one.
  static const wheel = '/wheel';

  /// The room with its neighbours, over the tabs too.
  static const room = '/room';

  static const newChore = '/new-chore';

  /// After a chore is done. Takes a `Completion` as `extra`.
  static const choreDone = '/chore-done';

  /// A neighbour asks to swap, a `SwapAsk` as `extra`.
  static const swap = '/swap';

  /// The points a neighbour wants for a chore, which is the `extra`.
  static const offer = '/offer';

  /// A chore that was done, a `DoneChore` as `extra`: to object, to vote.
  static const entry = '/entry';

  // Before the tabs; session_redirect.dart picks among them.
  static const start = '/start';
  static const onboarding = '/onboarding';
  static const meetPart = 'meet';
  static const demoWheelPart = 'wheel';
  static const meet = '$onboarding/$meetPart';
  static const demoWheel = '$meet/$demoWheelPart';
  static const signIn = '/sign-in';
  static const profileSetup = '/profile-setup';
  static const roomChoice = '/room-choice';
  static const createRoomPart = 'create';
  static const joinRoomPart = 'join';
  static const createRoom = '$roomChoice/$createRoomPart';
  static const joinRoom = '$roomChoice/$joinRoomPart';
  static const invite = '/invite';
  static const welcome = '/welcome';
}

import 'package:flutter_test/flutter_test.dart';
import 'package:whocleans/features/auth/domain/entities/auth_user.dart';
import 'package:whocleans/features/profile/domain/entities/pig.dart';
import 'package:whocleans/features/session/presentation/session_cubit.dart';
import 'package:whocleans/features/session/presentation/session_state.dart';

import '../../helpers/fakes.dart';

void main() {
  test('follows the user from the first sign-in to the room and out', () async {
    final backend = FakeBackend();
    final session = SessionCubit(backend.auth, backend.profiles);
    addTearDown(session.close);
    await pumpEventQueue();
    expect(session.state, const SessionSignedOut());

    await backend.auth.signInWithGoogle();
    await pumpEventQueue();
    expect(
      session.state,
      const SessionNeedsProfile(
        AuthUser(id: 'vlad', displayName: 'Влад Семенюк'),
      ),
    );

    await backend.profiles.create(userId: 'vlad', name: 'Влад', pig: Pig.plain);
    await pumpEventQueue();
    expect(session.state, SessionNeedsRoom(backend.profile!));

    await backend.roomRepository.create(
      name: '214',
      me: backend.profile!,
      chores: const [],
    );
    await pumpEventQueue();
    expect(session.state, SessionInRoom(backend.profile!, 'new'));

    await session.signOut();
    await pumpEventQueue();
    expect(session.state, const SessionSignedOut());
  });
}

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:whocleans/core/result/failure.dart';
import 'package:whocleans/core/result/result.dart';
import 'package:whocleans/features/auth/domain/entities/auth_user.dart';
import 'package:whocleans/features/profile/domain/entities/pig.dart';
import 'package:whocleans/features/profile/domain/entities/profile.dart';
import 'package:whocleans/features/profile/domain/profile_repository.dart';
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

  test('says that it is offline, and goes on once the profile comes', () async {
    final backend = FakeBackend(user: const AuthUser(id: 'vlad'));
    final profiles = _SilentProfiles();
    final session = SessionCubit(
      backend.auth,
      profiles,
      patience: const Duration(milliseconds: 10),
    );
    addTearDown(session.close);
    await pumpEventQueue();
    expect(session.state, const SessionLoading());

    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(session.state, const SessionFailed(NetworkFailure()));

    profiles.answer.add(const Ok(null));
    await pumpEventQueue();
    expect(session.state, isA<SessionNeedsProfile>());
  });
}

class _SilentProfiles extends Fake implements ProfileRepository {
  final answer = StreamController<Result<Profile?>>();

  @override
  Stream<Result<Profile?>> watch(String userId) => answer.stream;
}

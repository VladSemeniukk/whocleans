import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../auth/domain/auth_repository.dart';
import '../../auth/domain/entities/auth_user.dart';
import '../../profile/domain/entities/profile.dart';
import '../../profile/domain/profile_repository.dart';
import 'session_state.dart';

/// One for the whole app. Follows the signed-in user and their profile.
class SessionCubit extends Cubit<SessionState> {
  SessionCubit(
    this._auth,
    this._profiles, {
    this.patience = const Duration(seconds: 10),
  }) : super(const SessionLoading()) {
    _userSubscription = _auth.watchUser().listen(_onUser);
  }

  final AuthRepository _auth;
  final ProfileRepository _profiles;

  /// Offline Firestore keeps silent about a profile that is not on the phone.
  /// After this long we say so, and still go on once the profile comes.
  final Duration patience;
  Timer? _silence;

  late final StreamSubscription<AuthUser?> _userSubscription;
  StreamSubscription<Result<Profile?>>? _profileSubscription;
  AuthUser? _user;

  /// After a [SessionFailed]: Firestore ends a live query on an error.
  void retry() => _onUser(_user);

  void _onUser(AuthUser? user) {
    _user = user;
    unawaited(_profileSubscription?.cancel());
    _profileSubscription = null;
    _silence?.cancel();
    if (user == null) {
      emit(const SessionSignedOut());
      return;
    }
    emit(const SessionLoading());
    _profileSubscription = _profiles.watch(user.id).listen((result) {
      _silence?.cancel();
      emit(_stateFor(user, result));
    });
    _silence = Timer(
      patience,
      () => emit(const SessionFailed(NetworkFailure())),
    );
  }

  SessionState _stateFor(AuthUser user, Result<Profile?> result) =>
      switch (result) {
        Err(:final failure) => SessionFailed(failure),
        Ok(value: null) => SessionNeedsProfile(user),
        Ok(value: final profile?) => switch (profile.roomId) {
          null => SessionNeedsRoom(profile),
          final roomId => SessionInRoom(profile, roomId),
        },
      };

  /// The new state comes from the auth stream.
  Future<void> signOut() => _auth.signOut();

  @override
  Future<void> close() async {
    _silence?.cancel();
    await _userSubscription.cancel();
    await _profileSubscription?.cancel();
    return super.close();
  }
}

import 'package:equatable/equatable.dart';

import 'pig.dart';

/// The user's own document: their name, pig and the one room they live in.
class Profile extends Equatable {
  const Profile({
    required this.id,
    required this.name,
    required this.pig,
    this.roomId,
  });

  /// The longest name the security rules take.
  static const maxName = 20;

  final String id;
  final String name;
  final Pig pig;
  final String? roomId;

  /// «Влад» of the «Влад Семенюк» that Google gives.
  static String suggestName(String? displayName) {
    final first = (displayName ?? '').trim().split(RegExp(r'\s+')).first;
    return first.length > maxName ? first.substring(0, maxName) : first;
  }

  @override
  List<Object?> get props => [id, name, pig, roomId];
}

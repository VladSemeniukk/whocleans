import 'package:equatable/equatable.dart';

import '../../../profile/domain/entities/pig.dart';
import 'room_code.dart';

class Room extends Equatable {
  const Room({
    required this.id,
    required this.name,
    required this.code,
    required this.ownerId,
    required this.members,
  });

  /// The same limits are in the security rules.
  static const maxName = 30;
  static const maxMembers = 12;

  final String id;
  final String name;
  final RoomCode code;
  final String ownerId;

  /// In the order they came.
  final List<Member> members;

  bool get isFull => members.length >= maxMembers;

  /// Who becomes the admin when [userId] leaves: the one who has been here
  /// the longest. `null` when nobody else is left.
  String? ownerWithout(String userId) {
    if (userId != ownerId) return ownerId;
    return members.where((member) => member.id != userId).firstOrNull?.id;
  }

  @override
  List<Object?> get props => [id, name, code, ownerId, members];
}

class Member extends Equatable {
  const Member({
    required this.id,
    required this.name,
    required this.pig,
    required this.joinedAt,
  });

  final String id;
  final String name;
  final Pig pig;
  final DateTime joinedAt;

  @override
  List<Object?> get props => [id, name, pig, joinedAt];
}

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../profile/domain/entities/pig.dart';
import '../../../profile/domain/entities/profile.dart';
import '../../domain/entities/room.dart';
import '../../domain/entities/room_code.dart';

/// `rooms/{roomId}`.
abstract final class RoomDto {
  static Map<String, Object?> create({
    required String name,
    required RoomCode code,
    required Profile me,
  }) => {
    'name': name,
    'code': code.value,
    'ownerId': me.id,
    'members': {me.id: member(me)},
    'createdAt': FieldValue.serverTimestamp(),
  };

  static Map<String, Object?> member(Profile me) => {
    'name': me.name,
    'pig': me.pig.name,
    'joinedAt': FieldValue.serverTimestamp(),
  };

  static Room parse(String id, Map<String, Object?> data) {
    final members = [
      for (final MapEntry(:key, :value)
          in (data['members']! as Map<String, Object?>).entries)
        _parseMember(key, value! as Map<String, Object?>),
    ]..sort((a, b) => a.joinedAt.compareTo(b.joinedAt));
    return Room(
      id: id,
      name: data['name']! as String,
      code: RoomCode.tryParse(data['code']! as String)!,
      ownerId: data['ownerId']! as String,
      members: members,
    );
  }

  static Member _parseMember(String id, Map<String, Object?> data) => Member(
    id: id,
    name: data['name']! as String,
    pig: Pig.parse(data['pig']),
    joinedAt: (data['joinedAt']! as Timestamp).toDate().toUtc(),
  );
}

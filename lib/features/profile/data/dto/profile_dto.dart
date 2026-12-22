import '../../domain/entities/pig.dart';
import '../../domain/entities/profile.dart';

/// `users/{uid}`.
abstract final class ProfileDto {
  static Map<String, Object?> create({
    required String name,
    required Pig pig,
  }) => {'name': name, 'pig': pig.name, 'roomId': null};

  static Profile parse(String id, Map<String, Object?> data) => Profile(
    id: id,
    name: data['name']! as String,
    pig: Pig.parse(data['pig']),
    roomId: data['roomId'] as String?,
  );
}

import 'package:flutter_test/flutter_test.dart';
import 'package:whocleans/features/profile/domain/entities/pig.dart';
import 'package:whocleans/features/profile/domain/entities/profile.dart';
import 'package:whocleans/features/room/domain/entities/room.dart';
import 'package:whocleans/features/room/domain/entities/room_code.dart';

import '../../helpers/fakes.dart';

Room _room(List<String> ids) => Room(
  id: 'r1',
  name: 'Кімната 214',
  code: RoomCode.tryParse('A7K29Q')!,
  ownerId: 'vlad',
  members: [
    for (final (i, id) in ids.indexed)
      memberOf(
        Profile(id: id, name: id, pig: Pig.plain),
        day: i + 1,
      ),
  ],
);

void main() {
  test('the longest-staying neighbour becomes the admin', () {
    expect(_room(['vlad', 'nazar', 'oleh']).ownerWithout('vlad'), 'nazar');
  });

  test('the admin stays when a neighbour leaves', () {
    expect(_room(['vlad', 'nazar']).ownerWithout('nazar'), 'vlad');
  });

  test('nobody is left after the last one', () {
    expect(_room(['vlad']).ownerWithout('vlad'), isNull);
  });
}

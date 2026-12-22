import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:whocleans/features/room/domain/entities/room_code.dart';

void main() {
  test('takes a code however it is typed', () {
    for (final text in ['A7K29Q', 'a7k-29q', ' A7K 29Q\n', 'А7К–29Q']) {
      expect(RoomCode.tryParse(text)?.value, 'A7K29Q', reason: text);
    }
  });

  test('an unfinished code is not a code', () {
    expect(RoomCode.tryParse('A7K-29'), isNull);
    expect(RoomCode.tryParse(''), isNull);
  });

  test('shows the code in two halves', () {
    expect('${RoomCode.tryParse('A7K29Q')}', 'A7K-29Q');
  });

  test('random codes have no look-alikes', () {
    final random = Random(1);
    for (var i = 0; i < 500; i++) {
      // The same expression is in firestore.rules.
      expect(RoomCode.random(random).value, matches(r'^[A-HJKMNP-Z2-9]{6}$'));
    }
  });
}

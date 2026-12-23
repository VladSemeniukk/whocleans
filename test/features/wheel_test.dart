import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:whocleans/features/chores/domain/entities/chore.dart';
import 'package:whocleans/features/chores/domain/entities/schedule.dart';
import 'package:whocleans/features/wheel/domain/usecases/spin_wheel_use_case.dart';
import 'package:whocleans/features/wheel/domain/wheel_turn.dart';

import '../helpers/fakes.dart';

void main() {
  test('stops at the winner, both ways, after the distance of the swipe', () {
    final random = Random(1);
    for (var count = 2; count <= 12; count++) {
      for (var winner = 0; winner < count; winner++) {
        for (final way in [1, -1]) {
          final from = random.nextDouble() * 50 - 25;
          final to = WheelTurn.stop(
            from: from,
            distance: way * 10,
            winner: winner,
            count: count,
            shift: random.nextDouble() * 2 - 1,
          );
          expect(WheelTurn.at(to, count), winner);
          expect((to - from) * way, inInclusiveRange(10, 10 + 2 * pi));
        }
      }
    }
  });

  test('picks only those in the game, each with the same chance', () async {
    final chore = Chore(
      id: 'c',
      title: 'Помити посуд',
      icon: ChoreIcon.dishes,
      points: 3,
      schedule: const EveryDays(1),
      createdBy: 'a',
      dueAt: DateTime.utc(2026, 12, 22, 19),
    );
    final backend = FakeBackend(chores: [chore]);
    final spin = SpinWheelUseCase(backend.choreRepository, Random(1));
    final wins = <String, int>{};
    for (var i = 0; i < 3000; i++) {
      await spin(
        roomId: 'r',
        chore: chore,
        among: const ['a', 'b', 'd'],
        myId: 'a',
      );
      final result = backend.chores.single.spin!;
      expect(result.dueAt, chore.dueAt);
      wins[result.winner] = (wins[result.winner] ?? 0) + 1;
    }
    expect(wins.keys.toSet(), {'a', 'b', 'd'});
    expect(wins.values, everyElement(inInclusiveRange(900, 1100)));
  });
}

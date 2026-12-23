import 'package:flutter_test/flutter_test.dart';
import 'package:whocleans/features/chores/domain/chore_board.dart';
import 'package:whocleans/features/chores/domain/entities/chore.dart';
import 'package:whocleans/features/chores/domain/entities/done_chore.dart';
import 'package:whocleans/features/chores/domain/entities/schedule.dart';
import 'package:whocleans/features/profile/domain/entities/pig.dart';
import 'package:whocleans/features/rating/domain/rating.dart';
import 'package:whocleans/features/room/domain/entities/room.dart';

final _at = DateTime.utc(2026, 12, 23, 10);

DoneChore _done({Map<String, bool>? votes, String by = 'a', int points = 3}) =>
    DoneChore(
      id: 'c_1',
      week: '2026-12-21',
      title: 'Помити посуд',
      icon: ChoreIcon.dishes,
      points: points,
      by: by,
      at: _at,
      objection: votes == null
          ? null
          : Objection(
              by: votes.keys.first,
              at: _at.add(const Duration(hours: 1)),
              text: '',
              votes: votes,
            ),
    );

Chore _chore({
  int points = 3,
  PointsOffer? offer,
  Schedule schedule = const EveryDays(1),
  Tally? tally,
  LastDone? lastDone,
  Spin? spin,
}) => Chore(
  id: 'c',
  title: 'Помити посуд',
  icon: ChoreIcon.dishes,
  points: points,
  schedule: schedule,
  createdBy: 'a',
  dueAt: _at,
  offer: offer,
  tally: tally,
  lastDone: lastDone,
  spin: spin,
);

ChoreBoard _board(
  List<String> members, {
  String myId = 'a',
  List<Chore> chores = const [],
  List<DoneChore> done = const [],
  int hours = 2,
}) => ChoreBoard(
  members: [
    for (final id in members)
      Member(id: id, name: id, pig: Pig.plain, joinedAt: DateTime.utc(2026)),
  ],
  myId: myId,
  chores: chores,
  done: done,
  now: _at.add(Duration(hours: hours)).toLocal(),
);

void main() {
  group('a chore that is done', () {
    const two = ['a', 'b'];
    const three = ['a', 'b', 'c'];
    const four = ['a', 'b', 'c', 'd'];
    DoneStatus status(
      List<String> members, {
      Map<String, bool>? votes,
      int hours = 2,
    }) => _done(votes: votes).status(_at.add(Duration(hours: hours)), members);

    test('counts after three hours, or at once when alone', () {
      expect(status(two), DoneStatus.waiting);
      expect(status(two, hours: 3), DoneStatus.counted);
      expect(status(['a']), DoneStatus.counted);
      // There is nothing to object to.
      expect(_done(points: 0).status(_at, two), DoneStatus.counted);
    });

    test('of two people nobody takes the points alone', () {
      const objected = {'b': false};
      expect(status(two, votes: objected), DoneStatus.disputed);
      expect(status(two, votes: {...objected, 'a': true}), DoneStatus.counted);
      // Has nothing to say to it.
      expect(status(two, votes: objected, hours: 4), DoneStatus.rejected);
      // Changed their mind.
      expect(status(two, votes: {'b': true}), DoneStatus.counted);
    });

    test('the vote ends as soon as the rest cannot change it', () {
      expect(status(three, votes: {'b': false}), DoneStatus.disputed);
      expect(
        status(three, votes: {'b': false, 'c': false}),
        DoneStatus.rejected,
      );
      expect(
        status(three, votes: {'b': false, 'c': true}),
        DoneStatus.disputed,
      );
      expect(
        status(three, votes: {'b': false, 'c': true, 'a': true}),
        DoneStatus.counted,
      );
      expect(
        status(four, votes: {'b': false, 'c': false}),
        DoneStatus.disputed,
      );
      expect(
        status(four, votes: {'b': false, 'c': false, 'd': true, 'a': true}),
        DoneStatus.counted,
      );
    });

    test('silence is not a voice, and an even vote counts it', () {
      expect(
        status(four, votes: {'b': false, 'c': true}, hours: 4),
        DoneStatus.counted,
      );
      expect(status(four, votes: {'b': false}, hours: 4), DoneStatus.rejected);
    });

    test('who has left has no voice', () {
      expect(status(two, votes: {'gone': false}, hours: 4), DoneStatus.counted);
      expect(status(['a'], votes: {'b': false}), DoneStatus.counted);
    });
  });

  test('only what counts is in the rating', () {
    int points(DoneChore entry, int hours) {
      final board = _board(['a', 'b'], done: [entry], hours: hours);
      return ratingOf(
        board.members,
        board.done,
        board.now,
      ).firstWhere((score) => score.member.id == 'a').points;
    }

    expect(points(_done(), 2), 0);
    expect(points(_done(), 3), 3);
    expect(points(_done(votes: {'b': false}), 4), 0);
    expect(_board(['a', 'b'], done: [_done()]).waitingPoints, 3);
    expect(_board(['a', 'b'], done: [_done()], hours: 3).waitingPoints, 0);
  });

  test('asks the ones who have not answered yet', () {
    final mine = _chore(offer: const PointsOffer(points: 5, by: 'a'));
    final theirs = _chore(offer: const PointsOffer(points: 5, by: 'b'));
    expect(_board(['a', 'b'], chores: [mine, theirs]).offers, [theirs]);
    // Everybody else has left.
    expect(_board(['a'], chores: [mine]).offers, [mine]);

    final disputed = _done(votes: {'b': false});
    const members = ['a', 'b', 'c', 'd'];
    expect(_board(members, myId: 'b', done: [disputed]).disputes, isEmpty);
    expect(_board(members, myId: 'c', done: [disputed]).disputes, [disputed]);
    // Later it is to be done again.
    final later = _board(members, done: [disputed], hours: 5);
    expect(later.disputes, isEmpty);
    expect(later.redos, [disputed]);
    expect(later.doneToday, isEmpty);
  });

  group('the points of a chore', () {
    Chore edit(Chore chore, int points, {bool alone = false}) => chore.edited(
      title: chore.title,
      icon: chore.icon,
      points: points,
      schedule: chore.schedule,
      assigneeId: null,
      byWheel: false,
      pausedUntil: null,
      now: _at,
      myId: 'a',
      alone: alone,
    );

    test('more of them wait for a neighbour, fewer do not', () {
      final raised = edit(_chore(), 5);
      expect(raised.points, 3);
      expect(raised.offer, const PointsOffer(points: 5, by: 'a'));
      expect(edit(raised, 1).points, 1);
      expect(edit(raised, 1).offer, isNull);
      expect(edit(_chore(), 5, alone: true).points, 5);
      expect(edit(_chore(), 5, alone: true).offer, isNull);
    });

    test('another change leaves an offer as it was', () {
      const offer = PointsOffer(points: 5, by: 'b');
      final unpaid = _chore(points: 0, offer: offer);
      expect(unpaid.shownPoints, 5);
      expect(edit(unpaid, 5).points, 0);
      expect(edit(unpaid, 5).offer, offer);
      final raised = _chore(offer: offer);
      expect(edit(raised, 3).offer, offer);
    });
  });

  group('the daily limit', () {
    final now = DateTime(2026, 12, 23, 12);
    Tally tally(int count, [String day = '2026-12-23']) =>
        Tally(day: day, count: count);

    test('a chore gives points once a day, one as needed three times', () {
      expect(_chore().rewardAt(now), 3);
      expect(_chore(tally: tally(1)).rewardAt(now), 0);
      expect(_chore(tally: tally(1, '2026-12-22')).rewardAt(now), 3);
      const asNeeded = AsNeeded();
      expect(_chore(schedule: asNeeded, tally: tally(2)).rewardAt(now), 3);
      expect(_chore(schedule: asNeeded, tally: tally(3)).rewardAt(now), 0);
    });

    test('nothing before a neighbour agrees', () {
      final unpaid = _chore(
        points: 0,
        offer: const PointsOffer(points: 5, by: 'a'),
      );
      expect(unpaid.rewardAt(now), 0);
    });
  });

  test('tells who was not in the wheel', () {
    final chore = _chore(
      spin: Spin(dueAt: _at, among: const ['a', 'b'], winner: 'a', by: 'b'),
    );
    final board = _board(['a', 'b', 'c'], chores: [chore]);
    expect([for (final member in board.leftOut(chore)) member.id], ['c']);
    expect(board.leftOut(_chore()), isEmpty);
  });
}

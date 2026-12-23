import 'package:equatable/equatable.dart';

import '../../room/domain/entities/room.dart';
import 'entities/chore.dart';
import 'entities/done_chore.dart';
import 'entities/schedule.dart';

/// One time a chore is to be done, and by whom.
class Turn {
  const Turn({
    required this.chore,
    required this.due,
    required this.member,
    this.spun = false,
    this.insteadOf,
  });

  final Chore chore;

  /// Local.
  final DateTime due;

  /// `null` until the wheel picks somebody.
  final Member? member;

  /// Whether the wheel picked [member].
  final bool spun;

  /// Whose turn it was before [member] took it over.
  final Member? insteadOf;
}

/// A neighbour asks the user to do [chore] for them.
class SwapAsk extends Equatable {
  const SwapAsk({required this.chore, required this.inReturn});

  final Chore chore;

  /// The chore of the user they take for it, or `null` for a favour.
  final Chore? inReturn;

  Swap get swap => chore.swap!;

  @override
  List<Object?> get props => [chore, inReturn];
}

/// The chores of a room as they are at [now]: what the home screen and the
/// chores tab show.
class ChoreBoard {
  ChoreBoard({
    required this.members,
    required this.myId,
    required this.chores,
    required this.done,
    required this.now,
  }) : assert(members.isNotEmpty);

  /// In the order they came.
  final List<Member> members;
  final String myId;
  final List<Chore> chores;

  /// Done this week.
  final List<DoneChore> done;

  /// Local.
  final DateTime now;

  late final _ids = [for (final member in members) member.id];
  late final _byId = {for (final member in members) member.id: member};

  Member? member(String id) => _byId[id];

  /// `null` when it is up to the wheel.
  Member? turnOf(Chore chore) => _byId[chore.turn(_ids)];

  /// What the wheel decided about the current deadline.
  Spin? decisionOf(Chore chore) => chore.decision(_ids);

  /// What the wheel can still decide: first what waits for it, then the
  /// soonest. Nothing for one person.
  late final List<Chore> forWheel =
      [
        if (members.length > 1)
          for (final chore in chores)
            if (chore.dueAt != null &&
                !chore.isPaused(now) &&
                decisionOf(chore) == null &&
                chore.swapped(_ids) == null)
              chore,
      ]..sort(
        (a, b) => a.byWheel != b.byWheel
            ? (a.byWheel ? -1 : 1)
            : a.dueAt!.compareTo(b.dueAt!),
      );

  List<Member> orderOf(Chore chore) => [
    for (final id in chore.order(_ids)) _byId[id]!,
  ];

  /// To do today or since earlier, the soonest first.
  late final List<Turn> today = [
    for (final chore in chores)
      if (chore.dueAt?.toLocal() case final due?)
        if (due.isBefore(_day(1)) || chore.schedule is AsNeeded)
          _current(chore, due),
  ]..sort(_byDue);

  /// The turn for the deadline [due] that [chore] waits for.
  Turn _current(Chore chore, DateTime due) {
    final swap = chore.swapped(_ids);
    return Turn(
      chore: chore,
      due: due,
      member: turnOf(chore),
      spun: swap == null && decisionOf(chore) != null,
      insteadOf: _byId[swap?.from],
    );
  }

  late final List<Turn> overdue = [
    for (final turn in today)
      if (isOverdue(turn)) turn,
  ];

  late final List<Turn> mine = [
    for (final turn in today)
      if (!isOverdue(turn) && turn.member?.id == myId) turn,
  ];

  late final List<Turn> neighbours = [
    for (final turn in today)
      if (!isOverdue(turn) && turn.member != null && turn.member!.id != myId)
        turn,
  ];

  /// Waiting for the wheel.
  late final List<Turn> undecided = [
    for (final turn in today)
      if (!isOverdue(turn) && turn.member == null) turn,
  ];

  /// Today somebody has to spin the wheel, also for a chore that is late.
  late final bool wheelWaits = today.any((turn) => turn.member == null);

  bool get alone => members.length == 1;

  DoneStatus statusOf(DoneChore entry) => entry.status(now, _ids);

  bool _isOver(DoneChore entry) => switch (statusOf(entry)) {
    DoneStatus.counted || DoneStatus.rejected => true,
    DoneStatus.waiting || DoneStatus.disputed => false,
  };

  bool _isToday(DoneChore entry) => !entry.at.toLocal().isBefore(_day(0));

  /// The latest first. Not what has to be done again.
  late final List<DoneChore> doneToday = [
    for (final entry in done)
      if (_isToday(entry) && statusOf(entry) != DoneStatus.rejected) entry,
  ]..sort((a, b) => b.at.compareTo(a.at));

  /// For the list: also since yesterday while the neighbours can still say
  /// something.
  late final List<DoneChore> doneLately = [
    for (final entry in done)
      if (_isToday(entry) || !_isOver(entry)) entry,
  ]..sort((a, b) => b.at.compareTo(a.at));

  /// The chores whose points wait for my answer. One's own offer is for the
  /// neighbours, unless they have all left.
  late final List<Chore> offers = [
    for (final chore in chores)
      if (chore.offer case final offer? when offer.by != myId || alone) chore,
  ];

  /// What waits for my voice.
  late final List<DoneChore> disputes = [
    for (final entry in done)
      if (statusOf(entry) == DoneStatus.disputed &&
          !entry.objection!.votes.containsKey(myId))
        entry,
  ];

  /// What I have to do again.
  late final List<DoneChore> redos = [
    for (final entry in done)
      if (entry.by == myId && statusOf(entry) == DoneStatus.rejected) entry,
  ];

  /// The neighbours ask me to do a chore for them.
  late final List<SwapAsk> swapAsks = [
    for (final chore in chores)
      if (_askOf(chore) case final ask? when ask.swap.to == myId) ask,
  ];

  bool get hasAsks =>
      swapAsks.isNotEmpty ||
      offers.isNotEmpty ||
      disputes.isNotEmpty ||
      redos.isNotEmpty;

  /// What somebody asks about [chore], while it can still be answered: it is
  /// their turn, in time, and what they take in return is there too.
  SwapAsk? _askOf(Chore chore) {
    final swap = chore.swap;
    if (swap == null ||
        swap.status != SwapStatus.asked ||
        swap.dueAt != chore.dueAt ||
        !_byId.containsKey(swap.to) ||
        !chore.canGive(swap.from, _ids, now)) {
      return null;
    }
    final wanted = swap.inReturn;
    if (wanted == null) return SwapAsk(chore: chore, inReturn: null);
    final other = chores.where((it) => it.id == wanted.choreId).firstOrNull;
    return other != null &&
            other.dueAt == wanted.dueAt &&
            other.canGive(swap.to, _ids, now)
        ? SwapAsk(chore: chore, inReturn: other)
        : null;
  }

  /// Whether somebody has taken the current time of [chore] over.
  bool isSwapped(Chore chore) => chore.swapped(_ids) != null;

  /// Whether I can ask somebody to do [turn] for me.
  bool canSwap(Turn turn) =>
      turn.chore.dueAt!.isAtSameMomentAs(turn.due) &&
      turn.chore.canGive(myId, _ids, now);

  /// Whether a favour is paid back by itself: the next time [chore] is again
  /// with whose turn it is now. Not for one of the wheel, of one person or
  /// done only once.
  bool comesBack(Chore chore) =>
      !chore.byWheel &&
      chore.schedule is! Once &&
      !_byId.containsKey(chore.assigneeId);

  /// Who I have asked to do [chore] and who has not answered yet.
  Member? asked(Chore chore) => switch (_askOf(chore)?.swap) {
    final swap? when swap.from == myId => _byId[swap.to],
    _ => null,
  };

  /// Who has just refused to do [chore] for me.
  Member? refused(Chore chore) => switch (chore.swap) {
    Swap(:final from, :final to, :final dueAt, status: SwapStatus.refused)
        when from == myId && dueAt == chore.dueAt =>
      _byId[to],
    _ => null,
  };

  /// What I can take from [member] in return for [chore]: their turns of a
  /// week, the soonest first.
  List<Turn> returnsOf(Member member, {required Chore chore}) => [
    for (final other in chores)
      if (other.id != chore.id && other.canGive(member.id, _ids, now))
        if (other.dueAt!.toLocal() case final due when due.isBefore(_day(7)))
          _current(other, due),
  ]..sort(_byDue);

  /// How many chores [member] has on the day of [due].
  int busyOn(DateTime due, Member member) {
    final days = _daysFromToday(due);
    return (days <= 0 ? today : ahead(days))
        .where((turn) => turn.member?.id == member.id)
        .length;
  }

  /// My points that the neighbours can still object to.
  late final int waitingPoints = [
    for (final entry in done)
      if (entry.by == myId && !_isOver(entry)) entry.points,
  ].fold(0, (sum, points) => sum + points);

  /// Who lives here and was not in the wheel when it decided about [chore].
  List<Member> leftOut(Chore chore) => switch (decisionOf(chore)) {
    null => const [],
    final spin => [
      for (final member in members)
        if (!spin.among.contains(member.id)) member,
    ],
  };

  bool isOverdue(Turn turn) => turn.due.isBefore(now);

  /// The turns of the day [days] after today, if everyone does their own in
  /// time. A chore «as needed» cannot be foreseen.
  List<Turn> ahead(int days) => _ahead[days] ?? const [];

  /// The first [count] chores of the days after today, each once.
  List<Turn> next(int count) {
    final seen = <String>{};
    return [
      for (var i = 1; i <= DateTime.daysPerWeek; i++)
        for (final turn in ahead(i))
          if (seen.add(turn.chore.id)) turn,
    ].take(count).toList();
  }

  /// 0 is today.
  DateTime day(int days) => _day(days);

  /// Who does the most on each day of this week, from Monday: by the points
  /// they got on the past days, and by whose turn it is from today on. `null`
  /// for a day without chores.
  late final List<Member?> onDuty = [
    for (var i = 0; i < DateTime.daysPerWeek; i++)
      _busiest(i - (now.weekday - DateTime.monday)),
  ];

  Member? _busiest(int days) {
    final points = <String, int>{};
    void add(String id, int value) {
      if (_byId.containsKey(id)) points[id] = (points[id] ?? 0) + value;
    }

    if (days <= 0) {
      for (final entry in done) {
        final at = entry.at.toLocal();
        if (!at.isBefore(_day(days)) && at.isBefore(_day(days + 1))) {
          add(entry.by, entry.points);
        }
      }
    }
    if (days >= 0) {
      for (final turn in days == 0 ? today : ahead(days)) {
        if (turn.member case final member?) {
          add(member.id, turn.chore.shownPoints);
        }
      }
    }
    if (points.isEmpty) return null;
    return _byId[points.entries
        .reduce((a, b) => b.value > a.value ? b : a)
        .key];
  }

  /// A week ahead, by the number of days from today.
  late final Map<int, List<Turn>> _ahead = () {
    final days = <int, List<Turn>>{};
    for (final chore in chores) {
      final schedule = chore.schedule;
      DateTime? due = chore.dueAt?.toLocal();
      if (schedule is! TimedSchedule) continue;
      for (var time = 0; due != null && due.isBefore(_day(8)); time++) {
        final day = _daysFromToday(due);
        if (day > 0) {
          (days[day] ??= []).add(
            time == 0
                ? _current(chore, due)
                : Turn(
                    chore: chore,
                    due: due,
                    member: _byId[chore.turn(_ids, time)],
                  ),
          );
        }
        due = schedule.next(due: due, doneAt: day < 0 ? now : due);
      }
    }
    for (final turns in days.values) {
      turns.sort(_byDue);
    }
    return days;
  }();

  DateTime _day(int days) => DateTime(now.year, now.month, now.day + days);

  /// Counted in UTC, where every day is 24 hours long.
  int _daysFromToday(DateTime day) => DateTime.utc(
    day.year,
    day.month,
    day.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;

  static int _byDue(Turn a, Turn b) => a.due.compareTo(b.due);
}

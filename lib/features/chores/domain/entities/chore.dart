import 'package:equatable/equatable.dart';

import 'schedule.dart';

/// In the order of the picker. The names are stored in Firestore and checked
/// by the security rules: don't rename them.
enum ChoreIcon {
  trash,
  dishes,
  floor,
  vacuum,
  windows,
  bathroom,
  stove,
  plants,
  laundry,
  shopping,
  pet,
  other;

  /// An icon from a newer app version shows as the star.
  static ChoreIcon parse(Object? name) => values.asNameMap()[name] ?? other;

  /// The icon for a [title] in Ukrainian or English, or the star.
  static ChoreIcon guess(String title) {
    final text = title.toLowerCase();
    for (final MapEntry(key: icon, value: roots) in _roots.entries) {
      if (roots.any(text.contains)) return icon;
    }
    return other;
  }

  // The first match wins: «помити посуд» is about the dishes.
  static const _roots = {
    trash: ['смітт', 'trash', 'garbage', 'rubbish'],
    vacuum: ['пилосос', 'vacuum'],
    pet: ['кот', 'кіт', 'киць', 'собак', 'твар', 'пес', 'pet', 'cat', 'dog'],
    windows: ['вікн', 'дзеркал', 'window', 'mirror'],
    plants: ['квіт', 'рослин', 'вазон', 'plant', 'flower'],
    laundry: ['прання', 'попрати', 'рушник', 'білизн', 'laundry', 'towel'],
    shopping: ['купити', 'покупк', 'продукт', 'buy', 'shop', 'groceries'],
    stove: ['плит', 'духовк', 'stove', 'oven'],
    bathroom: ['санвуз', 'туалет', 'унітаз', 'ванн', 'душ', 'bath', 'toilet'],
    dishes: ['посуд', 'тарілк', 'dish', 'plates'],
    floor: ['підлог', 'підмес', 'floor', 'mop', 'sweep'],
  };
}

/// What a chore gives: easy, medium, hard.
const chorePoints = [1, 3, 5];

/// What a neighbour fills in for a new chore.
class ChoreDraft extends Equatable {
  const ChoreDraft({
    required this.title,
    required this.icon,
    required this.points,
    required this.schedule,
    this.assigneeId,
    this.byWheel = false,
    this.startsIn = 0,
  });

  /// The same limit is in the security rules.
  static const maxTitle = 40;

  final String title;
  final ChoreIcon icon;
  final int points;
  final Schedule schedule;

  /// Always this neighbour, instead of turns.
  final String? assigneeId;

  /// The wheel picks somebody each time, instead of turns.
  final bool byWheel;

  /// Puts the first time off by this many days, so the weekly chores of a new
  /// room don't all come on the first day.
  final int startsIn;

  ChoreDraft worth(int points) => ChoreDraft(
    title: title,
    icon: icon,
    points: points,
    schedule: schedule,
    assigneeId: assigneeId,
    byWheel: byWheel,
    startsIn: startsIn,
  );

  /// `null` for a chore that waits to be called for.
  DateTime? firstDue(DateTime now) => switch (schedule) {
    final TimedSchedule timed => timed.first(
      DateTime(now.year, now.month, now.day + startsIn, now.hour, now.minute),
    ),
    AsNeeded() => null,
  };

  @override
  List<Object?> get props => [
    title,
    icon,
    points,
    schedule,
    assigneeId,
    byWheel,
    startsIn,
  ];
}

/// The points somebody wants for a chore. They count once a neighbour
/// agrees: nobody gives points to themselves.
class PointsOffer extends Equatable {
  const PointsOffer({required this.points, required this.by});

  final int points;
  final String by;

  @override
  List<Object?> get props => [points, by];
}

/// How many times a chore was done on the [day] it was last done.
class Tally extends Equatable {
  const Tally({required this.day, required this.count});

  /// Local, `2026-12-23`.
  final String day;
  final int count;

  @override
  List<Object?> get props => [day, count];
}

class LastDone extends Equatable {
  const LastDone({required this.by, required this.at});

  final String by;
  final DateTime at;

  @override
  List<Object?> get props => [by, at];
}

/// What the wheel decided about one deadline of a chore.
class Spin extends Equatable {
  const Spin({
    required this.dueAt,
    required this.among,
    required this.winner,
    required this.by,
  });

  /// The deadline it is about. The chore moves on to the next one when it is
  /// done, and the result is over by itself.
  final DateTime dueAt;

  /// Who took part, in the order of the wheel.
  final List<String> among;
  final String winner;

  /// Who spun it.
  final String by;

  @override
  List<Object?> get props => [dueAt, among, winner, by];
}

enum SwapStatus { asked, agreed, refused }

/// What the one who asks does in return: the nearest time of another chore.
class SwapReturn extends Equatable {
  const SwapReturn({required this.choreId, required this.dueAt});

  final String choreId;
  final DateTime dueAt;

  @override
  List<Object?> get props => [choreId, dueAt];
}

/// Somebody asks a neighbour to do a chore for them, this one time.
class Swap extends Equatable {
  const Swap({
    required this.dueAt,
    required this.from,
    required this.to,
    this.inReturn,
    this.status = SwapStatus.asked,
  });

  /// The deadline it is about, as in [Spin]: the next one is without it.
  final DateTime dueAt;

  /// Whose turn it was.
  final String from;
  final String to;

  /// `null` for a favour: then the next turn is again with [from].
  final SwapReturn? inReturn;
  final SwapStatus status;

  @override
  List<Object?> get props => [dueAt, from, to, inReturn, status];
}

class Chore extends Equatable {
  const Chore({
    required this.id,
    required this.title,
    required this.icon,
    required this.points,
    required this.schedule,
    required this.createdBy,
    this.dueAt,
    this.queue = const [],
    this.offset = 0,
    this.assigneeId,
    this.byWheel = false,
    this.spin,
    this.swap,
    this.pausedUntil,
    this.lastDone,
    this.offer,
    this.tally,
  });

  final String id;
  final String title;
  final ChoreIcon icon;

  /// What it gives now: 0 for a new chore until a neighbour agrees to
  /// [offer]. For the screen see [shownPoints].
  final int points;
  final Schedule schedule;
  final String createdBy;

  /// The current deadline, in UTC like every stored time. `null` while a
  /// chore «as needed» sleeps.
  final DateTime? dueAt;

  /// Who does it next, first to last, as of the last time it was done. Read
  /// it through [order]: neighbours come and go.
  final List<String> queue;

  /// The number of the chore in the room. Spreads the turns, see [order].
  final int offset;

  /// Always this neighbour, instead of turns.
  final String? assigneeId;

  /// The wheel picks somebody each time, instead of turns.
  final bool byWheel;

  /// The last one, maybe about an earlier deadline: read it through
  /// [decision].
  final Spin? spin;

  /// The last one, maybe about an earlier deadline too: read it through
  /// [swapped] and the board.
  final Swap? swap;
  final DateTime? pausedUntil;
  final LastDone? lastDone;

  /// Waits for a neighbour, in place of [points].
  final PointsOffer? offer;
  final Tally? tally;

  /// Whether none of its points were agreed to yet.
  bool get isUnpaid => points == 0;

  int get shownPoints => isUnpaid ? offer?.points ?? 0 : points;

  /// How many times a day it gives points. The security rules count too.
  int get dailyLimit => schedule is AsNeeded ? 3 : 1;

  /// [tally] once it is done at [now], local.
  Tally tallyAt(DateTime now) {
    final day = dayId(now);
    return Tally(
      day: day,
      count: switch (tally) {
        Tally(day: final last, :final count) when last == day => count + 1,
        _ => 1,
      },
    );
  }

  /// What doing it at [now] gives. Moving the time of a chore must not make
  /// more points, so past [dailyLimit] there are none.
  int rewardAt(DateTime now) {
    final counts = switch (schedule) {
      // It goes when it is done, and its tally with it.
      Once() => lastDone == null || now.difference(lastDone!.at).inHours >= 12,
      _ => tallyAt(now).count <= dailyLimit,
    };
    return counts ? points : 0;
  }

  /// The queue of those who live here now ([members], in the order they
  /// came). Nothing is written when somebody joins or leaves:
  ///
  /// - who left is skipped, so the turn is with the next one;
  /// - who is new takes the place [offset] gives, a different one in each
  ///   chore. That is an even share of the chores, not all or none of them.
  List<String> order(List<String> members) {
    final order = [
      for (final id in queue)
        if (members.contains(id)) id,
    ];
    for (final id in members) {
      if (!order.contains(id)) order.insert(offset % (order.length + 1), id);
    }
    return order;
  }

  /// What the wheel decided about the current deadline. It stands until the
  /// chore is done, or the winner leaves.
  Spin? decision(List<String> members) => switch (spin) {
    final spin? when spin.dueAt == dueAt && members.contains(spin.winner) =>
      spin,
    _ => null,
  };

  /// Who has taken the current time over from whom. It stands until the chore
  /// is done, or the one who took it leaves.
  Swap? swapped(List<String> members) => switch (swap) {
    final swap?
        when swap.status == SwapStatus.agreed &&
            swap.dueAt == dueAt &&
            members.contains(swap.to) =>
      swap,
    _ => null,
  };

  /// Whether [userId] can still give the current time to somebody else. What
  /// was taken over stays: they have agreed to it.
  bool canGive(String userId, List<String> members, DateTime now) =>
      members.length > 1 &&
      (dueAt?.isAfter(now) ?? false) &&
      swapped(members) == null &&
      turn(members) == userId;

  /// Who does it the [time]-th time from now, 0 being the current one. `null`
  /// when that is up to the wheel. Alone there is nobody to spin it for.
  String? turn(List<String> members, [int time = 0]) {
    final winner = swapped(members)?.to ?? decision(members)?.winner;
    if (time == 0 && winner != null) return winner;
    if (byWheel && members.length > 1) return null;
    if (members.contains(assigneeId)) return assigneeId;
    // The winner goes to the end like anyone who has done it, and the others
    // keep their places.
    return winner == null
        ? order(members)[time % members.length]
        : queueAfter(winner, members)[(time - 1) % members.length];
  }

  /// The queue once [userId] has done it: they go to the end. Whose turn it
  /// was stays first if somebody helped them out.
  ///
  /// Not so after a swap for another chore: they are even, and the queue goes
  /// on as if everybody had done their own.
  List<String> queueAfter(String userId, List<String> members) {
    final last = switch (swapped(members)) {
      Swap(:final from, :final to, inReturn: SwapReturn())
          when to == userId && members.contains(from) =>
        from,
      _ => userId,
    };
    return [...order(members).where((id) => id != last), last];
  }

  /// The deadline after [doneAt], or `null` when it sleeps again.
  DateTime? dueAfter(DateTime doneAt) => switch ((schedule, dueAt)) {
    (final TimedSchedule timed, final due?) => timed.next(
      due: due.toLocal(),
      doneAt: doneAt,
    ),
    _ => null,
  };

  bool isPaused(DateTime now) => pausedUntil?.isAfter(now) ?? false;

  /// This chore with the changes of [myId]. The deadline moves only if the
  /// schedule or the pause did. More points than now are an [offer], unless
  /// they live [alone].
  Chore edited({
    required String title,
    required ChoreIcon icon,
    required int points,
    required Schedule schedule,
    required String? assigneeId,
    required bool byWheel,
    required DateTime? pausedUntil,
    required DateTime now,
    required String myId,
    required bool alone,
  }) {
    final samePoints = points == shownPoints;
    final offers = !samePoints && !alone && points > this.points;
    final moves = schedule != this.schedule || pausedUntil != this.pausedUntil;
    final paused = pausedUntil != null && pausedUntil.isAfter(now);
    return Chore(
      id: id,
      title: title,
      icon: icon,
      points: samePoints || offers ? this.points : points,
      offer: samePoints
          ? offer
          : offers
          ? PointsOffer(points: points, by: myId)
          : null,
      tally: tally,
      schedule: schedule,
      createdBy: createdBy,
      dueAt: moves
          ? switch (schedule) {
              final TimedSchedule timed => timed.first(
                paused ? pausedUntil.toLocal() : now,
              ),
              AsNeeded() => null,
            }
          : dueAt,
      queue: queue,
      offset: offset,
      assigneeId: assigneeId,
      byWheel: byWheel,
      spin: spin,
      swap: swap,
      pausedUntil: pausedUntil,
      lastDone: lastDone,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    icon,
    points,
    schedule,
    createdBy,
    dueAt,
    queue,
    offset,
    assigneeId,
    byWheel,
    spin,
    swap,
    pausedUntil,
    lastDone,
    offer,
    tally,
  ];
}

/// The name of a day in the database: `2026-12-23`.
String dayId(DateTime day) =>
    '${day.year}'
    '-${'${day.month}'.padLeft(2, '0')}'
    '-${'${day.day}'.padLeft(2, '0')}';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/chore.dart';
import '../../domain/entities/schedule.dart';

/// `rooms/{roomId}/chores/{choreId}`.
abstract final class ChoreDto {
  static CollectionReference<Map<String, dynamic>> collection(
    DocumentReference<Map<String, dynamic>> room,
  ) => room.collection('chores');

  /// [alone]: nobody has to agree to the points.
  static Map<String, Object?> create(
    ChoreDraft draft, {
    required bool alone,
    required int offset,
    required String myId,
    required DateTime now,
  }) => {
    'title': draft.title,
    'icon': draft.icon.name,
    'points': alone ? draft.points : 0,
    'offer': alone ? null : _offer(PointsOffer(points: draft.points, by: myId)),
    'schedule': _schedule(draft.schedule),
    'assigneeId': draft.assigneeId,
    'byWheel': draft.byWheel,
    'dueAt': _time(draft.firstDue(now)),
    'pausedUntil': null,
    'queue': const <String>[],
    'offset': offset,
    'lastDone': null,
    'createdBy': myId,
    'createdAt': FieldValue.serverTimestamp(),
  };

  /// What a neighbour can change.
  static Map<String, Object?> edit(Chore chore) => {
    'title': chore.title,
    'icon': chore.icon.name,
    'points': chore.points,
    'offer': _offer(chore.offer),
    'schedule': _schedule(chore.schedule),
    'assigneeId': chore.assigneeId,
    'byWheel': chore.byWheel,
    'dueAt': _time(chore.dueAt),
    'pausedUntil': _time(chore.pausedUntil),
  };

  static Map<String, Object?> complete({
    required String userId,
    required List<String> queue,
    required DateTime? dueAt,
    required Tally tally,
  }) => {
    'dueAt': _time(dueAt),
    'tally': {'day': tally.day, 'count': tally.count},
    'queue': queue,
    'lastDone': {'by': userId, 'at': FieldValue.serverTimestamp()},
  };

  static Map<String, Object?> call(DateTime dueAt) => {'dueAt': _time(dueAt)};

  /// [points] once a neighbour agrees; without them the offer just goes.
  static Map<String, Object?> answerOffer({int? points}) => {
    'points': ?points,
    'offer': null,
  };

  static Map<String, Object?>? _offer(PointsOffer? offer) =>
      offer == null ? null : {'points': offer.points, 'by': offer.by};

  static Map<String, Object?> spin(Spin spin) => {
    'spin': {
      'dueAt': _time(spin.dueAt),
      'among': spin.among,
      'winner': spin.winner,
      'by': spin.by,
      'at': FieldValue.serverTimestamp(),
    },
  };

  static Map<String, Object?> swap(Swap? swap) => {
    'swap': swap == null
        ? null
        : {
            'dueAt': _time(swap.dueAt),
            'from': swap.from,
            'to': swap.to,
            'inReturn': switch (swap.inReturn) {
              null => null,
              final other => {
                'choreId': other.choreId,
                'dueAt': _time(other.dueAt),
              },
            },
            'status': swap.status.name,
          },
  };

  static Map<String, Object?> answerSwap({required bool agree}) => {
    'swap.status': (agree ? SwapStatus.agreed : SwapStatus.refused).name,
  };

  static Swap? _parseSwap(Object? data) => switch (data) {
    final Map<String, Object?> swap => Swap(
      dueAt: _parseTime(swap['dueAt'])!,
      from: swap['from']! as String,
      to: swap['to']! as String,
      inReturn: switch (swap['inReturn']) {
        final Map<String, Object?> other => SwapReturn(
          choreId: other['choreId']! as String,
          dueAt: _parseTime(other['dueAt'])!,
        ),
        _ => null,
      },
      status: SwapStatus.values.byName(swap['status']! as String),
    ),
    // Most chores have none.
    _ => null,
  };

  static Chore parse(String id, Map<String, Object?> data) => Chore(
    id: id,
    title: data['title']! as String,
    icon: ChoreIcon.parse(data['icon']),
    points: data['points']! as int,
    schedule: _parseSchedule(data['schedule']! as Map<String, Object?>),
    createdBy: data['createdBy']! as String,
    dueAt: _parseTime(data['dueAt']),
    queue: (data['queue']! as List<Object?>).cast<String>(),
    offset: data['offset']! as int,
    assigneeId: data['assigneeId'] as String?,
    // Chores from before the wheel have neither.
    byWheel: data['byWheel'] as bool? ?? false,
    spin: switch (data['spin']) {
      final Map<String, Object?> spin => Spin(
        dueAt: _parseTime(spin['dueAt'])!,
        among: (spin['among']! as List<Object?>).cast<String>(),
        winner: spin['winner']! as String,
        by: spin['by']! as String,
      ),
      _ => null,
    },
    swap: _parseSwap(data['swap']),
    pausedUntil: _parseTime(data['pausedUntil']),
    lastDone: switch (data['lastDone']) {
      final Map<String, Object?> done => LastDone(
        by: done['by']! as String,
        at: _parseTime(done['at'])!,
      ),
      _ => null,
    },
    // Chores from before the fair points have neither.
    offer: switch (data['offer']) {
      final Map<String, Object?> offer => PointsOffer(
        points: offer['points']! as int,
        by: offer['by']! as String,
      ),
      _ => null,
    },
    tally: switch (data['tally']) {
      final Map<String, Object?> tally => Tally(
        day: tally['day']! as String,
        count: tally['count']! as int,
      ),
      _ => null,
    },
  );

  static Map<String, Object?> _schedule(Schedule schedule) =>
      switch (schedule) {
        Once(:final deadline) => {'type': 'once', 'deadline': deadline},
        EveryDays(:final days, :final deadline) => {
          'type': 'everyDays',
          'days': days,
          'deadline': deadline,
        },
        Weekdays(:final days, :final deadline) => {
          'type': 'weekdays',
          'days': days,
          'deadline': deadline,
        },
        AsNeeded(:final within) => {'type': 'asNeeded', 'within': within.name},
      };

  static Schedule _parseSchedule(Map<String, Object?> data) =>
      switch (data['type']) {
        'once' => Once(data['deadline']! as int),
        'everyDays' => EveryDays(
          data['days']! as int,
          data['deadline']! as int,
        ),
        'weekdays' => Weekdays(
          (data['days']! as List<Object?>).cast<int>(),
          data['deadline']! as int,
        ),
        'asNeeded' => AsNeeded(
          TimeToDo.values.asNameMap()[data['within']] ?? TimeToDo.day,
        ),
        final type => throw FormatException('Unknown schedule: $type'),
      };

  static Timestamp? _time(DateTime? time) =>
      time == null ? null : Timestamp.fromDate(time);

  static DateTime? _parseTime(Object? time) =>
      (time as Timestamp?)?.toDate().toUtc();
}

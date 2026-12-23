import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/chore.dart';
import '../../domain/entities/done_chore.dart';

/// `rooms/{roomId}/weeks/{monday}`: what was done in one week. The points
/// are its sum, so there is no counter that could disagree with it.
abstract final class WeekDto {
  static CollectionReference<Map<String, dynamic>> collection(
    DocumentReference<Map<String, dynamic>> room,
  ) => room.collection('weeks');

  /// To merge into the document. The key is the same for the same time of
  /// the same chore: the rules don't take it twice. `last` tells them which
  /// entry is new.
  static Map<String, Object?> add(
    Chore chore, {
    required String userId,
    required int points,
  }) {
    final key = '${chore.id}_${chore.dueAt!.millisecondsSinceEpoch}';
    return {
      'last': key,
      'done': {
        key: {
          'choreId': chore.id,
          'title': chore.title,
          'icon': chore.icon.name,
          'points': points,
          'by': userId,
          'at': FieldValue.serverTimestamp(),
        },
      },
    };
  }

  static Map<Object, Object?> object(
    DoneChore entry, {
    required String userId,
    required String text,
  }) => _update(entry, {
    ['objection']: {
      'by': userId,
      'at': FieldValue.serverTimestamp(),
      'text': text,
      'votes': {userId: false},
    },
  });

  static Map<Object, Object?> vote(
    DoneChore entry, {
    required String userId,
    required bool counts,
  }) => _update(entry, {
    ['objection', 'votes', userId]: counts,
  });

  static Map<Object, Object?> redo(DoneChore entry) => _update(entry, {
    ['objection']: FieldValue.delete(),
    ['at']: FieldValue.serverTimestamp(),
  });

  /// Paths, not dots: the ids are not ours. `last` tells the rules which
  /// entry changes.
  static Map<Object, Object?> _update(
    DoneChore entry,
    Map<List<String>, Object?> fields,
  ) => {
    FieldPath(const ['last']): entry.id,
    for (final MapEntry(:key, :value) in fields.entries)
      FieldPath(['done', entry.id, ...key]): value,
  };

  static List<DoneChore> parse(String week, Map<String, Object?>? data) => [
    for (final MapEntry(key: id, :value)
        in (data?['done'] as Map<String, Object?>? ?? const {}).entries)
      if (value case final Map<String, Object?> entry)
        DoneChore(
          id: id,
          week: week,
          title: entry['title']! as String,
          icon: ChoreIcon.parse(entry['icon']),
          points: entry['points']! as int,
          by: entry['by']! as String,
          at: _time(entry['at']),
          objection: switch (entry['objection']) {
            final Map<String, Object?> objection => Objection(
              by: objection['by']! as String,
              at: _time(objection['at']),
              text: objection['text']! as String,
              votes: (objection['votes']! as Map<String, Object?>).cast(),
            ),
            _ => null,
          },
        ),
  ];

  static DateTime _time(Object? time) => (time! as Timestamp).toDate().toUtc();
}

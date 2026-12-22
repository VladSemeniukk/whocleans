import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/chore.dart';
import '../../domain/entities/done_chore.dart';

/// `rooms/{roomId}/weeks/{monday}`: what was done in one week. The points
/// are its sum, so there is no counter that could disagree with it.
abstract final class WeekDto {
  static CollectionReference<Map<String, dynamic>> collection(
    DocumentReference<Map<String, dynamic>> room,
  ) => room.collection('weeks');

  /// `2026-12-21`.
  static String id(DateTime monday) =>
      '${monday.year}'
      '-${'${monday.month}'.padLeft(2, '0')}'
      '-${'${monday.day}'.padLeft(2, '0')}';

  /// To merge into the document. The key is the same for the same time of
  /// the same chore: the rules don't take it twice. `last` tells them which
  /// entry is new.
  static Map<String, Object?> add(Chore chore, {required String userId}) {
    final key = '${chore.id}_${chore.dueAt!.millisecondsSinceEpoch}';
    return {
      'last': key,
      'done': {
        key: {
          'choreId': chore.id,
          'title': chore.title,
          'icon': chore.icon.name,
          'points': chore.points,
          'by': userId,
          'at': FieldValue.serverTimestamp(),
        },
      },
    };
  }

  static List<DoneChore> parse(Map<String, Object?>? data) => [
    for (final entry
        in (data?['done'] as Map<String, Object?>? ?? const {}).values
            .cast<Map<String, Object?>>())
      DoneChore(
        title: entry['title']! as String,
        icon: ChoreIcon.parse(entry['icon']),
        points: entry['points']! as int,
        by: entry['by']! as String,
        at: (entry['at']! as Timestamp).toDate().toUtc(),
      ),
  ];
}

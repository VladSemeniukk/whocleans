import 'dart:math';

import 'package:equatable/equatable.dart';

/// The code a neighbour types to join: 6 letters and digits, shown as
/// `A7K-29Q`. Without the look-alikes 0/O and 1/I/L; the security rules
/// check the same alphabet.
class RoomCode extends Equatable {
  const RoomCode._(this.value);

  factory RoomCode.random(Random random) => RoomCode._(
    String.fromCharCodes([
      for (var i = 0; i < length; i++)
        alphabet.codeUnitAt(random.nextInt(alphabet.length)),
    ]),
  );

  static const alphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  static const length = 6;

  /// Without the dash, as stored.
  final String value;

  /// `null` until the text has the whole code.
  static RoomCode? tryParse(String text) {
    final value = clean(text);
    return value.length == length ? RoomCode._(value) : null;
  }

  /// What of a typed or pasted [text] can be in a code: `a7k-29q ` is
  /// `A7K29Q`. The Ukrainian letters that look Latin count as Latin.
  static String clean(String text) {
    const twins = {
      'А': 'A', 'В': 'B', 'С': 'C', 'Е': 'E', 'Н': 'H', 'К': 'K', //
      'М': 'M', 'Р': 'P', 'Т': 'T', 'Х': 'X', 'У': 'Y',
    };
    final letters = text
        .toUpperCase()
        .split('')
        .map((letter) => twins[letter] ?? letter)
        .where(alphabet.contains)
        .take(length);
    return letters.join();
  }

  @override
  String toString() => '${value.substring(0, 3)}-${value.substring(3)}';

  @override
  List<Object?> get props => [value];
}

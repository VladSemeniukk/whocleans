/// The pigs a new neighbour picks from. The names are stored in Firestore
/// and checked by the security rules: don't rename them.
enum Pig {
  plain,
  bandana,
  cleaner,
  sleepy;

  /// A pig from a newer app version shows as the plain one.
  static Pig parse(Object? name) => values.asNameMap()[name] ?? plain;
}

/// Whether this phone has already seen how the wheel is spun.
abstract interface class WheelLesson {
  bool get learned;

  Future<void> finish();
}

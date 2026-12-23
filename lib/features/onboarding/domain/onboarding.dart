/// Whether this phone has already met the pig.
abstract interface class Onboarding {
  bool get seen;

  Future<void> finish();
}

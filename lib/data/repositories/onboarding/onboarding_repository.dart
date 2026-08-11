/// First-run onboarding completion, persisted on-device only.
abstract class OnboardingRepository {
  /// Whether the user has already finished or skipped onboarding.
  bool get isCompleted;

  Future<void> markCompleted();
}

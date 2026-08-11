import 'package:paga_aqui/data/providers/onboarding/onboarding_local_cache.dart';
import 'package:paga_aqui/data/repositories/onboarding/onboarding_repository.dart';

class OnboardingRepositoryImpl implements OnboardingRepository {
  OnboardingRepositoryImpl(this._localCache);

  final OnboardingLocalCache _localCache;

  @override
  bool get isCompleted => _localCache.isCompleted;

  @override
  Future<void> markCompleted() => _localCache.markCompleted();
}

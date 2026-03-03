import 'package:relax_sounds_app/features/statistics/domain/repositories/statistics_repository.dart';

class EndSleepSessionUseCase {
  final StatisticsRepository _repo;
  EndSleepSessionUseCase(this._repo);

  Future<void> execute(String sessionId) =>
      _repo.endSession(sessionId, DateTime.now());
}
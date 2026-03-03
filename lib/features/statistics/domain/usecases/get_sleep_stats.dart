import 'package:relax_sounds_app/features/statistics/domain/entities/sleep_stats.dart';
import 'package:relax_sounds_app/features/statistics/domain/repositories/statistics_repository.dart';

class GetSleepStatsUseCase {
  final StatisticsRepository _repo;
  GetSleepStatsUseCase(this._repo);
  Future<SleepStats> execute() => _repo.getStats();
}
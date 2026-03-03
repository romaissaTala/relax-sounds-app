import 'package:relax_sounds_app/features/home/domain/entities/sound.dart';
import 'package:relax_sounds_app/features/statistics/domain/entities/sleep_session.dart';
import 'package:relax_sounds_app/features/statistics/domain/repositories/statistics_repository.dart';

class StartSleepSessionUseCase {
  final StatisticsRepository _repo;
  StartSleepSessionUseCase(this._repo);

  Future<void> execute(Sound sound) {
    final session = SleepSession(
      id:            DateTime.now().millisecondsSinceEpoch.toString(),
      startTime:     DateTime.now(),
      soundId:       sound.id,
      soundName:     sound.name,
      soundCategory: sound.category,
    );
    return _repo.startSession(session);
  }
}
// lib/features/statistics/domain/repositories/statistics_repository.dart

import '../entities/sleep_session.dart';
import '../entities/sleep_stats.dart';
import '../../domain/entities/sleep_session.dart';
import '../../../sleep_reflection/domain/entities/sleep_reflection.dart';

abstract class StatisticsRepository {
  Future<List<SleepSession>> getSessions();
  Future<SleepSession?>      getActiveSession();
  Future<void> startSession(SleepSession session);
  Future<void> endSession(String sessionId, DateTime endTime);
  Future<SleepStats> getStats();
  Future<void> saveReflection(SleepReflection reflection);
}
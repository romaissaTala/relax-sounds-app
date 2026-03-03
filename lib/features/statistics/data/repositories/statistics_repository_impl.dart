// lib/features/statistics/data/repositories/statistics_repository_impl.dart

import 'package:relax_sounds_app/features/sleep_reflection/domain/entities/sleep_reflection.dart';
import 'package:relax_sounds_app/features/statistics/data/datasources/statistics_local_datasource.dart';
import 'package:relax_sounds_app/features/statistics/data/models/sleep_session_model.dart';
import 'package:relax_sounds_app/features/statistics/domain/entities/sleep_session.dart';
import 'package:relax_sounds_app/features/statistics/domain/entities/sleep_stats.dart';
import 'package:relax_sounds_app/features/statistics/domain/repositories/statistics_repository.dart';

class StatisticsRepositoryImpl implements StatisticsRepository {
  final StatisticsLocalDatasource local;

  StatisticsRepositoryImpl({required this.local});

  @override
  Future<List<SleepSession>> getSessions() async {
    // local.getAllSessions() returns List<Map<String,dynamic>>
    // Convert each map → SleepSessionModel (which extends SleepSession)
    final rawList = local.getAllSessions();
    return rawList
        .map((map) => SleepSessionModel.fromJson(map) as SleepSession)
        .toList();
  }

  @override
  Future<SleepSession?> getActiveSession() async {
    final raw = local.getActiveSession();
    if (raw == null) return null;
    return SleepSessionModel.fromJson(raw);
  }

  @override
  Future<void> startSession(SleepSession session) async {
    final model = SleepSessionModel(
      id:            session.id,
      startTime:     session.startTime,
      soundId:       session.soundId,
      soundName:     session.soundName,
      soundCategory: session.soundCategory,
    );
    await local.saveSession(model.toJson());
  }

  @override
  Future<void> endSession(String sessionId, DateTime endTime) async {
    final raw = local.getActiveSession();
    if (raw == null) return;

    final active   = SleepSessionModel.fromJson(raw);
    final duration = endTime.difference(active.startTime);

    await local.updateSession(sessionId, {
      'endTime':    endTime.toIso8601String(),
      'durationMs': duration.inMilliseconds,
    });
    await local.clearActiveSession();
  }

  @override
  Future<SleepStats> getStats() async {
    final sessions = await getSessions();
    return _computeStats(sessions);
  }

  @override
  Future<void> saveReflection(SleepReflection reflection) async {
    await local.updateSession(reflection.sessionId, {
      'quality': reflection.qualityRating,
      'mood':    reflection.mood,
      'notes':   reflection.notes,
      'factors': reflection.factors,
    });
  }

  // ── Compute stats ─────────────────────────────────────────────
  SleepStats _computeStats(List<SleepSession> sessions) {
    if (sessions.isEmpty) return const SleepStats();

    final completed = sessions.where((s) => s.isComplete).toList();

    final totalDuration = completed.fold(
      Duration.zero,
      (sum, s) => sum + s.duration,
    );
    final avgMs = completed.isEmpty
        ? 0
        : totalDuration.inMilliseconds ~/ completed.length;

    final usageMap = <String, int>{};
    for (final s in sessions) {
      usageMap[s.soundId] = (usageMap[s.soundId] ?? 0) + 1;
    }
    final topEntry = usageMap.entries.isEmpty
        ? null
        : usageMap.entries.reduce((a, b) => a.value > b.value ? a : b);

    final withQuality = sessions.where((s) => s.quality != null).toList();
    final avgQuality = withQuality.isEmpty
        ? 0.0
        : withQuality.map((s) => s.quality!).reduce((a, b) => a + b) /
            withQuality.length;

    final weeklyData = <int, double>{};
    final now = DateTime.now();
    for (var i = 0; i < 7; i++) {
      final day = now.subtract(Duration(days: 6 - i));
      final daySessions = completed.where((s) =>
          s.startTime.year  == day.year  &&
          s.startTime.month == day.month &&
          s.startTime.day   == day.day);
      weeklyData[i] = daySessions.fold(
        0.0,
        (sum, s) => sum + s.duration.inMinutes / 60.0,
      );
    }

    return SleepStats(
      totalSessions:        sessions.length,
      totalSleepTime:       totalDuration,
      averageSleepDuration: Duration(milliseconds: avgMs),
      averageQuality:       avgQuality,
      currentStreak:        _computeStreak(sessions),
      recentSessions:       sessions.take(10).toList(),
      soundUsageCount:      usageMap,
      weeklyData:           weeklyData,
      mostUsedSoundId:      topEntry?.key ?? '',
      mostUsedSoundName:    sessions
          .firstWhere(
            (s) => s.soundId == (topEntry?.key ?? ''),
            orElse: () => sessions.first,
          )
          .soundName,
    );
  }

  int _computeStreak(List<SleepSession> sessions) {
    if (sessions.isEmpty) return 0;

    final sorted = sessions.toList()
      ..sort((a, b) => b.startTime.compareTo(a.startTime));

    int       streak   = 0;
    DateTime? lastDate;

    for (final s in sorted) {
      final date = DateTime(
          s.startTime.year, s.startTime.month, s.startTime.day);
      if (lastDate == null) {
        lastDate = date;
        streak   = 1;
      } else if (lastDate.difference(date).inDays == 1) {
        lastDate = date;
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }
}
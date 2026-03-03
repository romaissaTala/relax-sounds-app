// lib/features/statistics/domain/entities/sleep_stats.dart

import 'package:equatable/equatable.dart';
import 'sleep_session.dart';

class SleepStats extends Equatable {
  final int totalSessions;
  final Duration totalSleepTime;
  final Duration averageSleepDuration;
  final double averageQuality;
  final int currentStreak;
  final int longestStreak;
  final List<SleepSession> recentSessions;
  final Map<String, int> soundUsageCount;    // soundId → count
  final Map<int, double> weeklyData;          // weekday(0=Mon) → hours
  final String mostUsedSoundId;
  final String mostUsedSoundName;

  const SleepStats({
    this.totalSessions = 0,
    this.totalSleepTime = Duration.zero,
    this.averageSleepDuration = Duration.zero,
    this.averageQuality = 0.0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.recentSessions = const [],
    this.soundUsageCount = const {},
    this.weeklyData = const {},
    this.mostUsedSoundId = '',
    this.mostUsedSoundName = '',
  });

  @override
  List<Object?> get props => [
    totalSessions, totalSleepTime, averageSleepDuration,
    averageQuality, currentStreak, longestStreak,
    recentSessions, soundUsageCount, weeklyData,
    mostUsedSoundId, mostUsedSoundName,
  ];
}
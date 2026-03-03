import 'package:equatable/equatable.dart';

abstract class StatsState extends Equatable {
  const StatsState();
  @override
  List<Object?> get props => [];
}

class StatsInitial  extends StatsState {}
class StatsLoading  extends StatsState {}

class StatsLoaded extends StatsState {
  final int    totalSessions;
  final double averageHours;
  final int    currentStreak;
  final double averageQuality;
  final Map<int, double> weeklyData;   // 0=Mon … 6=Sun → hours
  final String mostUsedSoundName;

  const StatsLoaded({
    required this.totalSessions,
    required this.averageHours,
    required this.currentStreak,
    required this.averageQuality,
    required this.weeklyData,
    required this.mostUsedSoundName,
  });

  @override
  List<Object?> get props => [
    totalSessions, averageHours, currentStreak,
    averageQuality, weeklyData, mostUsedSoundName,
  ];
}

class StatsError extends StatsState {
  final String message;
  const StatsError(this.message);
  @override
  List<Object?> get props => [message];
}
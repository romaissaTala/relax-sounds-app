import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'stats_event.dart';
import 'stats_state.dart';

// NOTE: This bloc reads sleep sessions stored locally in Hive.
// Sessions are saved by PlayerBloc when sleep starts/ends.
class StatsBloc extends Bloc<StatsEvent, StatsState> {
  final Box _sessionsBox;

  StatsBloc({required Box sessionsBox})
      : _sessionsBox = sessionsBox,
        super(StatsInitial()) {
    on<LoadStatsEvent>(_onLoad);
    on<RefreshStatsEvent>(_onLoad);
  }

  Future<void> _onLoad(StatsEvent event, Emitter<StatsState> emit) async {
    emit(StatsLoading());
    try {
      // Read all sessions saved as JSON maps
      final rawSessions = _sessionsBox.values.toList();

      if (rawSessions.isEmpty) {
        emit(const StatsLoaded(
          totalSessions:    0,
          averageHours:     0,
          currentStreak:    0,
          averageQuality:   0,
          weeklyData:       {},
          mostUsedSoundName: '—',
        ));
        return;
      }

      // Parse sessions
      final sessions = rawSessions
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();

      // Total sessions
      final total = sessions.length;

      // Average sleep hours
      final totalMs = sessions.fold<int>(
        0, (sum, s) => sum + (s['durationMs'] as int? ?? 0),
      );
      final avgHours = totalMs / total / 3600000;

      // Average quality (1–5)
      final withQ = sessions.where((s) => s['quality'] != null).toList();
      final avgQ = withQ.isEmpty
          ? 0.0
          : withQ.fold<double>(0, (sum, s) => sum + (s['quality'] as int)) /
              withQ.length;

      // Weekly data (last 7 days)
      final now = DateTime.now();
      final weeklyData = <int, double>{};
      for (var i = 0; i < 7; i++) {
        final day = now.subtract(Duration(days: 6 - i));
        final daySessions = sessions.where((s) {
          final start = DateTime.tryParse(s['startTime'] ?? '');
          if (start == null) return false;
          return start.year == day.year &&
              start.month == day.month &&
              start.day == day.day;
        });
        final hoursThisDay = daySessions.fold<double>(
          0, (sum, s) => sum + (s['durationMs'] as int? ?? 0) / 3600000,
        );
        weeklyData[i] = hoursThisDay;
      }

      // Most used sound
      final usageMap = <String, int>{};
      for (final s in sessions) {
        final name = s['soundName'] as String? ?? '';
        usageMap[name] = (usageMap[name] ?? 0) + 1;
      }
      final topSound = usageMap.isEmpty
          ? '—'
          : usageMap.entries.reduce((a, b) => a.value > b.value ? a : b).key;

      // Streak (consecutive days)
      final sortedDates = sessions
          .map((s) {
            final dt = DateTime.tryParse(s['startTime'] ?? '');
            return dt != null
                ? DateTime(dt.year, dt.month, dt.day)
                : null;
          })
          .whereType<DateTime>()
          .toSet()
          .toList()
        ..sort((a, b) => b.compareTo(a));

      var streak = 0;
      if (sortedDates.isNotEmpty) {
        streak = 1;
        for (var i = 1; i < sortedDates.length; i++) {
          if (sortedDates[i - 1].difference(sortedDates[i]).inDays == 1) {
            streak++;
          } else {
            break;
          }
        }
      }

      emit(StatsLoaded(
        totalSessions:     total,
        averageHours:      avgHours,
        currentStreak:     streak,
        averageQuality:    avgQ,
        weeklyData:        weeklyData,
        mostUsedSoundName: topSound,
      ));
    } catch (e) {
      emit(StatsError(e.toString()));
    }
  }
}
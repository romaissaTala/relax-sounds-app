import 'package:equatable/equatable.dart';

abstract class StatsEvent extends Equatable {
  const StatsEvent();
  @override
  List<Object?> get props => [];
}

class LoadStatsEvent extends StatsEvent {
  const LoadStatsEvent();
}

class RefreshStatsEvent extends StatsEvent {
  const RefreshStatsEvent();
}
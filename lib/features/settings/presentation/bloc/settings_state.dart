import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

abstract class SettingsState extends Equatable {
  const SettingsState();
  @override
  List<Object?> get props => [];
}

class SettingsInitial extends SettingsState {}
class SettingsLoading extends SettingsState {}
class SettingsError extends SettingsState {
  final String message;
  const SettingsError(this.message);
  @override
  List<Object?> get props => [message];
}

class SettingsLoaded extends SettingsState {
  final double volume;
  final bool autoStopEnabled;
  final Duration autoStopDuration;
  final bool notificationsEnabled;
  final bool recordingEnabled;
  final TimeOfDay? alarmTime;
  final List<int> repeatDays;

  const SettingsLoaded({
    required this.volume,
    required this.autoStopEnabled,
    required this.autoStopDuration,
    required this.notificationsEnabled,
    required this.recordingEnabled,
    this.alarmTime,
    this.repeatDays = const [],
  });

  SettingsLoaded copyWith({
    double? volume,
    bool? autoStopEnabled,
    Duration? autoStopDuration,
    bool? notificationsEnabled,
    bool? recordingEnabled,
    TimeOfDay? alarmTime,
    List<int>? repeatDays,
  }) {
    return SettingsLoaded(
      volume: volume ?? this.volume,
      autoStopEnabled: autoStopEnabled ?? this.autoStopEnabled,
      autoStopDuration: autoStopDuration ?? this.autoStopDuration,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      recordingEnabled: recordingEnabled ?? this.recordingEnabled,
      alarmTime: alarmTime ?? this.alarmTime,
      repeatDays: repeatDays ?? this.repeatDays,
    );
  }

  @override
  List<Object?> get props => [
    volume, autoStopEnabled, autoStopDuration,
    notificationsEnabled, recordingEnabled, alarmTime, repeatDays,
  ];
}
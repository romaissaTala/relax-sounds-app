// lib/features/settings/domain/entities/user_settings.dart

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class UserSettings extends Equatable {
  final double defaultVolume;
  final bool autoStopEnabled;
  final Duration autoStopDuration;
  final bool notificationsEnabled;
  final String preferredCategory;
  final bool hasSeenOnboarding;
  final bool recordingEnabled;
  final String alarmSoundId;
  final TimeOfDay? alarmTime;
  final List<int> repeatDays;   // 0=Mon … 6=Sun

  const UserSettings({
    this.defaultVolume = 0.7,
    this.autoStopEnabled = false,
    this.autoStopDuration = const Duration(minutes: 30),
    this.notificationsEnabled = true,
    this.preferredCategory = 'all',
    this.hasSeenOnboarding = false,
    this.recordingEnabled = false,
    this.alarmSoundId = '',
    this.alarmTime,
    this.repeatDays = const [],
  });

  UserSettings copyWith({
    double? defaultVolume,
    bool? autoStopEnabled,
    Duration? autoStopDuration,
    bool? notificationsEnabled,
    String? preferredCategory,
    bool? hasSeenOnboarding,
    bool? recordingEnabled,
    String? alarmSoundId,
    TimeOfDay? alarmTime,
    List<int>? repeatDays,
  }) {
    return UserSettings(
      defaultVolume: defaultVolume ?? this.defaultVolume,
      autoStopEnabled: autoStopEnabled ?? this.autoStopEnabled,
      autoStopDuration: autoStopDuration ?? this.autoStopDuration,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      preferredCategory: preferredCategory ?? this.preferredCategory,
      hasSeenOnboarding: hasSeenOnboarding ?? this.hasSeenOnboarding,
      recordingEnabled: recordingEnabled ?? this.recordingEnabled,
      alarmSoundId: alarmSoundId ?? this.alarmSoundId,
      alarmTime: alarmTime ?? this.alarmTime,
      repeatDays: repeatDays ?? this.repeatDays,
    );
  }

  @override
  List<Object?> get props => [
    defaultVolume, autoStopEnabled, autoStopDuration,
    notificationsEnabled, preferredCategory,
    hasSeenOnboarding, recordingEnabled,
    alarmSoundId, alarmTime, repeatDays,
  ];
}
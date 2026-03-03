// lib/features/settings/data/models/user_settings_model.dart

import 'package:flutter/material.dart';
import '../../domain/entities/user_settings.dart';

class UserSettingsModel extends UserSettings {
  const UserSettingsModel({
    super.defaultVolume,
    super.autoStopEnabled,
    super.autoStopDuration,
    super.notificationsEnabled,
    super.preferredCategory,
    super.hasSeenOnboarding,
    super.recordingEnabled,
    super.alarmSoundId,
    super.alarmTime,
    super.repeatDays,
  });

  factory UserSettingsModel.fromJson(Map<String, dynamic> json) {
    TimeOfDay? alarmTime;
    if (json['alarmHour'] != null && json['alarmMinute'] != null) {
      alarmTime = TimeOfDay(
        hour:   json['alarmHour']   as int,
        minute: json['alarmMinute'] as int,
      );
    }

    return UserSettingsModel(
      defaultVolume:      (json['defaultVolume']      as num?)?.toDouble() ?? 0.7,
      autoStopEnabled:     json['autoStopEnabled']     as bool?  ?? false,
      autoStopDuration:    Duration(minutes: json['autoStopMinutes'] as int? ?? 30),
      notificationsEnabled:json['notificationsEnabled']as bool?  ?? true,
      preferredCategory:   json['preferredCategory']  as String? ?? 'all',
      hasSeenOnboarding:   json['hasSeenOnboarding']  as bool?  ?? false,
      recordingEnabled:    json['recordingEnabled']   as bool?  ?? false,
      alarmSoundId:        json['alarmSoundId']       as String? ?? '',
      alarmTime:           alarmTime,
      repeatDays:          List<int>.from(json['repeatDays'] ?? []),
    );
  }

  Map<String, dynamic> toJson() => {
    'defaultVolume':       defaultVolume,
    'autoStopEnabled':     autoStopEnabled,
    'autoStopMinutes':     autoStopDuration.inMinutes,
    'notificationsEnabled':notificationsEnabled,
    'preferredCategory':   preferredCategory,
    'hasSeenOnboarding':   hasSeenOnboarding,
    'recordingEnabled':    recordingEnabled,
    'alarmSoundId':        alarmSoundId,
    'alarmHour':           alarmTime?.hour,
    'alarmMinute':         alarmTime?.minute,
    'repeatDays':          repeatDays,
  };

  // Convenience: create default settings
  factory UserSettingsModel.defaults() => const UserSettingsModel();
}
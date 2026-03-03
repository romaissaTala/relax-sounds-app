// lib/features/settings/data/repositories/settings_repository_impl.dart

import 'package:hive/hive.dart';
import 'package:relax_sounds_app/features/settings/data/models/user_settings_model.dart';
import 'package:relax_sounds_app/features/settings/domain/entities/user_settings.dart';
import 'package:relax_sounds_app/features/settings/domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final Box _box;     // Hive box

  SettingsRepositoryImpl(this._box);

  @override
  Future<UserSettings> getSettings() async {
    final json = _box.get('user_settings');
    if (json == null) return UserSettingsModel.defaults();
    return UserSettingsModel.fromJson(
        Map<String, dynamic>.from(json as Map));
  }

  @override
  Future<void> saveSettings(UserSettings settings) async {
    final model = UserSettingsModel(
      defaultVolume:       settings.defaultVolume,
      autoStopEnabled:     settings.autoStopEnabled,
      autoStopDuration:    settings.autoStopDuration,
      notificationsEnabled:settings.notificationsEnabled,
      preferredCategory:   settings.preferredCategory,
      hasSeenOnboarding:   settings.hasSeenOnboarding,
      recordingEnabled:    settings.recordingEnabled,
      alarmSoundId:        settings.alarmSoundId,
      alarmTime:           settings.alarmTime,
      repeatDays:          settings.repeatDays,
    );
    await _box.put('user_settings', model.toJson());
  }
}
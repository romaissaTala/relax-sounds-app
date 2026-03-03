// lib/features/settings/domain/repositories/settings_repository.dart

import 'package:relax_sounds_app/features/settings/domain/entities/user_settings.dart';

abstract class SettingsRepository {
  Future<UserSettings> getSettings();
  Future<void> saveSettings(UserSettings settings);
}
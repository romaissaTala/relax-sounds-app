import 'package:relax_sounds_app/features/settings/domain/entities/user_settings.dart';
import 'package:relax_sounds_app/features/settings/domain/repositories/settings_repository.dart';

class SaveSettingsUseCase {
  final SettingsRepository _repo;
  SaveSettingsUseCase(this._repo);
  Future<void> execute(UserSettings settings) => _repo.saveSettings(settings);
}
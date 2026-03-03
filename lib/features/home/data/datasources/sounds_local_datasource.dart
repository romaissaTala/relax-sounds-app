// lib/features/home/data/datasources/sounds_local_datasource.dart

import 'package:hive/hive.dart';
import '../models/sound_model.dart';

abstract class SoundsLocalDatasource {
  Future<List<SoundModel>> getCachedSounds();
  Future<void> cacheSounds(List<SoundModel> sounds);
}

class SoundsLocalDatasourceImpl implements SoundsLocalDatasource {
  final Box _box;

  SoundsLocalDatasourceImpl({required Box box}) : _box = box;

  @override
  Future<List<SoundModel>> getCachedSounds() async {
    final raw = _box.get('sounds_list');
    if (raw == null) return [];
    final list = raw as List;
    return list
        .map((e) => SoundModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  @override
  Future<void> cacheSounds(List<SoundModel> sounds) async {
    await _box.put('sounds_list', sounds.map((s) => s.toJson()).toList());
  }
}
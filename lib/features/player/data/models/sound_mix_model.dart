// lib/features/player/data/models/sound_mix_model.dart

import '../../domain/entities/sound_mix.dart';
import '../../../home/data/models/sound_model.dart';

class SoundMixModel extends SoundMix {
  const SoundMixModel({
    required super.id,
    required super.name,
    required super.tracks,
    required super.createdAt,
    super.isSaved,
  });

  factory SoundMixModel.fromJson(Map<String, dynamic> json) {
    final tracksList = json['tracks'] as List<dynamic>;
    return SoundMixModel(
      id:        json['id']        as String,
      name:      json['name']      as String,
      isSaved:   json['isSaved']   as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt']),
      tracks: tracksList.map((t) {
        final map = t as Map<String, dynamic>;
        return MixTrack(
          sound:  SoundModel.fromJson(map['sound'] as Map<String, dynamic>),
          volume: (map['volume'] as num).toDouble(),
        );
      }).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id':        id,
    'name':      name,
    'isSaved':   isSaved,
    'createdAt': createdAt.toIso8601String(),
    'tracks': tracks.map((t) => {
      'sound':  (t.sound as SoundModel).toJson(),
      'volume': t.volume,
    }).toList(),
  };
}
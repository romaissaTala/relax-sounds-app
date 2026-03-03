// lib/features/player/domain/entities/sound_mix.dart

import 'package:equatable/equatable.dart';
import 'package:relax_sounds_app/features/home/domain/entities/sound.dart';

class SoundMix extends Equatable {
  final String id;
  final String name;           // e.g. 'Rainy Campfire'
  final List<MixTrack> tracks;
  final DateTime createdAt;
  final bool isSaved;

  const SoundMix({
    required this.id,
    required this.name,
    required this.tracks,
    required this.createdAt,
    this.isSaved = false,
  });

  @override
  List<Object?> get props => [id, name, tracks, createdAt, isSaved];
}

class MixTrack extends Equatable {
  final Sound sound;
  final double volume;   // 0.0 – 1.0 per-track volume

  const MixTrack({required this.sound, required this.volume});

  MixTrack copyWith({Sound? sound, double? volume}) =>
      MixTrack(sound: sound ?? this.sound, volume: volume ?? this.volume);

  @override
  List<Object?> get props => [sound, volume];
}
import 'package:equatable/equatable.dart';
import '../../../home/domain/entities/sound.dart';

abstract class PlayerEvent extends Equatable {
  const PlayerEvent();
  @override
  List<Object?> get props => [];
}

class PlaySoundEvent   extends PlayerEvent {
  final Sound sound;
  const PlaySoundEvent(this.sound);
  @override List<Object?> get props => [sound];
}

class PauseSoundEvent  extends PlayerEvent {}
class ResumeSoundEvent extends PlayerEvent {}
class StopSoundEvent   extends PlayerEvent {}

class SetVolumeEvent extends PlayerEvent {
  final double volume;
  const SetVolumeEvent(this.volume);
  @override List<Object?> get props => [volume];
}

class SetTimerEvent extends PlayerEvent {
  final Duration duration;
  const SetTimerEvent(this.duration);
  @override List<Object?> get props => [duration];
}
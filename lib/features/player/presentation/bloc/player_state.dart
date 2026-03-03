import 'package:equatable/equatable.dart';
import '../../../home/domain/entities/sound.dart';

enum PlayerStatus { idle, loading, playing, paused, stopped, error }

class PlayerState extends Equatable {
  final PlayerStatus status;
  final Sound?       currentSound;
  final double       volume;
  final String?      error;
  final Duration?    timerDuration;

  const PlayerState({
    this.status       = PlayerStatus.idle,
    this.currentSound,
    this.volume       = 0.7,
    this.error,
    this.timerDuration,
  });

  bool get isPlaying => status == PlayerStatus.playing;
  bool get isPaused  => status == PlayerStatus.paused;

  PlayerState copyWith({
    PlayerStatus? status,
    Sound?        currentSound,
    double?       volume,
    String?       error,
    Duration?     timerDuration,
  }) {
    return PlayerState(
      status:        status        ?? this.status,
      currentSound:  currentSound  ?? this.currentSound,
      volume:        volume        ?? this.volume,
      error:         error         ?? this.error,
      timerDuration: timerDuration ?? this.timerDuration,
    );
  }

  @override
  List<Object?> get props =>
      [status, currentSound, volume, error, timerDuration];
}
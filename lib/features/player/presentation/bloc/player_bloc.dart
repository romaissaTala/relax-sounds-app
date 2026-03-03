import 'package:audioplayers/audioplayers.dart' hide PlayerState;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'player_event.dart';
import 'player_state.dart';

class PlayerBloc extends Bloc<PlayerEvent, PlayerState> {
  final AudioPlayer _player = AudioPlayer();

  PlayerBloc() : super(const PlayerState()) {
    on<PlaySoundEvent>(_onPlay);
    on<PauseSoundEvent>(_onPause);
    on<ResumeSoundEvent>(_onResume);
    on<StopSoundEvent>(_onStop);
    on<SetVolumeEvent>(_onVolume);
  }

  Future<void> _onPlay(PlaySoundEvent event, Emitter<PlayerState> emit) async {
    emit(state.copyWith(status: PlayerStatus.loading));
    try {
      await _player.stop();
      await _player.setVolume(state.volume);
      await _player.play(UrlSource(event.sound.audioUrl));
      await _player.setReleaseMode(ReleaseMode.loop);

      // Save sleep session start to Hive
      _saveSessionStart(event.sound);

      emit(state.copyWith(
        status:       PlayerStatus.playing,
        currentSound: event.sound,
      ));
    } catch (e) {
      emit(state.copyWith(
          status: PlayerStatus.error, error: e.toString()));
    }
  }

  Future<void> _onPause(PauseSoundEvent event, Emitter<PlayerState> emit) async {
    await _player.pause();
    _saveSessionEnd(); // Record sleep end
    emit(state.copyWith(status: PlayerStatus.paused));
  }

  Future<void> _onResume(ResumeSoundEvent event, Emitter<PlayerState> emit) async {
    await _player.resume();
    emit(state.copyWith(status: PlayerStatus.playing));
  }

  Future<void> _onStop(StopSoundEvent event, Emitter<PlayerState> emit) async {
    await _player.stop();
    _saveSessionEnd();
    emit(const PlayerState()); // reset to idle
  }

  Future<void> _onVolume(SetVolumeEvent event, Emitter<PlayerState> emit) async {
    await _player.setVolume(event.volume);
    emit(state.copyWith(volume: event.volume));
  }

  // ── Hive session helpers ──────────────────────────────────────
  void _saveSessionStart(sound) {
    try {
      final box = Hive.box('sleep_sessions');
      final id  = DateTime.now().millisecondsSinceEpoch.toString();
      box.put('__active__', {
        'id':            id,
        'startTime':     DateTime.now().toIso8601String(),
        'soundId':       sound.id,
        'soundName':     sound.name,
        'soundCategory': sound.category,
      });
    } catch (_) {}
  }

  void _saveSessionEnd() {
    try {
      final box    = Hive.box('sleep_sessions');
      final active = box.get('__active__');
      if (active == null) return;
      final session = Map<String, dynamic>.from(active as Map);
      final start   = DateTime.parse(session['startTime'] as String);
      final end     = DateTime.now();
      session['endTime']    = end.toIso8601String();
      session['durationMs'] = end.difference(start).inMilliseconds;
      box.put(session['id'], session);
      box.delete('__active__');
    } catch (_) {}
  }

  @override
  Future<void> close() {
    _player.dispose();
    return super.close();
  }
}
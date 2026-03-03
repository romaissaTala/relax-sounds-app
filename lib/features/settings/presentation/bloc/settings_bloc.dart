import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:flutter/material.dart';
import 'settings_event.dart';
import 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final Box _box;  // Hive box — passed from DI

  SettingsBloc({required Box box})
      : _box = box,
        super(SettingsInitial()) {
    on<LoadSettingsEvent>(_onLoad);
    on<UpdateVolumeEvent>(_onUpdateVolume);
    on<ToggleAutoStopEvent>(_onToggleAutoStop);
    on<SetAutoStopDurationEvent>(_onSetDuration);
    on<SetAlarmTimeEvent>(_onSetAlarm);
    on<ToggleNotificationsEvent>(_onToggleNotifications);
    on<ToggleRecordingEvent>(_onToggleRecording);
  }

  Future<void> _onLoad(LoadSettingsEvent event, Emitter<SettingsState> emit) async {
    emit(SettingsLoading());
    try {
      final alarmH = _box.get('alarmHour') as int?;
      final alarmM = _box.get('alarmMinute') as int?;
      final alarmTime = (alarmH != null && alarmM != null)
          ? TimeOfDay(hour: alarmH, minute: alarmM)
          : null;

      emit(SettingsLoaded(
        volume:              (_box.get('volume',              defaultValue: 0.7)   as num).toDouble(),
        autoStopEnabled:      _box.get('autoStopEnabled',     defaultValue: false) as bool,
        autoStopDuration:     Duration(minutes: _box.get('autoStopMinutes', defaultValue: 30) as int),
        notificationsEnabled: _box.get('notifications',       defaultValue: true)  as bool,
        recordingEnabled:     _box.get('recording',           defaultValue: false) as bool,
        alarmTime:            alarmTime,
        repeatDays:           List<int>.from(_box.get('repeatDays', defaultValue: []) as List),
      ));
    } catch (e) {
      emit(SettingsError(e.toString()));
    }
  }

  Future<void> _onUpdateVolume(UpdateVolumeEvent event, Emitter<SettingsState> emit) async {
    await _box.put('volume', event.volume);
    if (state is SettingsLoaded) {
      emit((state as SettingsLoaded).copyWith(volume: event.volume));
    }
  }

  Future<void> _onToggleAutoStop(ToggleAutoStopEvent event, Emitter<SettingsState> emit) async {
    await _box.put('autoStopEnabled', event.enabled);
    if (state is SettingsLoaded) {
      emit((state as SettingsLoaded).copyWith(autoStopEnabled: event.enabled));
    }
  }

  Future<void> _onSetDuration(SetAutoStopDurationEvent event, Emitter<SettingsState> emit) async {
    await _box.put('autoStopMinutes', event.duration.inMinutes);
    if (state is SettingsLoaded) {
      emit((state as SettingsLoaded).copyWith(autoStopDuration: event.duration));
    }
  }

  Future<void> _onSetAlarm(SetAlarmTimeEvent event, Emitter<SettingsState> emit) async {
    await _box.put('alarmHour',   event.time.hour);
    await _box.put('alarmMinute', event.time.minute);
    if (state is SettingsLoaded) {
      emit((state as SettingsLoaded).copyWith(alarmTime: event.time));
    }
  }

  Future<void> _onToggleNotifications(ToggleNotificationsEvent event, Emitter<SettingsState> emit) async {
    await _box.put('notifications', event.enabled);
    if (state is SettingsLoaded) {
      emit((state as SettingsLoaded).copyWith(notificationsEnabled: event.enabled));
    }
  }

  Future<void> _onToggleRecording(ToggleRecordingEvent event, Emitter<SettingsState> emit) async {
    await _box.put('recording', event.enabled);
    if (state is SettingsLoaded) {
      emit((state as SettingsLoaded).copyWith(recordingEnabled: event.enabled));
    }
  }
}
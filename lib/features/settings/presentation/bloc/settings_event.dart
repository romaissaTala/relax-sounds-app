import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();
  @override
  List<Object?> get props => [];
}

class LoadSettingsEvent extends SettingsEvent {
  const LoadSettingsEvent();
}

class UpdateVolumeEvent extends SettingsEvent {
  final double volume;
  const UpdateVolumeEvent(this.volume);
  @override
  List<Object?> get props => [volume];
}

class ToggleAutoStopEvent extends SettingsEvent {
  final bool enabled;
  const ToggleAutoStopEvent(this.enabled);
  @override
  List<Object?> get props => [enabled];
}

class SetAutoStopDurationEvent extends SettingsEvent {
  final Duration duration;
  const SetAutoStopDurationEvent(this.duration);
  @override
  List<Object?> get props => [duration];
}

class SetAlarmTimeEvent extends SettingsEvent {
  final TimeOfDay time;
  const SetAlarmTimeEvent(this.time);
  @override
  List<Object?> get props => [time];
}

class ToggleNotificationsEvent extends SettingsEvent {
  final bool enabled;
  const ToggleNotificationsEvent(this.enabled);
  @override
  List<Object?> get props => [enabled];
}

class ToggleRecordingEvent extends SettingsEvent {
  final bool enabled;
  const ToggleRecordingEvent(this.enabled);
  @override
  List<Object?> get props => [enabled];
}
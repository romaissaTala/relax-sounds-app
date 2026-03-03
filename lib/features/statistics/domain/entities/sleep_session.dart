// lib/features/statistics/domain/entities/sleep_session.dart

import 'package:equatable/equatable.dart';

class SleepSession extends Equatable {
  final String id;
  final DateTime startTime;
  final DateTime? endTime;
  final Duration duration;
  final String soundId;
  final String soundName;
  final String soundCategory;
  final int? quality;           // 1–5 stars (from sleep reflection)
  final String? notes;
  final bool wasInterrupted;

  const SleepSession({
    required this.id,
    required this.startTime,
    required this.soundId,
    required this.soundName,
    required this.soundCategory,
    this.endTime,
    this.duration = Duration.zero,
    this.quality,
    this.notes,
    this.wasInterrupted = false,
  });

  bool get isComplete => endTime != null;

  @override
  List<Object?> get props => [
    id, startTime, endTime, duration,
    soundId, soundName, soundCategory,
    quality, notes, wasInterrupted,
  ];
}
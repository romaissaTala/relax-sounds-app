// lib/features/sleep_reflection/domain/entities/sleep_reflection.dart

import 'package:equatable/equatable.dart';

class SleepReflection extends Equatable {
  final String id;
  final String sessionId;
  final DateTime createdAt;
  final int qualityRating;        // 1–5
  final String mood;              // 'great' | 'good' | 'okay' | 'poor' | 'terrible'
  final String? notes;
  final Duration? actualSleepDuration;
  final int? awakenings;
  final List<String> factors;     // ['stressed', 'noisy', 'comfortable', ...]

  const SleepReflection({
    required this.id,
    required this.sessionId,
    required this.createdAt,
    required this.qualityRating,
    required this.mood,
    this.notes,
    this.actualSleepDuration,
    this.awakenings,
    this.factors = const [],
  });

  @override
  List<Object?> get props => [
    id, sessionId, createdAt, qualityRating,
    mood, notes, actualSleepDuration, awakenings, factors,
  ];
}
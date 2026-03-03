import 'package:equatable/equatable.dart';

abstract class SleepReflectionEvent extends Equatable {
  const SleepReflectionEvent();
  @override
  List<Object?> get props => [];
}

class SubmitReflectionEvent extends SleepReflectionEvent {
  final int    qualityRating; // 1–5
  final String mood;          // 'great' | 'good' | 'okay' | 'poor' | 'terrible'
  final String? notes;
  final List<String> factors;

  const SubmitReflectionEvent({
    required this.qualityRating,
    required this.mood,
    this.notes,
    this.factors = const [],
  });

  @override
  List<Object?> get props => [qualityRating, mood, notes, factors];
}
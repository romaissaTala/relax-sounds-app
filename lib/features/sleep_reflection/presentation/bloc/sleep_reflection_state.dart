import 'package:equatable/equatable.dart';

abstract class SleepReflectionState extends Equatable {
  const SleepReflectionState();
  @override
  List<Object?> get props => [];
}

class SleepReflectionInitial  extends SleepReflectionState {}
class SleepReflectionLoading  extends SleepReflectionState {}
class SleepReflectionSubmitted extends SleepReflectionState {}
class SleepReflectionError extends SleepReflectionState {
  final String message;
  const SleepReflectionError(this.message);
  @override
  List<Object?> get props => [message];
}
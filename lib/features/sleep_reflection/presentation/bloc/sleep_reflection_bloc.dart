import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'sleep_reflection_event.dart';
import 'sleep_reflection_state.dart';

class SleepReflectionBloc
    extends Bloc<SleepReflectionEvent, SleepReflectionState> {
  final Box _sessionsBox;

  SleepReflectionBloc({required Box sessionsBox})
      : _sessionsBox = sessionsBox,
        super(SleepReflectionInitial()) {
    on<SubmitReflectionEvent>(_onSubmit);
  }

  Future<void> _onSubmit(
    SubmitReflectionEvent event,
    Emitter<SleepReflectionState> emit,
  ) async {
    emit(SleepReflectionLoading());
    try {
      // Find the most recent session and update its quality
      final keys   = _sessionsBox.keys.toList();
      if (keys.isEmpty) {
        emit(SleepReflectionSubmitted());
        return;
      }
      final lastKey = keys.last;
      final raw     = _sessionsBox.get(lastKey);
      if (raw != null) {
        final session = Map<String, dynamic>.from(raw as Map);
        session['quality'] = event.qualityRating;
        session['mood']    = event.mood;
        session['notes']   = event.notes;
        session['factors'] = event.factors;
        await _sessionsBox.put(lastKey, session);
      }
      emit(SleepReflectionSubmitted());
    } catch (e) {
      emit(SleepReflectionError(e.toString()));
    }
  }
}
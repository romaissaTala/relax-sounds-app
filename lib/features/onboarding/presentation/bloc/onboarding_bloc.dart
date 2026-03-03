import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'onboarding_event.dart';
import 'onboarding_state.dart';

class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  OnboardingBloc() : super(OnboardingInitial()) {
    on<CompleteOnboardingEvent>(_onComplete);
  }

  Future<void> _onComplete(
    CompleteOnboardingEvent event,
    Emitter<OnboardingState> emit,
  ) async {
    // Save to Hive so splash knows to skip onboarding next time
    final box = Hive.box('settings');
    await box.put('hasSeenOnboarding', true);
    emit(OnboardingComplete());
  }
}
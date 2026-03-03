import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'splash_event.dart';
import 'splash_state.dart';

class SplashBloc extends Bloc<SplashEvent, SplashState> {
  SplashBloc() : super(SplashInitial()) {
    on<CheckInitialRouteEvent>(_onCheck);
  }

  Future<void> _onCheck(
    CheckInitialRouteEvent event,
    Emitter<SplashState> emit,
  ) async {
    // Small delay for the splash animation to show
    await Future.delayed(const Duration(milliseconds: 500));

    // Read Hive settings box to check onboarding status
    final box = Hive.box('settings');
    final hasSeenOnboarding = box.get('hasSeenOnboarding', defaultValue: false) as bool;

    if (hasSeenOnboarding) {
      emit(NavigateToHome());
    } else {
      emit(NavigateToOnboarding());
    }
  }
}
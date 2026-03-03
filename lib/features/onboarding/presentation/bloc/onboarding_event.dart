import 'package:equatable/equatable.dart';

abstract class OnboardingEvent extends Equatable {
  const OnboardingEvent();
  @override
  List<Object?> get props => [];
}

// User pressed "Get Started" on the last onboarding page
class CompleteOnboardingEvent extends OnboardingEvent {
  const CompleteOnboardingEvent();
}
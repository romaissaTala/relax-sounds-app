import 'package:equatable/equatable.dart';

abstract class SplashState extends Equatable {
  const SplashState();
  @override
  List<Object?> get props => [];
}

class SplashInitial extends SplashState {}

// → go to /onboarding
class NavigateToOnboarding extends SplashState {}

// → go to /home (already seen onboarding)
class NavigateToHome extends SplashState {}
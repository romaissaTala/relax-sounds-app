import 'package:equatable/equatable.dart';

abstract class SplashEvent extends Equatable {
  const SplashEvent();
  @override
  List<Object?> get props => [];
}

// Fired once when splash screen appears
class CheckInitialRouteEvent extends SplashEvent {
  const CheckInitialRouteEvent();
}
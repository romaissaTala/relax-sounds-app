import 'package:equatable/equatable.dart';
import '../../domain/entities/sound.dart';

abstract class HomeState extends Equatable {
  const HomeState();
  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {}
class HomeLoading  extends HomeState {}

class HomeLoaded extends HomeState {
  final List<Sound> sounds;
  final List<Sound> featured;
  final List<Sound> allSounds;   // full list before filtering
  final String      selectedCategory;

  const HomeLoaded({
    required this.sounds,
    required this.featured,
    required this.allSounds,
    this.selectedCategory = 'all',
  });

  HomeLoaded copyWith({
    List<Sound>? sounds,
    List<Sound>? featured,
    List<Sound>? allSounds,
    String?      selectedCategory,
  }) {
    return HomeLoaded(
      sounds:           sounds           ?? this.sounds,
      featured:         featured         ?? this.featured,
      allSounds:        allSounds        ?? this.allSounds,
      selectedCategory: selectedCategory ?? this.selectedCategory,
    );
  }

  @override
  List<Object?> get props => [sounds, featured, allSounds, selectedCategory];
}

class HomeError extends HomeState {
  final String message;
  const HomeError(this.message);
  @override
  List<Object?> get props => [message];
}
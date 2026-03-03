import 'package:equatable/equatable.dart';

abstract class HomeEvent extends Equatable {
  const HomeEvent();
  @override
  List<Object?> get props => [];
}

class LoadSoundsEvent    extends HomeEvent { const LoadSoundsEvent(); }
class RefreshSoundsEvent extends HomeEvent { const RefreshSoundsEvent(); }

class FilterByCategoryEvent extends HomeEvent {
  final String category;
  const FilterByCategoryEvent(this.category);
  @override
  List<Object?> get props => [category];
}

class SearchSoundsEvent extends HomeEvent {
  final String query;
  const SearchSoundsEvent(this.query);
  @override
  List<Object?> get props => [query];
}
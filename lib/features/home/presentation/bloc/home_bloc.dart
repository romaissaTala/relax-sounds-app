import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_sounds.dart';
import '../../domain/usecases/get_featured_sounds.dart';
import '../../domain/usecases/search_sounds.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final GetSoundsUseCase        getSounds;
  final GetFeaturedSoundsUseCase getFeatured;
  final SearchSoundsUseCase     searchSounds;

  HomeBloc({
    required this.getSounds,
    required this.getFeatured,
    required this.searchSounds,
  }) : super(HomeInitial()) {
    on<LoadSoundsEvent>(_onLoad);
    on<RefreshSoundsEvent>(_onLoad);
    on<FilterByCategoryEvent>(_onFilter);
    on<SearchSoundsEvent>(_onSearch);
  }

  Future<void> _onLoad(HomeEvent event, Emitter<HomeState> emit) async {
    emit(HomeLoading());
    try {
      // Both calls run in parallel for speed
      final results = await Future.wait([
        getSounds.execute(),
        getFeatured.execute(),
      ]);
      final all      = results[0];
      final featured = results[1];

      emit(HomeLoaded(
        sounds:    all,
        allSounds: all,
        featured:  featured,
      ));
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }

  void _onFilter(FilterByCategoryEvent event, Emitter<HomeState> emit) {
    if (state is! HomeLoaded) return;
    final s = state as HomeLoaded;

    final filtered = event.category == 'all'
        ? s.allSounds
        : s.allSounds.where((x) => x.category == event.category).toList();

    emit(s.copyWith(
      sounds:           filtered,
      selectedCategory: event.category,
    ));
  }

  Future<void> _onSearch(SearchSoundsEvent event, Emitter<HomeState> emit) async {
    if (state is! HomeLoaded) return;
    final s = state as HomeLoaded;
    if (event.query.isEmpty) {
      emit(s.copyWith(sounds: s.allSounds));
      return;
    }
    try {
      final results = await searchSounds.execute(event.query);
      emit(s.copyWith(sounds: results));
    } catch (_) {
      // On search failure, filter locally
      final q = event.query.toLowerCase();
      final local = s.allSounds
          .where((x) => x.name.toLowerCase().contains(q))
          .toList();
      emit(s.copyWith(sounds: local));
    }
  }
}
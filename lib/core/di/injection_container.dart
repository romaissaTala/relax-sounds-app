// lib/core/di/injection_container.dart

import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../network/freesound_api.dart';
import '../../features/home/data/datasources/sounds_local_datasource.dart';
import '../../features/home/data/repositories/sounds_repository_impl.dart';
import '../../features/home/domain/repositories/sounds_repository.dart';
import '../../features/home/domain/usecases/get_sounds.dart';
import '../../features/home/domain/usecases/get_featured_sounds.dart';
import '../../features/home/domain/usecases/search_sounds.dart';
import '../../features/home/presentation/bloc/home_bloc.dart';
import '../../features/player/presentation/bloc/player_bloc.dart';
import '../../features/statistics/data/datasources/statistics_local_datasource.dart';
import '../../features/statistics/data/repositories/statistics_repository_impl.dart';
import '../../features/statistics/domain/repositories/statistics_repository.dart';
import '../../features/statistics/presentation/bloc/stats_bloc.dart';
import '../../features/settings/presentation/bloc/settings_bloc.dart';
import '../../features/splash/presentation/bloc/splash_bloc.dart';
import '../../features/onboarding/presentation/bloc/onboarding_bloc.dart';
import '../../features/sleep_reflection/presentation/bloc/sleep_reflection_bloc.dart';

final sl = GetIt.instance;

Future<void> setupDependencies() async {

  // ────────────────────────────────────────────────────────────
  // EXTERNAL / THIRD-PARTY
  // ────────────────────────────────────────────────────────────
  sl.registerLazySingleton<FreesoundApi>(() => FreesoundApi());

  // ────────────────────────────────────────────────────────────
  // DATA SOURCES
  // SoundsRemoteDatasource is GONE — repo uses FreesoundApi directly
  // ────────────────────────────────────────────────────────────
  sl.registerLazySingleton<SoundsLocalDatasource>(
    () => SoundsLocalDatasourceImpl(box: Hive.box('sounds_cache')),
  );

  sl.registerLazySingleton<StatisticsLocalDatasource>(
    () => StatisticsLocalDatasourceImpl(
      sessionsBox: Hive.box('sleep_sessions'),
    ),
  );

  // ────────────────────────────────────────────────────────────
  // REPOSITORIES
  // ────────────────────────────────────────────────────────────

  // SoundsRepositoryImpl now takes FreesoundApi + local (no remote)
  sl.registerLazySingleton<SoundsRepository>(
    () => SoundsRepositoryImpl(
      api:   sl<FreesoundApi>(),
      local: sl<SoundsLocalDatasource>(),
    ),
  );

  // StatisticsRepositoryImpl takes only local
  sl.registerLazySingleton<StatisticsRepository>(
    () => StatisticsRepositoryImpl(
      local: sl<StatisticsLocalDatasource>(),
    ),
  );

  // ────────────────────────────────────────────────────────────
  // USE CASES
  // ────────────────────────────────────────────────────────────
  sl.registerLazySingleton(() => GetSoundsUseCase(sl()));
  sl.registerLazySingleton(() => GetFeaturedSoundsUseCase(sl()));
  sl.registerLazySingleton(() => SearchSoundsUseCase(sl()));

  // ────────────────────────────────────────────────────────────
  // BLoCs — factory: fresh instance every time a page opens
  // ────────────────────────────────────────────────────────────
  sl.registerFactory(
    () => HomeBloc(
      getSounds:    sl<GetSoundsUseCase>(),
      getFeatured:  sl<GetFeaturedSoundsUseCase>(),
      searchSounds: sl<SearchSoundsUseCase>(),
    ),
  );

  sl.registerFactory(() => SplashBloc());
  sl.registerFactory(() => OnboardingBloc());

  sl.registerFactory(
    () => StatsBloc(sessionsBox: Hive.box('sleep_sessions')),
  );

  sl.registerFactory(
    () => SettingsBloc(box: Hive.box('settings')),
  );

  sl.registerFactory(
    () => SleepReflectionBloc(sessionsBox: Hive.box('sleep_sessions')),
  );

  // ────────────────────────────────────────────────RE────────────
  // BLoCs — singleton: lives for the entire app lifetime
  // PlayerBloc must be singleton so audio keeps playing while
  // the user navigates between pages
  // ────────────────────────────────────────────────────────────
  sl.registerLazySingleton(() => PlayerBloc());
}
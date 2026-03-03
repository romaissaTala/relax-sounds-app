// lib/core/router/app_router.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:relax_sounds_app/core/di/injection_container.dart';
import 'package:relax_sounds_app/core/widgets/main_shell.dart';
import 'package:relax_sounds_app/features/home/domain/entities/sound.dart';
import 'package:relax_sounds_app/features/home/presentation/bloc/home_bloc.dart';
import 'package:relax_sounds_app/features/home/presentation/bloc/home_event.dart';
import 'package:relax_sounds_app/features/home/presentation/pages/home_page.dart';
import 'package:relax_sounds_app/features/onboarding/presentation/bloc/onboarding_bloc.dart';
import 'package:relax_sounds_app/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:relax_sounds_app/features/player/presentation/bloc/player_bloc.dart';
import 'package:relax_sounds_app/features/player/presentation/pages/player_page.dart';
import 'package:relax_sounds_app/features/settings/presentation/pages/settings_page.dart';
import 'package:relax_sounds_app/features/sleep_reflection/presentation/pages/sleep_reflection_page.dart';
import 'package:relax_sounds_app/features/splash/presentation/bloc/splash_bloc.dart';
import 'package:relax_sounds_app/features/splash/presentation/pages/splash_page.dart';
import 'package:relax_sounds_app/features/statistics/presentation/bloc/stats_bloc.dart';
import 'package:relax_sounds_app/features/statistics/presentation/bloc/stats_event.dart';
import 'package:relax_sounds_app/features/statistics/presentation/pages/statistics_page.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/splash',
    routes: [
      // ── Splash ──────────────────────────────────────────────
      GoRoute(
        path: '/splash',
        builder: (ctx, state) => BlocProvider(
          create: (_) => sl<SplashBloc>(),
          child: const SplashPage(),
        ),
      ),

      // ── Onboarding ──────────────────────────────────────────
      GoRoute(
        path: '/onboarding',
        builder: (ctx, state) => BlocProvider(
          create: (_) => sl<OnboardingBloc>(),
          child: const OnboardingPage(),
        ),
      ),

      // ── Main shell (Home / Statistics / Settings tabs) ───────
      ShellRoute(
        builder: (ctx, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (ctx, state) => BlocProvider(
              create: (_) =>
                  sl<HomeBloc>()..add(const LoadSoundsEvent()),
              child: const HomePage(),
            ),
          ),
          GoRoute(
            path: '/statistics',
            builder: (ctx, state) => BlocProvider(
              create: (_) =>
                  sl<StatsBloc>()..add(const LoadStatsEvent()),
              child: const StatisticsPage(),
            ),
          ),
          GoRoute(
            path: '/settings',
            // SettingsPage creates its own BlocProvider internally
            builder: (ctx, state) => const SettingsPage(),
          ),
        ],
      ),

      // ── Player — slide-up transition ─────────────────────────
      GoRoute(
        path: '/player/:soundId',
        // NOTE: always pass the Sound object via `extra`:
        //   context.push('/player/${sound.id}', extra: sound)
        pageBuilder: (ctx, state) {
          final sound = state.extra as Sound;
          return CustomTransitionPage(
            key:   state.pageKey,
            child: BlocProvider.value(
              // Reuse the singleton PlayerBloc — don't create a new one
              value: sl<PlayerBloc>(),
              child: PlayerPage(sound: sound),
            ),
            transitionsBuilder:
                (ctx, animation, secondaryAnimation, child) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 1),
                  end:   Offset.zero,
                ).animate(CurvedAnimation(
                  parent: animation,
                  curve:  Curves.easeOut,
                )),
                child: child,
              );
            },
          );
        },
      ),

      // ── Sleep Reflection ─────────────────────────────────────
      GoRoute(
        path: '/sleep-reflection',
        builder: (ctx, state) => const SleepReflectionPage(),
      ),
    ],
  );
}
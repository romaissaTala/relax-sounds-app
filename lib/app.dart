// lib/app.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:relax_sounds_app/core/themes/app_theme.dart';
import 'package:relax_sounds_app/features/player/presentation/bloc/player_bloc.dart';
import 'package:relax_sounds_app/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:relax_sounds_app/features/settings/presentation/bloc/settings_event.dart';
import 'core/di/injection_container.dart';
import 'core/router/app_router.dart';

class RelaxSoundsApp extends StatelessWidget {
  const RelaxSoundsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      // Global BLoCs available everywhere
      providers: [
        BlocProvider(create: (_) => sl<PlayerBloc>()),
        BlocProvider(create: (_) => sl<SettingsBloc>()..add(LoadSettingsEvent())),
      ],
      child: MaterialApp.router(
        title: 'Relax Sounds',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        routerConfig: AppRouter.router,
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:relax_sounds_app/core/constants/app_colors.dart';
import 'package:relax_sounds_app/core/widgets/animated_background.dart';
import 'package:relax_sounds_app/core/widgets/glass_container.dart';
import 'package:relax_sounds_app/features/home/domain/entities/sound.dart';
import 'package:relax_sounds_app/features/player/presentation/bloc/player_bloc.dart';
import 'package:relax_sounds_app/features/player/presentation/bloc/player_event.dart';
import 'package:relax_sounds_app/features/player/presentation/bloc/player_state.dart';

class PlayerPage extends StatelessWidget {
  final Sound sound;
  const PlayerPage({super.key, required this.sound});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlayerBloc, PlayerState>(
      builder: (context, state) {
        // Get color palette based on sound category, with fallback colors
        final palette = AppColors.soundPalettes[sound.category] ??
            [AppColors.background, AppColors.surfaceDark];

        return Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              // ── LAYER 1: Video Background ─────────────────────────
              VideoBackground(soundCategory: sound.category),

              // ── LAYER 2: Gradient Overlay ─────────────────────────
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      palette.last.withOpacity(0.7),
                      palette.last,
                    ],
                    stops: const [0.3, 0.7, 1.0],
                  ),
                ),
              ),

              // ── LAYER 3: UI Content (FIXED VERSION) ───────────────
              SafeArea(
                child: Column(
                  children: [
                    // ── Back Button (Fixed at top) ─────────────────
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          GlassContainer(
                            padding: const EdgeInsets.all(8),
                            borderRadius: BorderRadius.circular(50),
                            child: IconButton(
                              icon: const Icon(Icons.arrow_back_ios_new,
                                  color: Colors.white, size: 20),
                              onPressed: () => context.pop(),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // ── Scrollable Content Area ────────────────────
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Column(
                          children: [
                            // ── Sound Info Section ────────────────
                            const SizedBox(height: 20), // Some top spacing

                            Text(
                              sound.name,
                              style: GoogleFonts.outfit(
                                fontSize: 32,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),

                            const SizedBox(height: 8),

                            Text(
                              sound.description,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.outfit(
                                color: AppColors.textSecondary,
                                fontSize: 14,
                              ),
                            ),

                            // Add extra padding at bottom of scrollable content
                            const SizedBox(height: 30),
                          ],
                        ),
                      ),
                    ),

                    // ── Fixed Bottom Controls ──────────────────────
                    Container(
                      padding: const EdgeInsets.fromLTRB(32, 16, 32, 24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            palette.last.withOpacity(0.5),
                            palette.last,
                          ],
                          stops: const [0.0, 0.5, 1.0],
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // ── Volume Control ────────────────────
                          GlassContainer(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            child: Row(
                              children: [
                                const Icon(Icons.volume_down,
                                    color: AppColors.textSecondary, size: 20),
                                Expanded(
                                  child: SliderTheme(
                                    data: SliderThemeData(
                                      activeTrackColor: AppColors.primary,
                                      inactiveTrackColor: AppColors.glassBorder,
                                      thumbColor: Colors.white,
                                      overlayColor:
                                          AppColors.primary.withOpacity(0.2),
                                      trackHeight: 4,
                                    ),
                                    child: Slider(
                                      value: state.volume,
                                      onChanged: (v) => context
                                          .read<PlayerBloc>()
                                          .add(SetVolumeEvent(v)),
                                    ),
                                  ),
                                ),
                                const Icon(Icons.volume_up,
                                    color: AppColors.textSecondary, size: 20),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),

                          // ── Playback Controls ─────────────────
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Timer/ Sleep button
                              GlassContainer(
                                padding: const EdgeInsets.all(14),
                                borderRadius: BorderRadius.circular(50),
                                child: const Icon(Icons.timer_outlined,
                                    color: Colors.white, size: 24),
                              ),

                              const SizedBox(width: 24),

                              // Main Play/Pause button with animation
                              GestureDetector(
                                onTap: () {
                                  if (state.isPlaying) {
                                    context
                                        .read<PlayerBloc>()
                                        .add(PauseSoundEvent());
                                  } else {
                                    context
                                        .read<PlayerBloc>()
                                        .add(PlaySoundEvent(sound));
                                  }
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: const LinearGradient(
                                      colors: [
                                        AppColors.primary,
                                        AppColors.primaryLight
                                      ],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            AppColors.primary.withOpacity(0.5),
                                        blurRadius: state.isPlaying ? 30 : 10,
                                        spreadRadius: state.isPlaying ? 5 : 0,
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    state.isPlaying
                                        ? Icons.pause
                                        : Icons.play_arrow,
                                    color: Colors.white,
                                    size: 40,
                                  ),
                                ),
                              ),

                              const SizedBox(width: 24),

                              // Settings/Tune button
                              GlassContainer(
                                padding: const EdgeInsets.all(14),
                                borderRadius: BorderRadius.circular(50),
                                child: const Icon(Icons.tune,
                                    color: Colors.white, size: 24),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

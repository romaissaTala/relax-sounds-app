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
        final palette = AppColors.soundPalettes[sound.category] ??
            [AppColors.background, AppColors.surfaceDark];

        return Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              // ── Layer 1: Video (or gradient fallback) ─────────
              VideoBackground(soundCategory: sound.category), // ← FIXED

              // ── Layer 2: Dark gradient overlay on top of video ─
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end:   Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      palette.last.withOpacity(0.7),
                      palette.last,
                    ],
                    stops: const [0.3, 0.7, 1.0],
                  ),
                ),
              ),

              // ── Layer 3: All UI content ────────────────────────
              SafeArea(
                child: Column(
                  children: [
                    // Back button
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          GlassContainer(
                            padding:      const EdgeInsets.all(8),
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

                    const Spacer(),

                    // Sound name + description
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Column(
                        children: [
                          Text(
                            sound.name,
                            style: GoogleFonts.outfit(
                              fontSize: 32,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            sound.description,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.outfit(
                                color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 48),

                    // Volume slider
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: GlassContainer(
                        child: Row(
                          children: [
                            const Icon(Icons.volume_down,
                                color: AppColors.textSecondary, size: 20),
                            Expanded(
                              child: SliderTheme(
                                data: SliderThemeData(
                                  activeTrackColor:   AppColors.primary,
                                  inactiveTrackColor: AppColors.glassBorder,
                                  thumbColor:         Colors.white,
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
                    ),

                    const SizedBox(height: 24),

                    // Play / pause controls
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GlassContainer(
                          padding:      const EdgeInsets.all(14),
                          borderRadius: BorderRadius.circular(50),
                          child: const Icon(Icons.timer_outlined,
                              color: Colors.white, size: 24),
                        ),

                        const SizedBox(width: 24),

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
                            width:  80,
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
                                  color: AppColors.primary.withOpacity(0.5),
                                  blurRadius:   state.isPlaying ? 30 : 10,
                                  spreadRadius: state.isPlaying ? 5  : 0,
                                ),
                              ],
                            ),
                            child: Icon(
                              state.isPlaying
                                  ? Icons.pause
                                  : Icons.play_arrow,
                              color: Colors.white,
                              size:  40,
                            ),
                          ),
                        ),

                        const SizedBox(width: 24),

                        GlassContainer(
                          padding:      const EdgeInsets.all(14),
                          borderRadius: BorderRadius.circular(50),
                          child: const Icon(Icons.tune,
                              color: Colors.white, size: 24),
                        ),
                      ],
                    ),

                    const SizedBox(height: 48),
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
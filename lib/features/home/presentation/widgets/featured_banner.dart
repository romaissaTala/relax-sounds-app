import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:relax_sounds_app/features/player/presentation/bloc/player_state.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../domain/entities/sound.dart';
import '../../../player/presentation/bloc/player_bloc.dart';

class FeaturedBanner extends StatelessWidget {
  final Sound sound;

  const FeaturedBanner({super.key, required this.sound});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GestureDetector(
        onTap: () => context.push('/player/${sound.id}', extra: sound),
        child: Container(
          height: 160,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: AppColors.soundPalettes[sound.category] ??
                  [AppColors.primary, AppColors.surfaceDark],
            ),
            boxShadow: [
              BoxShadow(
                color: (AppColors.soundPalettes[sound.category]?.first ??
                        AppColors.primary)
                    .withOpacity(0.4),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Background emoji (large, faded)
              Positioned(
                right: 24,
                top: 0,
                bottom: 0,
                child: Center(
                  child: Text(
                    sound.emoji,
                    style: const TextStyle(fontSize: 100),
                  ).animate(onPlay: (c) => c.repeat())
                      .shimmer(duration: 3.seconds, color: Colors.white24),
                ),
              ),

              // Content
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // "FEATURED" badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'FEATURED',
                        style: GoogleFonts.outfit(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      sound.name,
                      style: GoogleFonts.outfit(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      sound.description.isEmpty
                          ? 'Tap to play'
                          : sound.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        color: Colors.white70,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Play button row
                    BlocBuilder<PlayerBloc, PlayerState>(
                      buildWhen: (p, c) =>
                          p.currentSound?.id != c.currentSound?.id ||
                          p.isPlaying != c.isPlaying,
                      builder: (context, playerState) {
                        final isPlaying = playerState.isPlaying &&
                            playerState.currentSound?.id == sound.id;
                        return GlassContainer(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          borderRadius: BorderRadius.circular(20),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isPlaying ? Icons.pause : Icons.play_arrow,
                                color: Colors.white,
                                size: 18,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                isPlaying ? 'Playing' : 'Play now',
                                style: GoogleFonts.outfit(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.2);
  }
}
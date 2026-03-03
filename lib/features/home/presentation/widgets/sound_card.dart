import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/sound.dart';
import '../../../player/presentation/bloc/player_bloc.dart';
import '../../../player/presentation/bloc/player_event.dart';
import '../../../player/presentation/bloc/player_state.dart';

class SoundCard extends StatelessWidget {
  final Sound sound;

  const SoundCard({super.key, required this.sound});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlayerBloc, PlayerState>(
      // Only rebuild this card when the playing sound changes
      buildWhen: (prev, curr) =>
          prev.currentSound?.id != curr.currentSound?.id ||
          prev.isPlaying != curr.isPlaying,
      builder: (context, playerState) {
        final isThisPlaying =
            playerState.isPlaying &&
            playerState.currentSound?.id == sound.id;

        return GestureDetector(
          // Short tap → play/pause directly
          onTap: () {
            if (isThisPlaying) {
              context.read<PlayerBloc>().add(PauseSoundEvent());
            } else {
              context.read<PlayerBloc>().add(PlaySoundEvent(sound));
            }
          },
          // Long press → open full player page
          onLongPress: () {
            context.push('/player/${sound.id}', extra: sound);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: isThisPlaying
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors:
                          AppColors.soundPalettes[sound.category] ??
                          [AppColors.primary, AppColors.surfaceDark],
                    )
                  : null,
              color: isThisPlaying ? null : AppColors.surface,
              border: Border.all(
                color: isThisPlaying
                    ? AppColors.primary
                    : AppColors.glassBorder,
                width: isThisPlaying ? 1.5 : 1,
              ),
              boxShadow: isThisPlaying
                  ? [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.35),
                        blurRadius: 18,
                        spreadRadius: 2,
                        offset: const Offset(0, 4),
                      )
                    ]
                  : null,
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Emoji icon ───────────────────────────
                  Text(sound.emoji,
                      style: const TextStyle(fontSize: 36)),

                  const Spacer(),

                  // ── Sound name ───────────────────────────
                  Text(
                    sound.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.outfit(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 6),

                  // ── Bottom row: duration + wave indicator ─
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        sound.duration,
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      if (isThisPlaying)
                        const _WaveIndicator()
                      else
                        Icon(
                          Icons.play_circle_outline,
                          color: AppColors.textMuted,
                          size: 18,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ── Animated sound wave shown when this card is playing ───────
class _WaveIndicator extends StatefulWidget {
  const _WaveIndicator();

  @override
  State<_WaveIndicator> createState() => _WaveIndicatorState();
}

class _WaveIndicatorState extends State<_WaveIndicator>
    with TickerProviderStateMixin {
  late final List<AnimationController> _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(3, (i) {
      return AnimationController(
        vsync: this,
        duration: Duration(milliseconds: 400 + i * 120),
      )..repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(3, (i) {
        return AnimatedBuilder(
          animation: _controllers[i],
          builder: (_, __) => Container(
            margin: const EdgeInsets.symmetric(horizontal: 1.5),
            width:  3,
            height: 6 + _controllers[i].value * 10,
            decoration: BoxDecoration(
              color: AppColors.secondary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }
}
// lib/features/sleep_reflection/presentation/pages/sleep_reflection_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../../core/di/injection_container.dart';
import '../bloc/sleep_reflection_bloc.dart';
import '../bloc/sleep_reflection_event.dart';
import '../bloc/sleep_reflection_state.dart';

class SleepReflectionPage extends StatelessWidget {
  const SleepReflectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SleepReflectionBloc>(),
      child: const _SleepReflectionView(),
    );
  }
}

class _SleepReflectionView extends StatefulWidget {
  const _SleepReflectionView();

  @override
  State<_SleepReflectionView> createState() => _SleepReflectionViewState();
}

class _SleepReflectionViewState extends State<_SleepReflectionView> {
  int           _quality   = 3;
  String        _mood      = 'good';
  final List<String> _selectedFactors = [];
  final TextEditingController _notesCtrl = TextEditingController();

  static const List<_MoodOption> _moods = [
    _MoodOption('terrible', '😞', 'Terrible'),
    _MoodOption('poor',     '😕', 'Poor'),
    _MoodOption('okay',     '😐', 'Okay'),
    _MoodOption('good',     '🙂', 'Good'),
    _MoodOption('great',    '😄', 'Great'),
  ];

  static const List<String> _factors = [
    '😤 Stressed',
    '🔊 Noisy',
    '🌡️ Too hot',
    '❄️ Too cold',
    '😌 Comfortable',
    '💭 Overthinking',
    '📱 Screen time',
    '☕ Caffeine',
    '🏃 Exercised',
  ];

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SleepReflectionBloc, SleepReflectionState>(
      listener: (context, state) {
        if (state is SleepReflectionSubmitted) {
          context.go('/home');
        }
        if (state is SleepReflectionError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: AppColors.mainGradient),
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                // ── Header ────────────────────────────────
                Text(
                  'How did you sleep? 🌙',
                  style: GoogleFonts.outfit(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.2),

                const SizedBox(height: 6),
                Text(
                  'Your feedback helps improve your sleep over time.',
                  style: GoogleFonts.outfit(
                      fontSize: 14, color: AppColors.textSecondary),
                ).animate().fadeIn(delay: 100.ms),

                const SizedBox(height: 28),

                // ── Quality stars ─────────────────────────
                GlassContainer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sleep Quality',
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(5, (i) {
                          final star = i + 1;
                          return GestureDetector(
                            onTap: () => setState(() => _quality = star),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              child: Icon(
                                star <= _quality
                                    ? Icons.star_rounded
                                    : Icons.star_outline_rounded,
                                color: star <= _quality
                                    ? AppColors.accent
                                    : AppColors.textMuted,
                                size: 40,
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 4),
                      Center(
                        child: Text(
                          _qualityLabel(_quality),
                          style: GoogleFonts.outfit(
                            color: AppColors.accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 200.ms),

                const SizedBox(height: 16),

                // ── Mood selector ─────────────────────────
                GlassContainer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'How do you feel?',
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: _moods.map((m) {
                          final isSelected = _mood == m.id;
                          return GestureDetector(
                            onTap: () => setState(() => _mood = m.id),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primary.withOpacity(0.3)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primary
                                      : Colors.transparent,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Text(m.emoji,
                                      style:
                                          const TextStyle(fontSize: 28)),
                                  const SizedBox(height: 4),
                                  Text(
                                    m.label,
                                    style: GoogleFonts.outfit(
                                      fontSize: 11,
                                      color: isSelected
                                          ? Colors.white
                                          : AppColors.textMuted,
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 300.ms),

                const SizedBox(height: 16),

                // ── Factors ───────────────────────────────
                GlassContainer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'What affected your sleep?',
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _factors.map((f) {
                          final isOn = _selectedFactors.contains(f);
                          return GestureDetector(
                            onTap: () => setState(() {
                              isOn
                                  ? _selectedFactors.remove(f)
                                  : _selectedFactors.add(f);
                            }),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 7),
                              decoration: BoxDecoration(
                                color: isOn
                                    ? AppColors.primary
                                    : AppColors.glass,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isOn
                                      ? AppColors.primary
                                      : AppColors.glassBorder,
                                ),
                              ),
                              child: Text(
                                f,
                                style: GoogleFonts.outfit(
                                  fontSize: 13,
                                  color: isOn
                                      ? Colors.white
                                      : AppColors.textSecondary,
                                  fontWeight: isOn
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 400.ms),

                const SizedBox(height: 16),

                // ── Notes ─────────────────────────────────
                GlassContainer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Notes (optional)',
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _notesCtrl,
                        maxLines:   3,
                        style: GoogleFonts.outfit(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Anything else about your sleep...',
                          hintStyle: GoogleFonts.outfit(
                              color: AppColors.textMuted),
                          border: InputBorder.none,
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 500.ms),

                const SizedBox(height: 28),

                // ── Submit ────────────────────────────────
                BlocBuilder<SleepReflectionBloc, SleepReflectionState>(
                  builder: (context, state) {
                    final isLoading = state is SleepReflectionLoading;
                    return ElevatedButton(
                      onPressed: isLoading
                          ? null
                          : () => context
                              .read<SleepReflectionBloc>()
                              .add(SubmitReflectionEvent(
                                qualityRating: _quality,
                                mood:          _mood,
                                notes: _notesCtrl.text.trim().isEmpty
                                    ? null
                                    : _notesCtrl.text.trim(),
                                factors: _selectedFactors,
                              )),
                      child: isLoading
                          ? const SizedBox(
                              width:  20,
                              height: 20,
                              child:  CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white),
                            )
                          : const Text('Save Reflection'),
                    ).animate().fadeIn(delay: 600.ms);
                  },
                ),

                const SizedBox(height: 12),

                // Skip button
                TextButton(
                  onPressed: () => context.go('/home'),
                  child: Text(
                    'Skip for now',
                    style: GoogleFonts.outfit(
                        color: AppColors.textMuted, fontSize: 14),
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _qualityLabel(int q) {
    const labels = ['', 'Very Poor', 'Poor', 'Average', 'Good', 'Excellent'];
    return labels[q];
  }
}

class _MoodOption {
  final String id;
  final String emoji;
  final String label;
  const _MoodOption(this.id, this.emoji, this.label);
}
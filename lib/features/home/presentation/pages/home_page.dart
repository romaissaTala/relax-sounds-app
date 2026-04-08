import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:relax_sounds_app/features/home/presentation/widgets/sound_card.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../player/presentation/bloc/player_bloc.dart';
import '../bloc/home_bloc.dart';
import '../bloc/home_event.dart';
import '../bloc/home_state.dart';
import '../widgets/featured_banner.dart';
import '../widgets/category_chips.dart';
import '../widgets/shimmer_grid.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<HomeBloc>()..add(const LoadSoundsEvent()),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        // Watch player to change background color
        final currentSound =
            context.select((PlayerBloc b) => b.state.currentSound);
        final palette = AppColors.soundPalettes[currentSound?.category] ??
            [AppColors.background, AppColors.surfaceDark];

        return AnimatedContainer(
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: palette,
            ),
          ),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: SafeArea(
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  // ── Header ────────────────────────────────
                  SliverToBoxAdapter(child: _buildHeader(context)),
                  const SliverToBoxAdapter(child: SizedBox(height: 24)),

                  // ── Featured Banner ───────────────────────
                  if (state is HomeLoaded && state.featured.isNotEmpty)
                    SliverToBoxAdapter(
                      child: FeaturedBanner(sound: state.featured.first),
                    ),
                  const SliverToBoxAdapter(child: SizedBox(height: 24)),

                  // ── Category Chips ────────────────────────
                  const SliverToBoxAdapter(child: CategoryChips()),
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),

                  // ── Sound Grid ────────────────────────────
                  if (state is HomeLoading)
                    const ShimmerGrid()
                  else if (state is HomeLoaded)
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverGrid(
                        delegate: SliverChildBuilderDelegate(
                          (ctx, i) => SoundCard(
                            sound: state.sounds[i],
                          ).animate(delay: (i * 50).ms).fadeIn()
                           .slideY(begin: 0.3, curve: Curves.easeOut),
                          childCount: state.sounds.length,
                        ),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.9,
                        ),
                      ),
                    )
                  else if (state is HomeError)
                    SliverToBoxAdapter(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            children: [
                              const Text('😕', style: TextStyle(fontSize: 48)),
                              const SizedBox(height: 16),
                              Text(
                                state.message,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.outfit(
                                    color: AppColors.textSecondary),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () => context
                                    .read<HomeBloc>()
                                    .add(const RefreshSoundsEvent()),
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                  const SliverToBoxAdapter(child: SizedBox(height: 100)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _greeting(),
                style: GoogleFonts.outfit(
                    fontSize: 14, color: AppColors.textSecondary),
              ),
              Text(
                'Ready to relax?',
                style: GoogleFonts.outfit(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),

          // Circular profile image
          GlassContainer(
            padding: const EdgeInsets.all(3), // Thin border effect
            borderRadius: BorderRadius.circular(50),
            child: ClipRRect(
              // ← ADD THIS
              borderRadius:
                  BorderRadius.circular(50), // Same radius as container
              child: Image.asset(
                'assets/images/profile.jpg',
                width: 50,
                height: 50,
                fit: BoxFit.cover, // ← ADD THIS to cover the area properly
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning ☀️';
    if (h < 17) return 'Good afternoon 🌤️';
    if (h < 21) return 'Good evening 🌙';
    return 'Time to sleep 🌟';
  }
}

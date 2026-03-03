// lib/features/onboarding/presentation/pages/onboarding_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:relax_sounds_app/core/constants/app_colors.dart';
import 'package:relax_sounds_app/features/onboarding/presentation/bloc/onboarding_bloc.dart';
import 'package:relax_sounds_app/features/onboarding/presentation/bloc/onboarding_event.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  
  final List<_OnboardingData> _pages = [
    _OnboardingData(
      title: 'Relax',
      subtitle: 'Gentle soundscapes\nfor better sleep',
      imagePath: 'assets/images/onboarding_1.png',
    ),
    _OnboardingData(
      title: 'Sleep Well',
      subtitle: 'Mix sounds to create\nyour perfect atmosphere',
      imagePath: 'assets/images/onboarding_2.png',
    ),
    _OnboardingData(
      title: 'Track Rest',
      subtitle: 'See your sleep patterns\nand improve over time',
      imagePath: 'assets/images/onboarding_3.png',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.mainGradient),
        child: SafeArea(
          child: Stack(
            children: [
              // Pages
              PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemBuilder: (context, index) => _OnboardingPageItem(
                  data: _pages[index],
                  isActive: _currentPage == index,
                ),
              ),
              
              // Skip button
              Positioned(
                top: 8,
                right: 16,
                child: TextButton(
                  onPressed: () => context.go('/home'),
                  child: Text(
                    'Skip',
                    style: GoogleFonts.outfit(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              
              // Bottom controls
              Positioned(
                bottom: 40,
                left: 24,
                right: 24,
                child: Column(
                  children: [
                    // Dot indicators
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _pages.length,
                        (i) => AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: _currentPage == i ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _currentPage == i
                                ? AppColors.primary
                                : AppColors.textMuted,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Next / Get Started button
                    ElevatedButton(
                      onPressed: () {
                        if (_currentPage < _pages.length - 1) {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        } else {
                          // Save onboarding complete
                          context.read<OnboardingBloc>()
                              .add(const CompleteOnboardingEvent());
                          context.go('/home');
                        }
                      },
                      child: Text(
                        _currentPage == _pages.length - 1
                            ? 'Get Started'
                            : 'Next',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingPageItem extends StatelessWidget {
  final _OnboardingData data;
  final bool isActive;
  
  const _OnboardingPageItem({required this.data, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Illustration
        if (isActive)
          Image.asset(data.imagePath, height: 320)
              .animate()
              .fadeIn(duration: 400.ms)
              .scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1)),
        
        const SizedBox(height: 40),
        
        // Title
        Text(
          data.title,
          style: GoogleFonts.outfit(
            fontSize: 38,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            // Pink shimmer like in the design
            foreground: Paint()..shader = const LinearGradient(
              colors: [Color(0xFFFF6B9D), Color(0xFFC44FFF)],
            ).createShader(const Rect.fromLTWH(0, 0, 200, 70)),
          ),
        ),
        
        const SizedBox(height: 12),
        
        // Subtitle
        Text(
          data.subtitle,
          textAlign: TextAlign.center,
          style: GoogleFonts.outfit(
            fontSize: 16,
            color: AppColors.textSecondary,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _OnboardingData {
  final String title;
  final String subtitle;
  final String imagePath;
  const _OnboardingData({
    required this.title,
    required this.subtitle,
    required this.imagePath,
  });
}
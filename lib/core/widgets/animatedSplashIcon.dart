import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:relax_sounds_app/core/constants/app_colors.dart';
import 'package:video_player/video_player.dart';

// Advanced animated SVG version
class AnimatedSplashIcon extends StatefulWidget {
  const AnimatedSplashIcon({super.key});

  @override
  State<AnimatedSplashIcon> createState() => _AnimatedSplashIconState();
}

class _AnimatedSplashIconState extends State<AnimatedSplashIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    
    _pulseAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.3 + _pulseAnimation.value * 0.3),
                blurRadius: 20 + _pulseAnimation.value * 20,
                spreadRadius: 5 + _pulseAnimation.value * 5,
              ),
            ],
          ),
          child: Transform.scale(
            scale: 1.0 + _pulseAnimation.value * 0.05,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: SvgPicture.asset(
                'assets/animations/splash_icon.svg',
                width: 120,
                height: 120,
              ),
            ),
          ),
        );
      },
    );
  }
}
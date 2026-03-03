// lib/core/widgets/loading_animation.dart
// This creates a magical sparkle effect during load/refresh

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:relax_sounds_app/core/constants/app_colors.dart';

class MagicalLoader extends StatefulWidget {
  const MagicalLoader({super.key});
  
  @override
  State<MagicalLoader> createState() => _MagicalLoaderState();
}

class _MagicalLoaderState extends State<MagicalLoader>
    with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _scaleController;
  late List<_Particle> _particles;
  
  @override
  void initState() {
    super.initState();
    
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
    
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    
    final rng = Random();
    _particles = List.generate(12, (i) => _Particle(
      angle: i * (2 * pi / 12),
      radius: 30 + rng.nextDouble() * 20,
      size: 3 + rng.nextDouble() * 4,
      speed: 0.5 + rng.nextDouble(),
    ));
  }
  
  @override
  void dispose() {
    _rotationController.dispose();
    _scaleController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 80,
      height: 80,
      child: AnimatedBuilder(
        animation: Listenable.merge([_rotationController, _scaleController]),
        builder: (ctx, _) {
          return Stack(
            alignment: Alignment.center,
            children: [
              // Center glow
              Container(
                width: 20 + _scaleController.value * 10,
                height: 20 + _scaleController.value * 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary
                      .withOpacity(0.3 + _scaleController.value * 0.4),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.5),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
              ),
              
              // Orbiting particles
              ..._particles.map((p) {
                final angle = p.angle + _rotationController.value * 2 * pi * p.speed;
                final x = cos(angle) * p.radius;
                final y = sin(angle) * p.radius;
                
                return Transform.translate(
                  offset: Offset(x, y),
                  child: Container(
                    width: p.size,
                    height: p.size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.secondary.withOpacity(0.8),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.secondary.withOpacity(0.5),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

class _Particle {
  final double angle;
  final double radius;
  final double size;
  final double speed;
  
  _Particle({
    required this.angle,
    required this.radius,
    required this.size,
    required this.speed,
  });
}
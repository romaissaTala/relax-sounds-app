// lib/features/home/domain/entities/sound.dart

import 'package:equatable/equatable.dart';

class Sound extends Equatable {
  final String id;
  final String name;
  final String category;      // 'rain', 'fire', 'ocean', 'forest', 'wind', 'night'
  final String emoji;
  final String audioUrl;      // Firebase Storage download URL
  final String videoUrl;      // Background video URL
  final String thumbnailUrl;
  final bool isFeatured;
  final bool isPremium;
  final String duration;      // '∞' or '60:00'
  final String description;
  final List<String> tags;    // ['rain', 'nature', 'calm']
  final int playCount;
  final double rating;

  const Sound({
    required this.id,
    required this.name,
    required this.category,
    required this.emoji,
    required this.audioUrl,
    required this.videoUrl,
    required this.thumbnailUrl,
    required this.isFeatured,
    required this.isPremium,
    this.duration = '∞',
    this.description = '',
    this.tags = const [],
    this.playCount = 0,
    this.rating = 0.0,
  });

  @override
  List<Object?> get props => [
    id, name, category, emoji,
    audioUrl, videoUrl, thumbnailUrl,
    isFeatured, isPremium, duration,
    description, tags, playCount, rating,
  ];
}
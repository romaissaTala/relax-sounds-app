// lib/features/home/data/models/sound_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/sound.dart';

class SoundModel extends Sound {
  const SoundModel({
    required super.id,
    required super.name,
    required super.category,
    required super.emoji,
    required super.audioUrl,
    required super.videoUrl,
    required super.thumbnailUrl,
    required super.isFeatured,
    required super.isPremium,
    super.duration,
    super.description,
    super.tags,
    super.playCount,
    super.rating,
  });

  // ── From Firestore ─────────────────────────────────────────
  factory SoundModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return SoundModel(
      id:            doc.id,
      name:          data['name']          as String? ?? '',
      category:      data['category']      as String? ?? 'night',
      emoji:         data['emoji']         as String? ?? '🎵',
      audioUrl:      data['audioUrl']      as String? ?? '',
      videoUrl:      data['videoUrl']      as String? ?? '',
      thumbnailUrl:  data['thumbnailUrl']  as String? ?? '',
      isFeatured:    data['isFeatured']    as bool?   ?? false,
      isPremium:     data['isPremium']     as bool?   ?? false,
      duration:      data['duration']      as String? ?? '∞',
      description:   data['description']  as String? ?? '',
      tags:          List<String>.from(data['tags'] ?? []),
      playCount:     data['playCount']     as int?    ?? 0,
      rating:        (data['rating'] as num?)?.toDouble() ?? 0.0,
    );
  }

  // ── To Firestore ───────────────────────────────────────────
  Map<String, dynamic> toFirestore() => {
    'name':         name,
    'category':     category,
    'emoji':        emoji,
    'audioUrl':     audioUrl,
    'videoUrl':     videoUrl,
    'thumbnailUrl': thumbnailUrl,
    'isFeatured':   isFeatured,
    'isPremium':    isPremium,
    'duration':     duration,
    'description':  description,
    'tags':         tags,
    'playCount':    playCount,
    'rating':       rating,
  };

  // ── From Hive (local cache as JSON map) ────────────────────
  factory SoundModel.fromJson(Map<String, dynamic> json) {
    return SoundModel(
      id:            json['id']           as String,
      name:          json['name']         as String,
      category:      json['category']     as String,
      emoji:         json['emoji']        as String,
      audioUrl:      json['audioUrl']     as String,
      videoUrl:      json['videoUrl']     as String,
      thumbnailUrl:  json['thumbnailUrl'] as String,
      isFeatured:    json['isFeatured']   as bool,
      isPremium:     json['isPremium']    as bool,
      duration:      json['duration']     as String? ?? '∞',
      description:   json['description'] as String? ?? '',
      tags:          List<String>.from(json['tags'] ?? []),
      playCount:     json['playCount']    as int?    ?? 0,
      rating:        (json['rating'] as num?)?.toDouble() ?? 0.0,
    );
  }

  // ── To Hive ────────────────────────────────────────────────
  Map<String, dynamic> toJson() => {
    'id':           id,
    'name':         name,
    'category':     category,
    'emoji':        emoji,
    'audioUrl':     audioUrl,
    'videoUrl':     videoUrl,
    'thumbnailUrl': thumbnailUrl,
    'isFeatured':   isFeatured,
    'isPremium':    isPremium,
    'duration':     duration,
    'description':  description,
    'tags':         tags,
    'playCount':    playCount,
    'rating':       rating,
  };
}
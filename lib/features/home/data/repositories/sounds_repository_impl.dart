// lib/features/home/data/repositories/sounds_repository_impl.dart

import '../../../../core/network/freesound_api.dart';
import '../../domain/entities/sound.dart';
import '../../domain/repositories/sounds_repository.dart';
import '../datasources/sounds_local_datasource.dart';
import '../models/sound_model.dart';

class SoundsRepositoryImpl implements SoundsRepository {
  final FreesoundApi          api;
  final SoundsLocalDatasource local;

  SoundsRepositoryImpl({required this.api, required this.local});

  static const Map<String, String> _queries = {
    'rain':   'rain ambience loop',
    'fire':   'fireplace crackling loop',
    'ocean':  'ocean waves loop',
    'forest': 'forest birds nature loop',
    'wind':   'wind ambient loop',
    'night':  'night crickets ambient',
    'white':  'white noise loop',
  };

  static const Map<String, String> _emojis = {
    'rain':   '🌧️',
    'fire':   '🔥',
    'ocean':  '🌊',
    'forest': '🌲',
    'wind':   '💨',
    'night':  '🌙',
    'white':  '〰️',
  };

  @override
  Future<List<Sound>> getSounds() async {
    try {
      final futures = _queries.entries.map((entry) async {
        try {
          final results =
              await api.searchSounds(query: entry.value, limit: 4);
          return results.map((r) => _toModel(r, entry.key)).toList();
        } catch (_) {
          return <SoundModel>[];
        }
      });

      final nested = await Future.wait(futures);
      final all    = nested.expand((list) => list).toList();
      await local.cacheSounds(all);
      return all;
    } catch (_) {
      return local.getCachedSounds();
    }
  }

  @override
  Future<List<Sound>> getSoundsByCategory(String category) async {
    try {
      final query   = _queries[category] ?? category;
      final results = await api.searchSounds(query: query, limit: 10);
      return results.map((r) => _toModel(r, category)).toList();
    } catch (_) {
      final cached = await local.getCachedSounds();
      return cached.where((s) => s.category == category).toList();
    }
  }

  @override
  Future<List<Sound>> getFeaturedSounds() async {
    try {
      final results = await api.searchSounds(
          query: 'rain ambience relaxing', limit: 5);
      return results
          .map((r) => _toModel(r, 'rain', featured: true))
          .toList();
    } catch (_) {
      final cached = await local.getCachedSounds();
      return cached.where((s) => s.isFeatured).toList();
    }
  }

  @override
  Future<List<Sound>> searchSounds(String query) async {
    try {
      final results = await api.searchSounds(query: query, limit: 15);
      return results.map((r) => _toModel(r, 'other')).toList();
    } catch (_) {
      final cached = await local.getCachedSounds();
      final q      = query.toLowerCase();
      return cached
          .where((s) =>
              s.name.toLowerCase().contains(q) ||
              s.tags.any((t) => t.toLowerCase().contains(q)))
          .toList();
    }
  }

  SoundModel _toModel(FreesoundResult r, String category,
      {bool featured = false}) {
    return SoundModel(
      id:           r.id,
      name:         _cleanName(r.name),
      category:     category,
      emoji:        _emojis[category] ?? '🎵',
      audioUrl:     r.previewUrl,
      videoUrl:     '',
      thumbnailUrl: '',
      isFeatured:   featured,
      isPremium:    false,
      duration:     _formatDuration(r.duration),
      description:  r.description ?? '',
      tags:         r.tags.take(5).toList(),
    );
  }

  String _cleanName(String raw) => raw
      .replaceAll(
          RegExp(r'\.(mp3|wav|ogg|flac)$', caseSensitive: false), '')
      .replaceAll('_', ' ')
      .replaceAll('-', ' ')
      .trim();

  String _formatDuration(int seconds) {
    if (seconds <= 0) return '∞';
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }
}
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class FreesoundApi {
  // THIS is your API key (from the 'Client secret/Api key' column)
  static const String _apiKey = 'Q4ldMA8r9gedCQwcxirzZwIWQu3WWQR1bnBcGHO5';
  static const String _baseUrl = 'https://freesound.org/apiv2';

  final Dio _dio;

  FreesoundApi()
      : _dio = Dio(BaseOptions(
          baseUrl: _baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 15),
        ));

  // ── Search sounds using Token Authentication ─────────────────
  Future<List<FreesoundResult>> searchSounds({
    required String query,
    int limit = 10,
    List<String> tags = const [],
  }) async {
    print('🔍 Searching for: $query');

    try {
      // Build filter string correctly
      String? filter;
      if (tags.isNotEmpty) {
        filter = tags.map((t) => 'tag:"$t"').join(' ');
      }

      // Using token parameter (simplest approach)
      final resp = await _dio.get(
        '/search/',
        queryParameters: {
          'query': query,
          'token': _apiKey, // ✅ Simply add your API key as a parameter
          'fields': 'id,name,previews,duration,tags,username,description',
          'page_size': limit,
          if (filter != null) 'filter': filter,
        },
      );

      final list = resp.data['results'] as List<dynamic>;
      print('✅ Found ${list.length} results');

      return list
          .map((e) => FreesoundResult.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      debugPrint('❌ Freesound search error: ${e.message}');
      if (e.response != null) {
        debugPrint('Response data: ${e.response?.data}');
        debugPrint('Status code: ${e.response?.statusCode}');
      }
      return [];
    }
  }

  // Alternative: Using Authorization header (also works)
  Future<List<FreesoundResult>> searchSoundsWithHeader({
    required String query,
    int limit = 10,
  }) async {
    try {
      final resp = await _dio.get(
        '/search/',
        queryParameters: {
          'query': query,
          'fields': 'id,name,previews,duration,tags,username,description',
          'page_size': limit,
        },
        options: Options(
          headers: {'Authorization': 'Token $_apiKey'}, // ✅ Alternative method
        ),
      );

      final list = resp.data['results'] as List<dynamic>;
      return list.map((e) => FreesoundResult.fromJson(e)).toList();
    } on DioException catch (e) {
      debugPrint('❌ Error: $e');
      return [];
    }
  }

  // ── Search by category ─────────────────────────────────────
  Future<List<FreesoundResult>> searchByCategory(String category) async {
    final categoryQueries = {
      'rain': 'rain sounds',
      'fire': 'fire crackling',
      'ocean': 'ocean waves',
      'forest': 'forest birds',
      'wind': 'wind ambient',
      'night': 'night crickets',
      'white': 'white noise',
    };

    final query = categoryQueries[category] ?? '$category sounds';
    return searchSounds(query: query, limit: 15);
  }
}

// ── FreesoundResult model (unchanged, keep as is) ────────────
class FreesoundResult {
  final String id;
  final String name;
  final String previewUrl;
  final int duration;
  final List<String> tags;
  final String username;
  final String? description;

  const FreesoundResult({
    required this.id,
    required this.name,
    required this.previewUrl,
    required this.duration,
    required this.tags,
    required this.username,
    this.description,
  });

  factory FreesoundResult.fromJson(Map<String, dynamic> json) {
    final previews = json['previews'] as Map<String, dynamic>? ?? {};
    final url = previews['preview-hq-mp3'] as String? ??
        previews['preview-lq-mp3'] as String? ??
        '';

    return FreesoundResult(
      id: json['id'].toString(),
      name: json['name'] as String? ?? 'Unknown',
      previewUrl: url,
      duration: (json['duration'] as num?)?.toInt() ?? 0,
      tags: List<String>.from(json['tags'] as List? ?? []),
      username: json['username'] as String? ?? '',
      description: json['description'] as String?,
    );
  }
}

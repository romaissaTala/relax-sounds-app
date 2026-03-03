import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class FreesoundApi {
  // ⚠️  Move these to a .env or --dart-define in production
  static const String _clientId     = 'tZzKaRc42qhB4gQhZ6Vq';
  static const String _clientSecret = 'Q4ldMA8r9gedCQwcxirzZwIWQu3WWQR1bnBcGHO5';
  static const String _baseUrl      = 'https://freesound.org/apiv2';

  final Dio _dio;
  String?   _accessToken;
  DateTime? _tokenExpiry;

  FreesoundApi() : _dio = Dio(BaseOptions(
    baseUrl:        _baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 15),
  ));

  // ── Step 1: Get OAuth2 token ─────────────────────────────────
  Future<String> _getToken() async {
    // Return cached token if still valid
    if (_accessToken != null &&
        _tokenExpiry != null &&
        _tokenExpiry!.isAfter(DateTime.now().add(const Duration(minutes: 1)))) {
      return _accessToken!;
    }

    try {
      final resp = await Dio().post(
        'https://freesound.org/apiv2/oauth2/access_token/',
        data: {
          'client_id':     _clientId,
          'client_secret': _clientSecret,
          'grant_type':    'client_credentials',
        },
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
        ),
      );

      _accessToken = resp.data['access_token'] as String;
      final expiresIn = resp.data['expires_in'] as int? ?? 86400;
      _tokenExpiry = DateTime.now().add(Duration(seconds: expiresIn));

      debugPrint('✅ Freesound token obtained, expires in ${expiresIn}s');
      return _accessToken!;
    } catch (e) {
      throw Exception('Freesound auth failed: $e');
    }
  }

  // ── Step 2: Search sounds ────────────────────────────────────
  Future<List<FreesoundResult>> searchSounds({
    required String query,
    int limit = 10,
    List<String> tags = const [],
  }) async {
    final token = await _getToken();

    try {
      final resp = await _dio.get(
        '/search/text/',
        queryParameters: {
          'query':     query,
          'fields':    'id,name,previews,duration,tags,username,description',
          'page_size': limit,
          if (tags.isNotEmpty) 'filter': tags.map((t) => 'tag:$t').join(' '),
        },
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      final list = resp.data['results'] as List<dynamic>;
      return list
          .map((e) => FreesoundResult.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      debugPrint('❌ Freesound search error: ${e.message}');
      return [];
    }
  }
}

// ── FreesoundResult model ────────────────────────────────────
class FreesoundResult {
  final String       id;
  final String       name;
  final String       previewUrl;   // HQ mp3 preview URL
  final int          duration;     // seconds
  final List<String> tags;
  final String       username;
  final String?      description;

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
      id:          json['id'].toString(),
      name:        json['name'] as String? ?? 'Unknown',
      previewUrl:  url,
      duration:    (json['duration'] as num?)?.toInt() ?? 0,
      tags:        List<String>.from(json['tags'] as List? ?? []),
      username:    json['username'] as String? ?? '',
      description: json['description'] as String?,
    );
  }
}
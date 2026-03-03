// lib/core/network/dio_client.dart

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

// lib/core/network/dio_client.dart

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

class DioClient {
  late final Dio _dio;
  late final Dio _authDio; // Separate for token refresh
  
  // Freesound API credentials
  static const String _clientId = 'tZzKaRc42qhB4gQhZ6Vq';
  static const String _clientSecret = 'Q4ldMA8r9gedCQwcxirzZwIWQu3WWQR1bnBcGHO5';
  static const String _redirectUri = 'https://freesound.org'; // Or your app URI
  
  DioClient() {
    _dio = Dio(BaseOptions(
      baseUrl: 'https://freesound.org/apiv2',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));
    
    // Interceptors
    _dio.interceptors.addAll([
      _LogInterceptor(),
      _ErrorInterceptor(),
      _AuthInterceptor(), // This will add the token
    ]);
  }
  
  Dio get dio => _dio;
  
  // Method to get OAuth token
  Future<String?> getAccessToken() async {
    try {
      final response = await _dio.post(
        'https://freesound.org/apiv2/oauth2/access_token/',
        data: {
          'client_id': _clientId,
          'client_secret': _clientSecret,
          'grant_type': 'client_credentials',
        },
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
        ),
      );
      
      return response.data['access_token'];
    } catch (e) {
      debugPrint('Error getting token: $e');
      return null;
    }
  }
}

// Auth Interceptor to add token
class _AuthInterceptor extends Interceptor {
  String? _cachedToken;
  
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    // Don't add token for token request
    if (options.path.contains('oauth2')) {
      handler.next(options);
      return;
    }
    
    // Get token if needed
    _cachedToken ??= await _getToken();
    
    if (_cachedToken != null) {
      options.headers['Authorization'] = 'Bearer $_cachedToken';
    }
    
    handler.next(options);
  }
  
  Future<String?> _getToken() async {
    // Implement token fetching logic
    return null;
  }
}

// Log all requests in debug mode
class _LogInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    debugPrint('📤 REQUEST: ${options.method} ${options.uri}');
    handler.next(options);
  }
  
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    debugPrint('📥 RESPONSE: ${response.statusCode} ${response.realUri}');
    handler.next(response);
  }
  
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    debugPrint('❌ ERROR: ${err.type} ${err.message}');
    handler.next(err);
  }
}

// Convert DioException to readable errors
class _ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final message = switch (err.type) {
      DioExceptionType.connectionTimeout => 'Connection timed out',
      DioExceptionType.receiveTimeout    => 'Server took too long',
      DioExceptionType.connectionError   => 'No internet connection',
      DioExceptionType.badResponse       => 'Server error: ${err.response?.statusCode}',
      _                                  => 'Something went wrong',
    };
    
    handler.reject(DioException(
      requestOptions: err.requestOptions,
      error: message,
    ));
  }
}
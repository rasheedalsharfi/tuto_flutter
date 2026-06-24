import 'dart:convert';

import 'package:flutter/foundation.dart' show defaultTargetPlatform, debugPrint, kIsWeb, TargetPlatform;
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';

import '../constants/app_constants.dart';

class ApiClient {
  http.Client? _client;

  http.Client get _httpClient {
    if (_client != null) return _client!;
    _client = http.Client();
    return _client!;
  }

  String get baseUrl {
    if (kIsWeb) return AppConstants.defaultBaseUrl;
    if (defaultTargetPlatform == TargetPlatform.android) {
      return AppConstants.androidBaseUrl;
    }
    return AppConstants.defaultBaseUrl;
  }

  Future<String> _getToken() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      debugPrint('[ApiClient] ERROR: No currentUser in FirebaseAuth');
      throw Exception('Not authenticated');
    }
    debugPrint('[ApiClient] User: ${user.email} (uid: ${user.uid})');
    final token = await user.getIdToken();
    if (token == null || token.isEmpty) {
      debugPrint('[ApiClient] ERROR: Token is null or empty!');
      throw Exception('Failed to get Firebase ID token');
    }
    debugPrint('[ApiClient] Token received, length=${token.length}, prefix=${token.substring(0, token.length > 20 ? 20 : token.length)}...');
    return token;
  }

  Map<String, String> _authHeader(String token) => {
        'Authorization': 'Bearer $token',
      };

  Map<String, String> _jsonHeader(String token) => {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };

  Future<http.Response> get(String endpoint) async {
    final token = await _getToken();
    final headers = _authHeader(token);
    final url = '$baseUrl$endpoint';
    debugPrint('[ApiClient] GET $url');
    final response = await _httpClient
        .get(Uri.parse(url), headers: headers)
        .timeout(AppConstants.requestTimeout);
    debugPrint('[ApiClient] Response GET $url -> ${response.statusCode}');
    return response;
  }

  Future<http.Response> post(
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    final token = await _getToken();
    final headers = _jsonHeader(token);
    final url = '$baseUrl$endpoint';
    debugPrint('[ApiClient] POST $url');
    final response = await _httpClient
        .post(Uri.parse(url), headers: headers, body: body != null ? jsonEncode(body) : null)
        .timeout(AppConstants.requestTimeout);
    debugPrint('[ApiClient] Response POST $url -> ${response.statusCode}');
    return response;
  }

  Future<http.Response> put(
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    final token = await _getToken();
    final headers = _jsonHeader(token);
    final url = '$baseUrl$endpoint';
    final response = await _httpClient
        .put(Uri.parse(url), headers: headers, body: body != null ? jsonEncode(body) : null)
        .timeout(AppConstants.requestTimeout);
    return response;
  }

  Future<http.Response> patch(
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    final token = await _getToken();
    final headers = _jsonHeader(token);
    final url = '$baseUrl$endpoint';
    final response = await _httpClient
        .patch(Uri.parse(url), headers: headers, body: body != null ? jsonEncode(body) : null)
        .timeout(AppConstants.requestTimeout);
    return response;
  }

  Future<http.Response> delete(String endpoint) async {
    final token = await _getToken();
    final headers = _authHeader(token);
    final url = '$baseUrl$endpoint';
    final response = await _httpClient
        .delete(Uri.parse(url), headers: headers)
        .timeout(AppConstants.requestTimeout);
    return response;
  }
}

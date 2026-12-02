import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class DeezerTrackException implements Exception {
  final String message;

  const DeezerTrackException(this.message);

  @override
  String toString() => message;
}

class DeezerTrackService {
  final http.Client _client;

  DeezerTrackService({http.Client? client}) : _client = client ?? http.Client();

  Future<String> fetchPreviewUrl(
    String trackId, {
    String? title,
    String? artist,
  }) async {
    final hasQuery = title != null && title.trim().isNotEmpty;
    if (int.tryParse(trackId) != null || !hasQuery) {
      try {
        return await _fetchTrack(trackId);
      } on DeezerTrackException {
        if (!hasQuery) rethrow;
      }
    }
    return _searchPreview(title, artist);
  }

  Future<String> _fetchTrack(String trackId) async {
    final body = await _getJson(Uri.https('api.deezer.com', '/track/$trackId'));
    final preview = body['preview'];
    if (preview is! String || preview.isEmpty) {
      throw const DeezerTrackException('Lagu ini tidak punya preview');
    }
    return preview;
  }

  Future<String> _searchPreview(String title, String? artist) async {
    final query = '${title.trim()} ${artist?.trim() ?? ''}'.trim();
    final body = await _getJson(
      Uri.https('api.deezer.com', '/search', {'q': query}),
    );
    final data = body['data'];
    if (data is List) {
      for (final item in data) {
        if (item is Map) {
          final preview = item['preview'];
          if (preview is String && preview.isNotEmpty) return preview;
        }
      }
    }
    throw const DeezerTrackException('Lagu ini tidak punya preview');
  }

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    final http.Response response;
    try {
      response = await _client.get(uri).timeout(const Duration(seconds: 10));
    } on TimeoutException {
      throw const DeezerTrackException('Koneksi ke Deezer timeout');
    } on SocketException {
      throw const DeezerTrackException('Tidak ada koneksi internet');
    } on http.ClientException {
      throw const DeezerTrackException('Tidak ada koneksi internet');
    }

    if (response.statusCode != 200) {
      throw DeezerTrackException('Deezer error ${response.statusCode}');
    }

    final Object? body;
    try {
      body = jsonDecode(response.body);
    } on FormatException {
      throw const DeezerTrackException('Respons Deezer tidak valid');
    }

    if (body is! Map<String, dynamic> || body['error'] != null) {
      throw const DeezerTrackException('Lagu tidak ditemukan di Deezer');
    }
    return body;
  }

  void dispose() => _client.close();
}

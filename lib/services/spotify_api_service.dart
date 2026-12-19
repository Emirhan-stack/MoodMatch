import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/spotify_config.dart';
import '../models/spotify_models.dart';
import 'spotify_auth_service.dart';

class SpotifyApiException implements Exception {
  final int statusCode;
  final String message;

  const SpotifyApiException(this.statusCode, this.message);

  @override
  String toString() => message;
}

/// Spotify Web API istemcisi (Development Mode uyumlu güncel endpoint'ler).
class SpotifyApiService {
  final SpotifyAuthService _authService;
  final http.Client _client;

  SpotifyApiService({
    required SpotifyAuthService authService,
    http.Client? client,
  })  : _authService = authService,
        _client = client ?? http.Client();

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, String>? queryParams,
    Map<String, dynamic>? body,
    bool retryOnAuth = true,
  }) async {
    final token = await _authService.getValidAccessToken();
    if (token == null) {
      throw const SpotifyApiException(401, 'Oturum süresi doldu, tekrar giriş yapın.');
    }

    final uri = Uri.parse('${SpotifyConfig.apiBaseUrl}$path').replace(
      queryParameters: queryParams,
    );

    final headers = <String, String>{
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };

    late http.Response response;
    switch (method) {
      case 'GET':
        response = await _client.get(uri, headers: headers);
        break;
      case 'POST':
        response = await _client.post(
          uri,
          headers: headers,
          body: body != null ? jsonEncode(body) : null,
        );
        break;
      case 'PUT':
        response = await _client.put(
          uri,
          headers: headers,
          body: body != null ? jsonEncode(body) : null,
        );
        break;
      default:
        throw UnsupportedError('Desteklenmeyen HTTP metodu: $method');
    }

    if (response.statusCode == 401 && retryOnAuth) {
      final refreshed = await _authService.refreshAccessToken();
      if (refreshed != null) {
        return _request(
          method,
          path,
          queryParams: queryParams,
          body: body,
          retryOnAuth: false,
        );
      }
    }

    if (response.statusCode == 204) {
      return {};
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      String msg = 'Spotify API hatası (${response.statusCode})';
      try {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        final errorObj = decoded['error'] as Map<String, dynamic>?;
        if (errorObj != null && errorObj['message'] != null) {
          msg = errorObj['message'].toString();
        }
      } catch (_) {}
      throw SpotifyApiException(response.statusCode, msg);
    }

    if (response.body.isEmpty) return {};
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<SpotifyUser> getCurrentUser() async {
    final json = await _request('GET', '/me');
    return SpotifyUser.fromJson(json);
  }

  Future<List<SpotifyArtist>> getTopArtists({
    String timeRange = 'medium_term',
    int limit = 15,
  }) async {
    final json = await _request(
      'GET',
      '/me/top/artists',
      queryParams: {'time_range': timeRange, 'limit': '$limit'},
    );
    final items = json['items'] as List<dynamic>? ?? [];
    return items
        .map((e) => SpotifyArtist.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<SpotifyTrack>> getTopTracks({
    String timeRange = 'medium_term',
    int limit = 20,
  }) async {
    final json = await _request(
      'GET',
      '/me/top/tracks',
      queryParams: {'time_range': timeRange, 'limit': '$limit'},
    );
    final items = json['items'] as List<dynamic>? ?? [];
    return items
        .map((e) => SpotifyTrack.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<SpotifyTrack>> getRecentlyPlayed({int limit = 20}) async {
    final json = await _request(
      'GET',
      '/me/player/recently-played',
      queryParams: {'limit': '$limit'},
    );
    final items = json['items'] as List<dynamic>? ?? [];
    return items
        .map((e) => SpotifyTrack.fromJson(
              (e as Map<String, dynamic>)['track'] as Map<String, dynamic>,
            ))
        .toList();
  }

  Future<UserTasteProfile> fetchTasteProfile() async {
    final results = await Future.wait([
      getCurrentUser(),
      getTopArtists(),
      getTopTracks(),
      getRecentlyPlayed(),
    ]);

    final user = results[0] as SpotifyUser;
    final artists = results[1] as List<SpotifyArtist>;
    final topTracks = results[2] as List<SpotifyTrack>;
    final recentTracks = results[3] as List<SpotifyTrack>;

    // Sanatçı türlerini sıklığa göre sırala
    final genreCounts = <String, int>{};
    for (final artist in artists) {
      for (final genre in artist.genres) {
        genreCounts[genre] = (genreCounts[genre] ?? 0) + 1;
      }
    }
    final sortedGenres = genreCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return UserTasteProfile(
      user: user,
      topArtists: artists,
      topTracks: topTracks,
      recentTracks: recentTracks,
      topGenres: sortedGenres.map((e) => e.key).take(10).toList(),
    );
  }

  /// Spotify arama endpoint'i üzerinden parça arar.
  Future<List<SpotifyTrack>> searchTracks(
    String query, {
    int limit = 15,
    String? market,
  }) async {
    final params = <String, String>{
      'q': query,
      'type': 'track',
      'limit': '$limit',
    };
    if (market != null && market.isNotEmpty) {
      params['market'] = market;
    }

    final json = await _request('GET', '/search', queryParams: params);
    final tracksObj = json['tracks'] as Map<String, dynamic>? ?? {};
    final items = tracksObj['items'] as List<dynamic>? ?? [];
    return items
        .map((e) => SpotifyTrack.fromJson(e as Map<String, dynamic>))
        .where((t) => t.id.isNotEmpty)
        .toList();
  }

  /// Eşleşen parçalardan kullanıcının Spotify hesabında yeni bir çalma listesi oluşturur.
  Future<String?> createMoodPlaylist({
    required String userId,
    required String name,
    required String description,
    required List<SpotifyTrack> tracks,
    bool isPublic = false,
  }) async {
    final playlistJson = await _request(
      'POST',
      '/users/$userId/playlists',
      body: {
        'name': name,
        'description': description,
        'public': isPublic,
      },
    );

    final playlistId = playlistJson['id'] as String?;
    final externalUrl =
        (playlistJson['external_urls'] as Map<String, dynamic>?)?['spotify']
            as String?;

    if (playlistId != null && tracks.isNotEmpty) {
      final uris = tracks.map((t) => t.uri).where((u) => u.isNotEmpty).toList();
      if (uris.isNotEmpty) {
        await _request(
          'POST',
          '/playlists/$playlistId/tracks',
          body: {'uris': uris.take(100).toList()},
        );
      }
    }

    return externalUrl;
  }

  /// Aktif Spotify cihazında parçayı çalar (Spotify Premium gerektirir).
  Future<void> playTrack(String trackUri) async {
    await _request(
      'PUT',
      '/me/player/play',
      body: {
        'uris': [trackUri],
      },
    );
  }
}

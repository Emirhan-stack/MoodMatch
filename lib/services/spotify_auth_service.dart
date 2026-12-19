import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:http/http.dart' as http;

import '../config/spotify_config.dart';

class SpotifyAuthException implements Exception {
  final String message;
  const SpotifyAuthException(this.message);

  @override
  String toString() => message;
}

/// Spotify Authorization Code Flow with PKCE (iOS & Android için güvenli OAuth).
class SpotifyAuthService {
  static const _storage = FlutterSecureStorage();
  static const _keyAccessToken = 'spotify_access_token';
  static const _keyRefreshToken = 'spotify_refresh_token';
  static const _keyExpiresAt = 'spotify_expires_at';

  final http.Client _client;

  SpotifyAuthService({http.Client? client}) : _client = client ?? http.Client();

  String _generateRandomString(int length) {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~';
    final random = Random.secure();
    return List.generate(length, (_) => chars[random.nextInt(chars.length)])
        .join();
  }

  String _generateCodeChallenge(String verifier) {
    final bytes = utf8.encode(verifier);
    final digest = sha256.convert(bytes);
    return base64UrlEncode(digest.bytes).replaceAll('=', '');
  }

  /// Kullanıcının kayıtlı oturumu varsa geçerli access token döndürür (gerekirse yeniler).
  Future<String?> getValidAccessToken() async {
    final token = await _storage.read(key: _keyAccessToken);
    final expiresAtStr = await _storage.read(key: _keyExpiresAt);

    if (token == null || expiresAtStr == null) return null;

    final expiresAt = DateTime.tryParse(expiresAtStr);
    if (expiresAt == null) return null;

    // Süre bitmeden 60 saniye önce yenile
    if (DateTime.now().isAfter(expiresAt.subtract(const Duration(seconds: 60)))) {
      return await refreshAccessToken();
    }
    return token;
  }

  /// Tarayıcı üzerinden Spotify OAuth PKCE giriş akışını başlatır.
  Future<String> signIn() async {
    if (!SpotifyConfig.isConfigured) {
      throw const SpotifyAuthException(
        'Spotify Client ID tanımlanmamış. lib/config/spotify_config.dart dosyasını güncelleyin.',
      );
    }

    final codeVerifier = _generateRandomString(64);
    final codeChallenge = _generateCodeChallenge(codeVerifier);
    final state = _generateRandomString(16);

    final authUri = Uri.parse(SpotifyConfig.authEndpoint).replace(
      queryParameters: {
        'client_id': SpotifyConfig.clientId,
        'response_type': 'code',
        'redirect_uri': SpotifyConfig.redirectUri,
        'code_challenge_method': 'S256',
        'code_challenge': codeChallenge,
        'state': state,
        'scope': SpotifyConfig.scopes.join(' '),
        'show_dialog': 'true',
      },
    );

    final resultUrl = await FlutterWebAuth2.authenticate(
      url: authUri.toString(),
      callbackUrlScheme: SpotifyConfig.callbackUrlScheme,
    );

    final callbackUri = Uri.parse(resultUrl);
    final error = callbackUri.queryParameters['error'];
    if (error != null) {
      throw SpotifyAuthException('Spotify girişi iptal edildi veya reddedildi ($error).');
    }

    final returnedState = callbackUri.queryParameters['state'];
    if (returnedState != state) {
      throw const SpotifyAuthException('Güvenlik doğrulaması (state) eşleşmedi.');
    }

    final code = callbackUri.queryParameters['code'];
    if (code == null || code.isEmpty) {
      throw const SpotifyAuthException('Spotify yetkilendirme kodu alınamadı.');
    }

    return _exchangeCodeForToken(code: code, codeVerifier: codeVerifier);
  }

  Future<String> _exchangeCodeForToken({
    required String code,
    required String codeVerifier,
  }) async {
    final response = await _client.post(
      Uri.parse(SpotifyConfig.tokenEndpoint),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {
        'client_id': SpotifyConfig.clientId,
        'grant_type': 'authorization_code',
        'code': code,
        'redirect_uri': SpotifyConfig.redirectUri,
        'code_verifier': codeVerifier,
      },
    );

    if (response.statusCode != 200) {
      throw SpotifyAuthException(
        'Token alınamadı (${response.statusCode}): ${response.body}',
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return _persistTokens(data);
  }

  Future<String?> refreshAccessToken() async {
    final refreshToken = await _storage.read(key: _keyRefreshToken);
    if (refreshToken == null || refreshToken.isEmpty) return null;

    final response = await _client.post(
      Uri.parse(SpotifyConfig.tokenEndpoint),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {
        'client_id': SpotifyConfig.clientId,
        'grant_type': 'refresh_token',
        'refresh_token': refreshToken,
      },
    );

    if (response.statusCode != 200) {
      await signOut();
      return null;
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return _persistTokens(data, fallbackRefreshToken: refreshToken);
  }

  Future<String> _persistTokens(
    Map<String, dynamic> data, {
    String? fallbackRefreshToken,
  }) async {
    final accessToken = data['access_token'] as String;
    final expiresIn = data['expires_in'] as int? ?? 3600;
    final refreshToken =
        (data['refresh_token'] as String?) ?? fallbackRefreshToken;

    final expiresAt = DateTime.now().add(Duration(seconds: expiresIn));

    await _storage.write(key: _keyAccessToken, value: accessToken);
    await _storage.write(
      key: _keyExpiresAt,
      value: expiresAt.toIso8601String(),
    );
    if (refreshToken != null) {
      await _storage.write(key: _keyRefreshToken, value: refreshToken);
    }
    return accessToken;
  }

  Future<void> signOut() async {
    await _storage.delete(key: _keyAccessToken);
    await _storage.delete(key: _keyRefreshToken);
    await _storage.delete(key: _keyExpiresAt);
  }
}

/// Spotify Developer Dashboard ayarları.
///
/// 1. https://developer.spotify.com/dashboard adresinden yeni bir uygulama oluşturun.
/// 2. "Redirect URIs" bölümüne `moodmatch://callback` adresini ekleyin.
/// 3. Aldığınız Client ID değerini aşağıya yazın veya `--dart-define=SPOTIFY_CLIENT_ID=...`
///    parametresiyle build sırasında geçin.
class SpotifyConfig {
  SpotifyConfig._();

  static const String clientId = String.fromEnvironment(
    'SPOTIFY_CLIENT_ID',
    defaultValue: '6e8514a095e4430ea96385b5b28ba303',
  );

  static const String redirectUri = 'moodmatch://callback';
  static const String callbackUrlScheme = 'moodmatch';

  static const String authEndpoint = 'https://accounts.spotify.com/authorize';
  static const String tokenEndpoint = 'https://accounts.spotify.com/api/token';
  static const String apiBaseUrl = 'https://api.spotify.com/v1';

  /// MoodMatch için gereken minimum OAuth yetkileri (scopes).
  static const List<String> scopes = [
    'user-read-private',
    'user-read-email',
    'user-top-read',
    'user-read-recently-played',
    'playlist-modify-public',
    'playlist-modify-private',
    'user-modify-playback-state',
    'user-read-playback-state',
  ];

  static bool get isConfigured =>
      clientId.isNotEmpty && clientId != 'YOUR_SPOTIFY_CLIENT_ID';
}

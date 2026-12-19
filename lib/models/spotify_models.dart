/// Spotify Web API veri modelleri.
class SpotifyUser {
  final String id;
  final String displayName;
  final String? email;
  final String? imageUrl;
  final String? country;
  final String product; // 'premium', 'free', vb.

  const SpotifyUser({
    required this.id,
    required this.displayName,
    this.email,
    this.imageUrl,
    this.country,
    this.product = 'free',
  });

  factory SpotifyUser.fromJson(Map<String, dynamic> json) {
    final images = json['images'] as List<dynamic>?;
    return SpotifyUser(
      id: json['id'] as String? ?? '',
      displayName: json['display_name'] as String? ?? 'Spotify Kullanıcısı',
      email: json['email'] as String?,
      imageUrl: (images != null && images.isNotEmpty)
          ? images.first['url'] as String?
          : null,
      country: json['country'] as String?,
      product: json['product'] as String? ?? 'free',
    );
  }
}

class SpotifyArtist {
  final String id;
  final String name;
  final List<String> genres;
  final String? imageUrl;
  final int popularity;

  const SpotifyArtist({
    required this.id,
    required this.name,
    this.genres = const [],
    this.imageUrl,
    this.popularity = 0,
  });

  factory SpotifyArtist.fromJson(Map<String, dynamic> json) {
    final images = json['images'] as List<dynamic>?;
    final rawGenres = json['genres'] as List<dynamic>?;
    return SpotifyArtist(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      genres: rawGenres?.map((e) => e.toString()).toList() ?? const [],
      imageUrl: (images != null && images.isNotEmpty)
          ? images.first['url'] as String?
          : null,
      popularity: json['popularity'] as int? ?? 0,
    );
  }
}

class SpotifyTrack {
  final String id;
  final String uri;
  final String name;
  final List<String> artistNames;
  final List<String> artistIds;
  final String albumName;
  final String? albumImageUrl;
  final String? externalUrl;
  final int durationMs;
  final int popularity;

  /// MoodMatch algoritmasının hesapladığı 0-100 arası uyum skoru ve nedeni.
  final int matchScore;
  final String matchReason;

  const SpotifyTrack({
    required this.id,
    required this.uri,
    required this.name,
    required this.artistNames,
    required this.artistIds,
    required this.albumName,
    this.albumImageUrl,
    this.externalUrl,
    this.durationMs = 0,
    this.popularity = 0,
    this.matchScore = 80,
    this.matchReason = '',
  });

  String get artistsLabel => artistNames.join(', ');

  String get formattedDuration {
    final totalSeconds = durationMs ~/ 1000;
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  SpotifyTrack copyWith({
    int? matchScore,
    String? matchReason,
  }) {
    return SpotifyTrack(
      id: id,
      uri: uri,
      name: name,
      artistNames: artistNames,
      artistIds: artistIds,
      albumName: albumName,
      albumImageUrl: albumImageUrl,
      externalUrl: externalUrl,
      durationMs: durationMs,
      popularity: popularity,
      matchScore: matchScore ?? this.matchScore,
      matchReason: matchReason ?? this.matchReason,
    );
  }

  factory SpotifyTrack.fromJson(Map<String, dynamic> json) {
    final artists = (json['artists'] as List<dynamic>? ?? []);
    final album = json['album'] as Map<String, dynamic>? ?? {};
    final images = album['images'] as List<dynamic>?;
    final externalUrls = json['external_urls'] as Map<String, dynamic>?;

    return SpotifyTrack(
      id: json['id'] as String? ?? '',
      uri: json['uri'] as String? ?? '',
      name: json['name'] as String? ?? 'Bilinmeyen Parça',
      artistNames: artists
          .map((a) => (a as Map<String, dynamic>)['name'] as String? ?? '')
          .where((n) => n.isNotEmpty)
          .toList(),
      artistIds: artists
          .map((a) => (a as Map<String, dynamic>)['id'] as String? ?? '')
          .where((id) => id.isNotEmpty)
          .toList(),
      albumName: album['name'] as String? ?? '',
      albumImageUrl: (images != null && images.isNotEmpty)
          ? images.first['url'] as String?
          : null,
      externalUrl: externalUrls?['spotify'] as String?,
      durationMs: json['duration_ms'] as int? ?? 0,
      popularity: json['popularity'] as int? ?? 0,
    );
  }
}

class UserTasteProfile {
  final SpotifyUser user;
  final List<SpotifyArtist> topArtists;
  final List<SpotifyTrack> topTracks;
  final List<SpotifyTrack> recentTracks;
  final List<String> topGenres;

  const UserTasteProfile({
    required this.user,
    required this.topArtists,
    required this.topTracks,
    required this.recentTracks,
    required this.topGenres,
  });
}

class MoodMatchResult {
  final String moodId;
  final String moodTitle;
  final List<SpotifyTrack> tracks;
  final List<String> usedSeeds;
  final bool isDemo;

  const MoodMatchResult({
    required this.moodId,
    required this.moodTitle,
    required this.tracks,
    required this.usedSeeds,
    this.isDemo = false,
  });
}

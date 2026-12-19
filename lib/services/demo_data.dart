import '../models/mood.dart';
import '../models/spotify_models.dart';

/// Spotify Developer hesabı bağlamadan önce uygulamayı test etmek için demo verileri.
class DemoData {
  DemoData._();

  static const demoProfile = UserTasteProfile(
    user: SpotifyUser(
      id: 'demo_user',
      displayName: 'Demo Dinleyici',
      email: 'demo@moodmatch.app',
      country: 'TR',
      product: 'premium',
    ),
    topArtists: [
      SpotifyArtist(
        id: 'a1',
        name: 'Daft Punk',
        genres: ['electronic', 'french house', 'synthpop'],
        popularity: 86,
      ),
      SpotifyArtist(
        id: 'a2',
        name: 'Madrigal',
        genres: ['turkish indie', 'anatolian rock', 'indie'],
        popularity: 74,
      ),
      SpotifyArtist(
        id: 'a3',
        name: 'The Weeknd',
        genres: ['r-n-b', 'synthpop', 'pop'],
        popularity: 95,
      ),
      SpotifyArtist(
        id: 'a4',
        name: 'Tame Impala',
        genres: ['psychedelic rock', 'indie', 'alternative'],
        popularity: 84,
      ),
    ],
    topTracks: [
      SpotifyTrack(
        id: 'dt1',
        uri: 'spotify:track:2FocuHHl5p2hJ0Y0Y9yN3P',
        name: 'Get Lucky',
        artistNames: ['Daft Punk', 'Pharrell Williams'],
        artistIds: ['a1'],
        albumName: 'Random Access Memories',
        durationMs: 248000,
        popularity: 85,
        externalUrl: 'https://open.spotify.com/track/69kOkLUCkxIZYexIgSG8rq',
      ),
      SpotifyTrack(
        id: 'dt2',
        uri: 'spotify:track:4uLU6hMCjMI75M1A2tKUQC',
        name: 'Seni Dert Etmeler',
        artistNames: ['Madrigal'],
        artistIds: ['a2'],
        albumName: 'Neogazino',
        durationMs: 189000,
        popularity: 79,
        externalUrl: 'https://open.spotify.com',
      ),
    ],
    recentTracks: [],
    topGenres: ['electronic', 'indie', 'synthpop', 'r-n-b', 'turkish indie'],
  );

  static MoodMatchResult generateDemoMatches(
    MoodProfile mood, {
    String? customTag,
  }) {
    final samplesByMood = <String, List<SpotifyTrack>>{
      'energetic': [
        const SpotifyTrack(
          id: 'e1',
          uri: 'spotify:track:69kOkLUCkxIZYexIgSG8rq',
          name: 'Get Lucky',
          artistNames: ['Daft Punk', 'Pharrell Williams'],
          artistIds: ['a1'],
          albumName: 'Random Access Memories',
          durationMs: 248000,
          popularity: 85,
          matchScore: 98,
          matchReason: 'Favori sanatçınla yüksek enerji eşleşmesi',
          externalUrl: 'https://open.spotify.com/track/69kOkLUCkxIZYexIgSG8rq',
        ),
        const SpotifyTrack(
          id: 'e2',
          uri: 'spotify:track:0VjIjW4GlUZAMYd2vXMi3b',
          name: 'Blinding Lights',
          artistNames: ['The Weeknd'],
          artistIds: ['a3'],
          albumName: 'After Hours',
          durationMs: 200040,
          popularity: 93,
          matchScore: 95,
          matchReason: 'Synthpop tarzına tam uyum',
          externalUrl: 'https://open.spotify.com/track/0VjIjW4GlUZAMYd2vXMi3b',
        ),
        const SpotifyTrack(
          id: 'e3',
          uri: 'spotify:track:32OlwWuMpZ6b0aN2RZOeMS',
          name: 'Uptown Funk',
          artistNames: ['Mark Ronson', 'Bruno Mars'],
          artistIds: ['a5'],
          albumName: 'Uptown Special',
          durationMs: 269666,
          popularity: 86,
          matchScore: 91,
          matchReason: 'Moduna uygun yeni keşif',
          externalUrl: 'https://open.spotify.com/track/32OlwWuMpZ6b0aN2RZOeMS',
        ),
      ],
      'focus': [
        const SpotifyTrack(
          id: 'f1',
          uri: 'spotify:track:1BxfuPKGuaTgP7aM0Bbdwr',
          name: 'Midnight Study',
          artistNames: ['Lofi Fruits Music'],
          artistIds: ['f1'],
          albumName: 'Chill Beats',
          durationMs: 142000,
          popularity: 76,
          matchScore: 96,
          matchReason: 'Düşük dikkat dağıtıcılık & sakin ritim',
          externalUrl: 'https://open.spotify.com',
        ),
        const SpotifyTrack(
          id: 'f2',
          uri: 'spotify:track:5CQ30WqJwcep0pYcV4AMNc',
          name: 'Nangs',
          artistNames: ['Tame Impala'],
          artistIds: ['a4'],
          albumName: 'Currents',
          durationMs: 107000,
          popularity: 78,
          matchScore: 93,
          matchReason: 'Favori sanatçınla derin odak uyumu',
          externalUrl: 'https://open.spotify.com',
        ),
      ],
      'melancholic': [
        const SpotifyTrack(
          id: 'm1',
          uri: 'spotify:track:7azo4rpSUh8nXgtonC6PKq',
          name: 'Seni Dert Etmeler',
          artistNames: ['Madrigal'],
          artistIds: ['a2'],
          albumName: 'Neogazino',
          durationMs: 189000,
          popularity: 79,
          matchScore: 97,
          matchReason: 'Dinleme geçmişinle gece atmosferi uyumu',
          externalUrl: 'https://open.spotify.com',
        ),
        const SpotifyTrack(
          id: 'm2',
          uri: 'spotify:track:51Of5p3lKZeOg6itfs4og4',
          name: 'Space Song',
          artistNames: ['Beach House'],
          artistIds: ['b1'],
          albumName: 'Depression Cherry',
          durationMs: 320000,
          popularity: 84,
          matchScore: 94,
          matchReason: 'Gece & Melankolik moduna özel keşif',
          externalUrl: 'https://open.spotify.com',
        ),
      ],
    };

    final fallback = [
      const SpotifyTrack(
        id: 'g1',
        uri: 'spotify:track:6K4t31amVTZDgR3sKmwUJJ',
        name: 'The Less I Know The Better',
        artistNames: ['Tame Impala'],
        artistIds: ['a4'],
        albumName: 'Currents',
        durationMs: 216320,
        popularity: 88,
        matchScore: 96,
        matchReason: 'Favori sanatçınla güçlü uyum',
        externalUrl: 'https://open.spotify.com',
      ),
      const SpotifyTrack(
        id: 'g2',
        uri: 'spotify:track:0VjIjW4GlUZAMYd2vXMi3b',
        name: 'Starboy',
        artistNames: ['The Weeknd', 'Daft Punk'],
        artistIds: ['a3', 'a1'],
        albumName: 'Starboy',
        durationMs: 230453,
        popularity: 91,
        matchScore: 94,
        matchReason: 'Moduna göre seçilmiş popüler parça',
        externalUrl: 'https://open.spotify.com',
      ),
      const SpotifyTrack(
        id: 'g3',
        uri: 'spotify:track:4FyesZbFKAa11b2l282',
        name: 'Instant Crush',
        artistNames: ['Daft Punk', 'Julian Casablancas'],
        artistIds: ['a1'],
        albumName: 'Random Access Memories',
        durationMs: 337560,
        popularity: 83,
        matchScore: 91,
        matchReason: 'Electronic & Indie geçiş uyumu',
        externalUrl: 'https://open.spotify.com',
      ),
    ];

    final tracks = samplesByMood[mood.id] ?? fallback;
    return MoodMatchResult(
      moodId: mood.id,
      moodTitle: mood.title,
      tracks: tracks,
      usedSeeds: [
        ...mood.searchKeywords.take(2),
        if (customTag != null && customTag.trim().isNotEmpty) customTag.trim(),
        'Demo Profil',
      ],
      isDemo: true,
    );
  }
}

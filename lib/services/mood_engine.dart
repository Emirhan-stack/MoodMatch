import 'dart:math';

import '../models/mood.dart';
import '../models/spotify_models.dart';
import 'spotify_api_service.dart';

/// Kullanıcının müzik zevki ile seçilen ruh halini harmanlayarak
/// Spotify Development Mode kısıtlarına takılmadan çalışan MoodMatch motoru.
class MoodEngine {
  final SpotifyApiService _apiService;

  MoodEngine(this._apiService);

  Future<MoodMatchResult> generateMatches({
    required MoodProfile mood,
    required UserTasteProfile taste,
    required double energyLevel,
    required double discoveryRatio, // 0.0: tanıdık parçalar, 1.0: yeni keşifler
    String? customTag,
  }) async {
    final market = taste.user.country;
    final usedSeeds = <String>[];
    final candidateMap = <String, SpotifyTrack>{};

    // 1. Kullanıcının favori sanatçıları ile ruh hali anahtar kelimelerini birleştir
    final topArtistNames = taste.topArtists.map((a) => a.name).take(5).toList();
    final matchedGenres = taste.topGenres
        .where((g) => mood.preferredGenres.any(
              (pg) => g.toLowerCase().contains(pg.toLowerCase()),
            ))
        .toList();

    final queries = <String>[];

    if (customTag != null && customTag.trim().isNotEmpty) {
      queries.add('${customTag.trim()} ${mood.searchKeywords.first}');
      usedSeeds.add(customTag.trim());
    }

    // Ruh hali anahtar kelimeleri + kullanıcının türleri
    for (final kw in mood.searchKeywords.take(2)) {
      queries.add(kw);
      usedSeeds.add(kw);
    }

    if (matchedGenres.isNotEmpty) {
      final genre = matchedGenres.first;
      queries.add('genre:"$genre" ${mood.searchKeywords.first}');
      usedSeeds.add(genre);
    } else if (mood.preferredGenres.isNotEmpty) {
      final fallbackGenre = mood.preferredGenres.first;
      queries.add('genre:"$fallbackGenre"');
      usedSeeds.add(fallbackGenre);
    }

    if (topArtistNames.isNotEmpty) {
      final seedArtist = topArtistNames.first;
      queries.add('artist:"$seedArtist"');
      usedSeeds.add(seedArtist);
      if (topArtistNames.length > 1) {
        queries.add('${topArtistNames[1]} ${mood.searchKeywords.last}');
        usedSeeds.add(topArtistNames[1]);
      }
    }

    // Paralel arama çağrıları
    final searchBatches = await Future.wait(
      queries.map(
        (q) => _apiService
            .searchTracks(q, limit: 12, market: market)
            .catchError((_) => <SpotifyTrack>[]),
      ),
    );

    final knownTrackIds = {
      ...taste.topTracks.map((t) => t.id),
      ...taste.recentTracks.map((t) => t.id),
    };
    final favoriteArtistNamesLower =
        taste.topArtists.map((a) => a.name.toLowerCase()).toSet();

    // Arama sonuçlarını ekle
    for (final batch in searchBatches) {
      for (final track in batch) {
        candidateMap.putIfAbsent(track.id, () => track);
      }
    }

    // Keşif oranı düşükse kullanıcının kendi favori parçalarını da havuza kat
    if (discoveryRatio < 0.75) {
      for (final track in [...taste.topTracks, ...taste.recentTracks]) {
        candidateMap.putIfAbsent(track.id, () => track);
      }
    }

    final random = Random();
    final scored = candidateMap.values.map((track) {
      double score = 62.0;
      final reasons = <String>[];

      final isFavoriteArtist = track.artistNames.any(
        (n) => favoriteArtistNamesLower.contains(n.toLowerCase()),
      );
      final isKnownTrack = knownTrackIds.contains(track.id);

      if (isFavoriteArtist) {
        score += 18;
        reasons.add('Favori sanatçınla eşleşti');
      }

      if (isKnownTrack && discoveryRatio < 0.5) {
        score += 10;
        reasons.add('Dinleme geçmişine yakın');
      } else if (!isKnownTrack && discoveryRatio >= 0.5) {
        score += 12;
        reasons.add('Moduna uygun yeni keşif');
      }

      // Enerji tercihine göre popülerlik ve tempo dengesi
      final energyDelta = (mood.targetEnergy - energyLevel).abs();
      score += (1.0 - energyDelta) * 10;

      // Popülerlik katkısı
      score += (track.popularity / 100.0) * 6;

      // Küçük çeşitlilik faktörü
      score += random.nextDouble() * 4;

      if (reasons.isEmpty) {
        reasons.add('${mood.title} ruh haliyle uyumlu');
      }

      final finalScore = score.clamp(68, 99).round();
      return track.copyWith(
        matchScore: finalScore,
        matchReason: reasons.first,
      );
    }).toList();

    scored.sort((a, b) => b.matchScore.compareTo(a.matchScore));

    // Eğer yüksek keşif seçildiyse bilinen parçaları filtrele (yeterli aday varsa)
    final filtered = discoveryRatio > 0.75
        ? scored.where((t) => !knownTrackIds.contains(t.id)).toList()
        : scored;

    final finalTracks = (filtered.length >= 10 ? filtered : scored).take(20).toList();

    return MoodMatchResult(
      moodId: mood.id,
      moodTitle: mood.title,
      tracks: finalTracks,
      usedSeeds: usedSeeds.toSet().toList(),
    );
  }
}

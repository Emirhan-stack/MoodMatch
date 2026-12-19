import 'package:flutter/material.dart';

/// Kullanıcının seçebileceği ruh halleri ve Spotify arama/eşleştirme profilleri.
class MoodProfile {
  final String id;
  final String title;
  final String subtitle;
  final String emoji;
  final Color primaryColor;
  final Color secondaryColor;
  final List<String> searchKeywords;
  final List<String> preferredGenres;
  final double targetEnergy;
  final double targetValence;
  final String playlistDescription;

  const MoodProfile({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.primaryColor,
    required this.secondaryColor,
    required this.searchKeywords,
    required this.preferredGenres,
    required this.targetEnergy,
    required this.targetValence,
    required this.playlistDescription,
  });

  static const List<MoodProfile> presets = [
    MoodProfile(
      id: 'energetic',
      title: 'Enerjik & Mutlu',
      subtitle: 'Pozitif ritimler, yüksek tempo ve motivasyon',
      emoji: '⚡',
      primaryColor: Color(0xFFFF6B35),
      secondaryColor: Color(0xFFFFB627),
      searchKeywords: ['upbeat', 'feel good', 'happy hits', 'dance pop'],
      preferredGenres: ['pop', 'dance', 'funk', 'disco', 'electropop', 'turkish pop'],
      targetEnergy: 0.85,
      targetValence: 0.85,
      playlistDescription: 'MoodMatch ile Enerjik & Mutlu ruh haline göre eşleştirildi.',
    ),
    MoodProfile(
      id: 'focus',
      title: 'Odaklan & Chill',
      subtitle: 'Derin çalışma, lo-fi ve sakin enstrümantaller',
      emoji: '🎧',
      primaryColor: Color(0xFF00B4D8),
      secondaryColor: Color(0xFF48CAE4),
      searchKeywords: ['lofi chill', 'deep focus', 'ambient instrumental', 'study beats'],
      preferredGenres: ['lo-fi', 'chill', 'ambient', 'electronic', 'instrumental', 'jazz'],
      targetEnergy: 0.35,
      targetValence: 0.50,
      playlistDescription: 'MoodMatch ile Odaklan & Chill moduna göre hazırlandı.',
    ),
    MoodProfile(
      id: 'melancholic',
      title: 'Gece & Melankolik',
      subtitle: 'Duygusal vokaller, gece yürüyüşü ve akustik tınılar',
      emoji: '🌙',
      primaryColor: Color(0xFF7B2CBF),
      secondaryColor: Color(0xFFC77DFF),
      searchKeywords: ['late night', 'melancholy indie', 'sad acoustic', 'night drive'],
      preferredGenres: ['indie', 'alternative', 'r-n-b', 'soul', 'turkish rock', 'acoustic'],
      targetEnergy: 0.38,
      targetValence: 0.25,
      playlistDescription: 'MoodMatch ile Gece & Melankolik ruh haline özel seçildi.',
    ),
    MoodProfile(
      id: 'workout',
      title: 'Antrenman & Hype',
      subtitle: 'Yüksek adrenalin, güçlü baslar ve kesintisiz tempo',
      emoji: '🔥',
      primaryColor: Color(0xFFE63946),
      secondaryColor: Color(0xFFFF758F),
      searchKeywords: ['workout hype', 'gym motivation', 'trap energy', 'phonk'],
      preferredGenres: ['hip-hop', 'rap', 'edm', 'rock', 'metal', 'turkish hip hop'],
      targetEnergy: 0.94,
      targetValence: 0.65,
      playlistDescription: 'MoodMatch ile Antrenman & Hype temposu için oluşturuldu.',
    ),
    MoodProfile(
      id: 'romantic',
      title: 'Sıcak & Akustik',
      subtitle: 'Yumuşak geçişler, R&B, soul ve samimi atmosfer',
      emoji: '✨',
      primaryColor: Color(0xFFF72585),
      secondaryColor: Color(0xFFFF9EBB),
      searchKeywords: ['warm acoustic', 'chill rnb', 'romantic soul', 'soft pop'],
      preferredGenres: ['r-n-b', 'soul', 'acoustic', 'indie pop', 'bossa nova', 'jazz'],
      targetEnergy: 0.45,
      targetValence: 0.68,
      playlistDescription: 'MoodMatch ile Sıcak & Akustik atmosferi için derlendi.',
    ),
    MoodProfile(
      id: 'roadtrip',
      title: 'Yolculuk & Keşif',
      subtitle: 'Özgür hissettiren indie, alternatif ve yol şarkıları',
      emoji: '🚗',
      primaryColor: Color(0xFF1DB954),
      secondaryColor: Color(0xFF52E5A8),
      searchKeywords: ['road trip', 'indie road', 'sunset drive', 'alternative hits'],
      preferredGenres: ['indie', 'rock', 'synthpop', 'alternative', 'folk', 'anatolian rock'],
      targetEnergy: 0.70,
      targetValence: 0.72,
      playlistDescription: 'MoodMatch ile Yolculuk & Keşif rotası için eşleştirildi.',
    ),
  ];
}

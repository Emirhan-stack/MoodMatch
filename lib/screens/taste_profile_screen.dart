import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/mood_match_provider.dart';
import '../theme/app_theme.dart';

class TasteProfileScreen extends StatelessWidget {
  const TasteProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<MoodMatchProvider>().tasteProfile;
    if (profile == null) {
      return const Scaffold(body: SizedBox.shrink());
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Müzik Zevki Profilin')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppTheme.cardDark,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: AppTheme.surfaceDark,
                  backgroundImage: profile.user.imageUrl != null
                      ? NetworkImage(profile.user.imageUrl!)
                      : null,
                  child: profile.user.imageUrl == null
                      ? const Icon(Icons.person_rounded, size: 28)
                      : null,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.user.displayName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Hesap: ${profile.user.product.toUpperCase()} • Ülke: ${profile.user.country ?? "-"}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Öne Çıkan Türlerin',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: profile.topGenres
                .map(
                  (genre) => Chip(
                    label: Text(genre),
                    backgroundColor: AppTheme.cardDark,
                    side: BorderSide(
                      color: AppTheme.spotifyGreen.withValues(alpha: 0.35),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 22),
          const Text(
            'En Çok Dinlediğin Sanatçılar',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          ...profile.topArtists.take(10).map(
                (artist) => ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 4),
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.cardDark,
                    backgroundImage: artist.imageUrl != null
                        ? NetworkImage(artist.imageUrl!)
                        : null,
                    child: artist.imageUrl == null
                        ? const Icon(Icons.music_note_rounded)
                        : null,
                  ),
                  title: Text(
                    artist.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    artist.genres.take(3).join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

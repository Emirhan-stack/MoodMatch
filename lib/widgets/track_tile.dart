import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/spotify_models.dart';
import '../theme/app_theme.dart';

class TrackTile extends StatelessWidget {
  final SpotifyTrack track;
  final Color accentColor;
  final VoidCallback? onPlayPressed;

  const TrackTile({
    super.key,
    required this.track,
    required this.accentColor,
    this.onPlayPressed,
  });

  Future<void> _openInSpotify(BuildContext context) async {
    final url = track.externalUrl;
    if (url == null || url.isEmpty) return;
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Spotify bağlantısı açılamadı.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: track.albumImageUrl != null
                ? Image.network(
                    track.albumImageUrl!,
                    width: 58,
                    height: 58,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _placeholderArt(),
                  )
                : _placeholderArt(),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  track.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${track.artistsLabel} • ${track.formattedDuration}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '%${track.matchScore} Uyum',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: accentColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        track.matchReason,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          if (onPlayPressed != null)
            IconButton(
              tooltip: 'Aktif Cihazda Çal',
              onPressed: onPlayPressed,
              icon: Icon(Icons.play_circle_fill_rounded, color: accentColor),
            ),
          IconButton(
            tooltip: "Spotify'da Aç",
            onPressed: () => _openInSpotify(context),
            icon: const Icon(
              Icons.open_in_new_rounded,
              size: 20,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholderArt() {
    return Container(
      width: 58,
      height: 58,
      color: AppTheme.surfaceDark,
      child: Icon(Icons.music_note_rounded, color: accentColor, size: 28),
    );
  }
}

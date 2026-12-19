import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/mood.dart';
import '../models/spotify_models.dart';
import '../providers/mood_match_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/track_tile.dart';

class ResultsScreen extends StatelessWidget {
  final MoodProfile mood;
  final MoodMatchResult result;

  const ResultsScreen({
    super.key,
    required this.mood,
    required this.result,
  });

  Future<void> _savePlaylist(BuildContext context) async {
    final provider = context.read<MoodMatchProvider>();
    final url = await provider.saveCurrentPlaylist();
    if (!context.mounted) return;

    if (url != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Çalma listesi Spotify hesabına kaydedildi!'),
          action: SnackBarAction(
            label: 'Aç',
            onPressed: () {
              launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
            },
          ),
        ),
      );
    } else if (provider.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.errorMessage!)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MoodMatchProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text('${mood.emoji} ${mood.title}'),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(20, 4, 20, 14),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  mood.primaryColor.withValues(alpha: 0.90),
                  mood.secondaryColor.withValues(alpha: 0.78),
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${result.tracks.length} Parça Eşleşti',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Kullanılan sinyaller: ${result.usedSeeds.join(' • ')}',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: FilledButton.icon(
                    onPressed: provider.isSavingPlaylist
                        ? null
                        : () => _savePlaylist(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.black.withValues(alpha: 0.32),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: provider.isSavingPlaylist
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.playlist_add_check_rounded),
                    label: Text(
                      provider.savedPlaylistUrl != null
                          ? 'Spotify Hesabına Kaydedildi ✓'
                          : 'Spotify Çalma Listesi Olarak Kaydet',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              itemCount: result.tracks.length,
              itemBuilder: (context, index) {
                final track = result.tracks[index];
                return TrackTile(
                  track: track,
                  accentColor: mood.primaryColor,
                  onPlayPressed: result.isDemo
                      ? null
                      : () async {
                          final ok =
                              await provider.playTrackOnActiveDevice(track);
                          if (!context.mounted) return;
                          if (!ok && provider.errorMessage != null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(provider.errorMessage!)),
                            );
                          }
                        },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

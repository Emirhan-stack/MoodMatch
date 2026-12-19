import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/mood.dart';
import '../providers/mood_match_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/mood_card.dart';
import 'results_screen.dart';
import 'taste_profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _customTagController = TextEditingController();

  @override
  void dispose() {
    _customTagController.dispose();
    super.dispose();
  }

  Future<void> _onGeneratePressed() async {
    final provider = context.read<MoodMatchProvider>();
    final result = await provider.runMoodMatch(
      customTag: _customTagController.text,
    );
    if (!mounted) return;
    if (result != null) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ResultsScreen(
            mood: provider.selectedMood,
            result: result,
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
    final profile = provider.tasteProfile!;
    final selectedMood = provider.selectedMood;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text(
              'MoodMatch',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 22),
            ),
            if (provider.isDemoMode) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'DEMO',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.amber,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Zevk Profilim',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const TasteProfileScreen(),
                ),
              );
            },
            icon: CircleAvatar(
              radius: 16,
              backgroundColor: AppTheme.cardDark,
              backgroundImage: profile.user.imageUrl != null
                  ? NetworkImage(profile.user.imageUrl!)
                  : null,
              child: profile.user.imageUrl == null
                  ? const Icon(Icons.person_rounded, size: 18)
                  : null,
            ),
          ),
          IconButton(
            tooltip: 'Çıkış Yap',
            onPressed: () => provider.signOut(),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Text(
            'Merhaba, ${profile.user.displayName.split(' ').first} 👋',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Şu an nasıl hissediyorsun? Bir mod seç, Spotify zevkine göre parça eşleştirelim.',
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: MoodProfile.presets.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.05,
            ),
            itemBuilder: (context, index) {
              final mood = MoodProfile.presets[index];
              return MoodCard(
                mood: mood,
                isSelected: mood.id == selectedMood.id,
                onTap: () => provider.selectMood(mood),
              );
            },
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppTheme.surfaceDark,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'İnce Ayar',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                _sliderHeader(
                  'Enerji Seviyesi',
                  '%${(provider.energyLevel * 100).round()}',
                  selectedMood.primaryColor,
                ),
                Slider(
                  value: provider.energyLevel,
                  activeColor: selectedMood.primaryColor,
                  onChanged: provider.setEnergyLevel,
                ),
                const SizedBox(height: 6),
                _sliderHeader(
                  'Keşif vs. Tanıdık',
                  provider.discoveryRatio > 0.65
                      ? 'Yeni Keşifler'
                      : (provider.discoveryRatio < 0.35
                          ? 'Favorilerim'
                          : 'Dengeli'),
                  selectedMood.secondaryColor,
                ),
                Slider(
                  value: provider.discoveryRatio,
                  activeColor: selectedMood.secondaryColor,
                  onChanged: provider.setDiscoveryRatio,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _customTagController,
                  decoration: InputDecoration(
                    hintText: 'İsteğe bağlı anahtar kelime (ör. yağmur, 90s, piyano)',
                    hintStyle: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                    ),
                    filled: true,
                    fillColor: AppTheme.cardDark,
                    prefixIcon: const Icon(Icons.tag_rounded, size: 20),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 58,
            child: FilledButton(
              onPressed: provider.isMatching ? null : _onGeneratePressed,
              style: FilledButton.styleFrom(
                backgroundColor: selectedMood.primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: provider.isMatching
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Ruh Haline Uygun Parçalar Bulunuyor...',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    )
                  : Text(
                      '${selectedMood.emoji}  ${selectedMood.title} Eşleştir',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sliderHeader(String label, String valueText, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13.5, color: AppTheme.textSecondary),
        ),
        Text(
          valueText,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/foundation.dart';

import '../models/mood.dart';
import '../models/spotify_models.dart';
import '../services/demo_data.dart';
import '../services/mood_engine.dart';
import '../services/spotify_api_service.dart';
import '../services/spotify_auth_service.dart';

class MoodMatchProvider extends ChangeNotifier {
  final SpotifyAuthService _authService;
  final SpotifyApiService _apiService;
  final MoodEngine _moodEngine;

  bool isInitializing = true;
  bool isLoading = false;
  bool isMatching = false;
  bool isSavingPlaylist = false;
  bool isDemoMode = false;

  String? errorMessage;
  UserTasteProfile? tasteProfile;
  MoodProfile selectedMood = MoodProfile.presets.first;
  double energyLevel = 0.75;
  double discoveryRatio = 0.50;
  MoodMatchResult? lastResult;
  String? savedPlaylistUrl;

  MoodMatchProvider({
    SpotifyAuthService? authService,
    SpotifyApiService? apiService,
    MoodEngine? moodEngine,
  })  : _authService = authService ?? SpotifyAuthService(),
        _apiService = apiService ??
            SpotifyApiService(authService: authService ?? SpotifyAuthService()),
        _moodEngine = moodEngine ??
            MoodEngine(
              apiService ??
                  SpotifyApiService(
                    authService: authService ?? SpotifyAuthService(),
                  ),
            );

  bool get isAuthenticated => tasteProfile != null;

  Future<void> initialize() async {
    isInitializing = true;
    notifyListeners();
    try {
      final token = await _authService.getValidAccessToken();
      if (token != null) {
        tasteProfile = await _apiService.fetchTasteProfile();
      }
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isInitializing = false;
      notifyListeners();
    }
  }

  Future<bool> signInWithSpotify() async {
    isLoading = true;
    errorMessage = null;
    isDemoMode = false;
    notifyListeners();

    try {
      await _authService.signIn();
      tasteProfile = await _apiService.fetchTasteProfile();
      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void enterDemoMode() {
    isDemoMode = true;
    errorMessage = null;
    tasteProfile = DemoData.demoProfile;
    lastResult = null;
    savedPlaylistUrl = null;
    notifyListeners();
  }

  Future<void> signOut() async {
    await _authService.signOut();
    isDemoMode = false;
    tasteProfile = null;
    lastResult = null;
    savedPlaylistUrl = null;
    errorMessage = null;
    notifyListeners();
  }

  void selectMood(MoodProfile mood) {
    selectedMood = mood;
    energyLevel = mood.targetEnergy;
    notifyListeners();
  }

  void setEnergyLevel(double value) {
    energyLevel = value;
    notifyListeners();
  }

  void setDiscoveryRatio(double value) {
    discoveryRatio = value;
    notifyListeners();
  }

  Future<MoodMatchResult?> runMoodMatch({String? customTag}) async {
    final profile = tasteProfile;
    if (profile == null) return null;

    isMatching = true;
    errorMessage = null;
    savedPlaylistUrl = null;
    notifyListeners();

    try {
      if (isDemoMode) {
        await Future<void>.delayed(const Duration(milliseconds: 500));
        lastResult = DemoData.generateDemoMatches(
          selectedMood,
          customTag: customTag,
        );
      } else {
        lastResult = await _moodEngine.generateMatches(
          mood: selectedMood,
          taste: profile,
          energyLevel: energyLevel,
          discoveryRatio: discoveryRatio,
          customTag: customTag,
        );
      }
      return lastResult;
    } catch (e) {
      errorMessage = e.toString();
      return null;
    } finally {
      isMatching = false;
      notifyListeners();
    }
  }

  Future<String?> saveCurrentPlaylist({String? customName}) async {
    final profile = tasteProfile;
    final result = lastResult;
    if (profile == null || result == null) return null;

    if (isDemoMode) {
      errorMessage =
          'Demo modunda Spotify hesabına kaydetme kapalıdır. Gerçek hesapla giriş yapın.';
      notifyListeners();
      return null;
    }

    isSavingPlaylist = true;
    errorMessage = null;
    notifyListeners();

    try {
      final playlistName = (customName != null && customName.trim().isNotEmpty)
          ? customName.trim()
          : 'MoodMatch • ${selectedMood.emoji} ${selectedMood.title}';

      final url = await _apiService.createMoodPlaylist(
        userId: profile.user.id,
        name: playlistName,
        description: selectedMood.playlistDescription,
        tracks: result.tracks,
      );
      savedPlaylistUrl = url;
      return url;
    } catch (e) {
      errorMessage = e.toString();
      return null;
    } finally {
      isSavingPlaylist = false;
      notifyListeners();
    }
  }

  Future<bool> playTrackOnActiveDevice(SpotifyTrack track) async {
    if (isDemoMode) return false;
    try {
      await _apiService.playTrack(track.uri);
      return true;
    } catch (e) {
      errorMessage =
          'Aktif Spotify cihazı bulunamadı veya Premium gerekiyor: $e';
      notifyListeners();
      return false;
    }
  }
}

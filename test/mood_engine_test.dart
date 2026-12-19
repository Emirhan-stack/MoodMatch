import 'package:flutter_test/flutter_test.dart';
import 'package:moodmatch_spotify/models/mood.dart';
import 'package:moodmatch_spotify/services/demo_data.dart';

void main() {
  test('MoodProfile presets are defined and non-empty', () {
    expect(MoodProfile.presets.length, greaterThanOrEqualTo(6));
    for (final mood in MoodProfile.presets) {
      expect(mood.id, isNotEmpty);
      expect(mood.searchKeywords, isNotEmpty);
      expect(mood.preferredGenres, isNotEmpty);
    }
  });

  test('DemoData returns scored tracks for selected mood', () {
    final mood = MoodProfile.presets.first;
    final result = DemoData.generateDemoMatches(mood, customTag: 'synth');

    expect(result.isDemo, isTrue);
    expect(result.tracks, isNotEmpty);
    expect(result.usedSeeds, contains('synth'));
    for (final track in result.tracks) {
      expect(track.matchScore, inInclusiveRange(0, 100));
    }
  });
}

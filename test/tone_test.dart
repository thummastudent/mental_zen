import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:mental_zen/models/journal_entry.dart';
import 'package:mental_zen/services/tone_service.dart';

JournalEntry makeEntry(String text, String? tone, double? score, String? conf) {
  return JournalEntry(
    id: 'e1',
    text: text,
    mood: 3,
    tags: const [],
    createdAt: DateTime(2026, 12, 13),
    aiTone: tone,
    aiScore: score,
    aiConfidence: conf,
  );
}

void main() {
  test('high confidence shows the AI tone', () {
    final entry = makeEntry('great, another exam', 'negative', -0.6, 'high');
    expect(ToneService.getToneText(entry),
        'Tone: negative (high confidence, score: -0.60)');
  });

  test('low confidence shows the baseline with not sure', () {
    final entry = makeEntry('had a great day', 'neutral', 0.2, 'low');
    expect(ToneService.getToneText(entry),
        'Tone: positive (low confidence, not sure)');
  });

  test('offline entry with no tone yet still shows the baseline', () {
    final entry = makeEntry('i feel sad', null, null, null);
    expect(ToneService.getToneText(entry),
        'Tone: negative (low confidence, not sure)');
  });

  test('app and cloud function use the same word list', () {
    final data = jsonDecode(File('functions/words.json').readAsStringSync());
    expect(ToneService.happyWords, data['happy']);
    expect(ToneService.sadWords, data['sad']);
  });
}

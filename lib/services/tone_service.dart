import '../models/journal_entry.dart';

class ToneService {
  static const happyWords = [
    'happy', 'great', 'good', 'fun', 'love', 'loved', 'excited', 'proud',
    'calm', 'relaxed', 'amazing', 'awesome', 'best', 'better', 'enjoyed',
    'nice', 'laughed', 'thankful', 'grateful', 'relieved',
  ];

  static const sadWords = [
    'sad', 'bad', 'tired', 'stressed', 'anxious', 'angry', 'awful',
    'terrible', 'hate', 'hated', 'worst', 'worse', 'lonely', 'upset',
    'worried', 'cried', 'failed', 'exhausted', 'overwhelmed', 'hopeless',
  ];

  static String getBaselineTone(String text) {
    final list = text.toLowerCase().split(RegExp('[^a-z]+'));
    int happy = 0;
    int sad = 0;

    for (int i = 0; i < list.length; i++) {
      if (happyWords.contains(list[i])) {
        happy = happy + 1;
      }
      if (sadWords.contains(list[i])) {
        sad = sad + 1;
      }
    }

    if (happy > sad) {
      return 'positive';
    }
    if (sad > happy) {
      return 'negative';
    }
    return 'neutral';
  }

  static String getToneText(JournalEntry entry) {
    if (entry.aiTone != null && entry.aiConfidence == 'high') {
      final score = entry.aiScore ?? 0;
      return 'Tone: ${entry.aiTone} (high confidence, score: ${score.toStringAsFixed(2)})';
    }

    final baseline = entry.baselineTone ?? getBaselineTone(entry.text);
    return 'Tone: $baseline (low confidence, not sure)';
  }
}

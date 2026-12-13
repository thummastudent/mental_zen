// todo: Implement JournalEntry model matching users/{uid}/entries/{entryId}
// Fields: id, text, mood (1-5), tags, photoUrl, createdAt, aiTone, aiScore, aiConfidence, baselineTone
class JournalEntry {
  final String id;
  final String text;
  final int mood;
  final List<String> tags;
  final String? photoUrl;
  final DateTime createdAt;
  final String? aiTone;
  final double? aiScore;
  final String? aiConfidence;
  final String? baselineTone;

  const JournalEntry({
    required this.id,
    required this.text,
    required this.mood,
    required this.tags,
    this.photoUrl,
    required this.createdAt,
    this.aiTone,
    this.aiScore,
    this.aiConfidence,
    this.baselineTone,
  });
}

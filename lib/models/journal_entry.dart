import 'package:cloud_firestore/cloud_firestore.dart';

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

  factory JournalEntry.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return JournalEntry(
      id: doc.id,
      text: data['text'] as String? ?? '',
      mood: (data['mood'] as num?)?.toInt() ?? 3,
      tags: List<String>.from(data['tags'] ?? const []),
      photoUrl: data['photoUrl'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      aiTone: data['aiTone'] as String?,
      aiScore: (data['aiScore'] as num?)?.toDouble(),
      aiConfidence: data['aiConfidence'] as String?,
      baselineTone: data['baselineTone'] as String?,
    );
  }

  Map<String, dynamic> toClientMap() => {
        'text': text,
        'mood': mood,
        'tags': tags,
        'photoUrl': photoUrl,
        'createdAt': Timestamp.fromDate(createdAt),
      };
}

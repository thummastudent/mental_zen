import 'package:cloud_firestore/cloud_firestore.dart';

class WeeklyInsight {
  final String id;
  final DateTime weekStart;
  final double avgMood;
  final List<String> topTags;
  final String summary;
  final String? prompt;

  const WeeklyInsight({
    required this.id,
    required this.weekStart,
    required this.avgMood,
    required this.topTags,
    required this.summary,
    this.prompt,
  });

  factory WeeklyInsight.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return WeeklyInsight(
      id: doc.id,
      weekStart: (data['weekStart'] as Timestamp?)?.toDate() ?? DateTime.now(),
      avgMood: (data['avgMood'] as num?)?.toDouble() ?? 0.0,
      topTags: List<String>.from(data['topTags'] ?? const []),
      summary: data['summary'] as String? ?? '',
      prompt: data['prompt'] as String?,
    );
  }
}

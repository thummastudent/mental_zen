// todo: Implement WeeklyInsight model matching users/{uid}/insights/{insightId}
// Fields: id, weekStart, avgMood, topTags, summary
class WeeklyInsight {
  final String id;
  final DateTime weekStart;
  final double avgMood;
  final List<String> topTags;
  final String summary;

  const WeeklyInsight({
    required this.id,
    required this.weekStart,
    required this.avgMood,
    required this.topTags,
    required this.summary,
  });
}

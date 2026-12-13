import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/weekly_insight.dart';
import '../../services/firestore_service.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('Weekly Insights')),
      body: StreamBuilder<List<WeeklyInsight>>(
        stream: FirestoreService().streamInsights(uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final insights = snapshot.data ?? [];
          if (insights.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Not enough data yet. Keep journaling to unlock weekly insights.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: insights.length,
            itemBuilder: (context, index) {
              final insight = insights[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Week of ${DateFormat.MMMd().format(insight.weekStart)}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                          'Average Mood: ${insight.avgMood.toStringAsFixed(1)} / 5'),
                      if (insight.topTags.isNotEmpty)
                        Text('Top Tags: ${insight.topTags.join(', ')}'),
                      const SizedBox(height: 8),
                      Text(insight.summary),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

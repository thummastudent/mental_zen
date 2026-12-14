import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/weekly_insight.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  static const String fixedPrompt =
      'What is one thing from this week you want to remember?';

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('Insights')),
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
                  'Not enough data yet. Keep journaling to unlock weekly insights.\n\n$fixedPrompt',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final latest = insights.first;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Week of ${DateFormat.MMMd().format(latest.weekStart)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: AppTheme.wireframeBox(context),
                child: Text(
                  'Avg mood this week: ${latest.avgMood.toStringAsFixed(1)}',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: AppTheme.wireframeBox(context),
                child: Text(
                  'Top tags: ${latest.topTags.isEmpty ? 'None yet' : latest.topTags.join(', ')}',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 80),
                padding: const EdgeInsets.all(14),
                decoration: AppTheme.wireframeBox(context),
                child: Text(
                  latest.summary,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: AppTheme.wireframeBox(context),
                child: Text(
                  'Think about it: ${latest.prompt ?? fixedPrompt}',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'These are simple patterns from your moods and tags. They are not a diagnosis or medical advice.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          );
        },
      ),
    );
  }
}

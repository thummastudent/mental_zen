import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../models/journal_entry.dart';
import '../../services/firestore_service.dart';
import '../insights/insights_screen.dart';

class TrendsScreen extends StatefulWidget {
  const TrendsScreen({super.key});

  @override
  State<TrendsScreen> createState() => _TrendsScreenState();
}

class _TrendsScreenState extends State<TrendsScreen> {
  final FirestoreService _firestore = FirestoreService();
  DateTime _focusedDay = DateTime.now();

  Map<DateTime, int> _buildMoodByDay(List<JournalEntry> entries) {
    final map = <DateTime, List<int>>{};
    for (final e in entries) {
      final key = DateTime(e.createdAt.year, e.createdAt.month, e.createdAt.day);
      map.putIfAbsent(key, () => []).add(e.mood);
    }
    return map.map((day, moods) => MapEntry(
          day,
          (moods.reduce((a, b) => a + b) / moods.length).round(),
        ));
  }

  List<FlSpot> _buildWeeklySpots(List<JournalEntry> entries) {
    final now = DateTime.now();
    final spots = <FlSpot>[];
    for (int i = 6; i >= 0; i--) {
      final day =
          DateTime(now.year, now.month, now.day).subtract(Duration(days: i));
      final dayMoods = entries
          .where((e) =>
              e.createdAt.year == day.year &&
              e.createdAt.month == day.month &&
              e.createdAt.day == day.day)
          .map((e) => e.mood)
          .toList();
      if (dayMoods.isNotEmpty) {
        final avg = dayMoods.reduce((a, b) => a + b) / dayMoods.length;
        spots.add(FlSpot((6 - i).toDouble(), avg));
      }
    }
    return spots;
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(title: const Text('Trends')),
      body: StreamBuilder<List<JournalEntry>>(
        stream: _firestore.streamEntries(uid),
        builder: (context, snapshot) {
          final entries = snapshot.data ?? [];
          final moodByDay = _buildMoodByDay(entries);
          final spots = _buildWeeklySpots(entries);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: TableCalendar(
                    firstDay: DateTime.utc(2024, 1, 1),
                    lastDay: DateTime.utc(2030, 12, 31),
                    focusedDay: _focusedDay,
                    headerStyle: const HeaderStyle(formatButtonVisible: false),
                    onPageChanged: (d) => _focusedDay = d,
                    eventLoader: (day) {
                      final key = DateTime(day.year, day.month, day.day);
                      return moodByDay.containsKey(key) ? [moodByDay[key]!] : [];
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Weekly Mood Trend',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 200,
                        child: spots.isEmpty
                            ? const Center(
                                child: Text('No entries logged this week'))
                            : LineChart(
                                LineChartData(
                                  minY: 1,
                                  maxY: 5,
                                  minX: 0,
                                  maxX: 6,
                                  titlesData: FlTitlesData(
                                    topTitles: const AxisTitles(
                                      sideTitles: SideTitles(showTitles: false),
                                    ),
                                    rightTitles: const AxisTitles(
                                      sideTitles: SideTitles(showTitles: false),
                                    ),
                                    leftTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        interval: 1,
                                        reservedSize: 28,
                                        getTitlesWidget: (val, _) =>
                                            Text('${val.toInt()}'),
                                      ),
                                    ),
                                    bottomTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        interval: 1,
                                        getTitlesWidget: (val, _) {
                                          final day = now.subtract(
                                              Duration(days: 6 - val.toInt()));
                                          return Text(
                                            DateFormat.E().format(day),
                                            style: const TextStyle(fontSize: 11),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                  lineBarsData: [
                                    LineChartBarData(
                                      spots: spots,
                                      isCurved: true,
                                      barWidth: 3,
                                      dotData: const FlDotData(show: true),
                                    ),
                                  ],
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const InsightsScreen()),
                ),
                icon: const Icon(Icons.auto_awesome),
                label: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Text('Open Weekly Insights'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

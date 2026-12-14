import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../models/journal_entry.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../insights/insights_screen.dart';

class TrendsScreen extends StatefulWidget {
  const TrendsScreen({super.key});

  @override
  State<TrendsScreen> createState() => _TrendsScreenState();
}

class _TrendsScreenState extends State<TrendsScreen> {
  final FirestoreService _firestore = FirestoreService();
  DateTime _focusedDay = DateTime.now();

  Color _moodColor(int mood) {
    switch (mood) {
      case 1:
        return const Color(0xFFE57373);
      case 2:
        return const Color(0xFFFFB74D);
      case 3:
        return const Color(0xFFFFD54F);
      case 4:
        return const Color(0xFF81C784);
      case 5:
      default:
        return AppTheme.primaryBlue;
    }
  }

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
              Container(
                padding: const EdgeInsets.all(10),
                decoration: AppTheme.wireframeBox(context),
                child: TableCalendar(
                  firstDay: DateTime.utc(2024, 1, 1),
                  lastDay: DateTime.utc(2030, 12, 31),
                  focusedDay: _focusedDay,
                  headerStyle: const HeaderStyle(formatButtonVisible: false),
                  onPageChanged: (d) => _focusedDay = d,
                  calendarBuilders: CalendarBuilders(
                    defaultBuilder: (context, day, focusedDay) {
                      final key = DateTime(day.year, day.month, day.day);
                      final mood = moodByDay[key];
                      if (mood == null) return null;
                      return Container(
                        margin: const EdgeInsets.all(4),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _moodColor(mood),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${day.day}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: AppTheme.wireframeBox(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Weekly mood line chart',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            )),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 190,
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
                                    color: AppTheme.primaryBlue,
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
              const SizedBox(height: 18),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const InsightsScreen()),
                  ),
                  child: const Text('View Insights'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

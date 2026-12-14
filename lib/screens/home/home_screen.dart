import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../models/journal_entry.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../entries/entry_detail_screen.dart';
import '../entries/new_entry_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirestoreService _firestore = FirestoreService();
  int _selectedMood = 3;

  int _calculateStreak(List<JournalEntry> entries) {
    if (entries.isEmpty) return 0;
    final uniqueDays = entries
        .map((e) => DateTime(e.createdAt.year, e.createdAt.month, e.createdAt.day))
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));

    final today = DateTime.now();
    var checkDay = DateTime(today.year, today.month, today.day);
    if (uniqueDays.first != checkDay) {
      checkDay = checkDay.subtract(const Duration(days: 1));
      if (uniqueDays.first != checkDay) return 0;
    }

    int streak = 0;
    for (final day in uniqueDays) {
      if (day == checkDay) {
        streak++;
        checkDay = checkDay.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: StreamBuilder<List<JournalEntry>>(
        stream: _firestore.streamEntries(uid),
        builder: (context, snapshot) {
          final entries = snapshot.data ?? [];
          final streak = _calculateStreak(entries);
          final lastEntry = entries.isNotEmpty ? entries.first : null;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'How are you today?',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
              ),
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: AppTheme.wireframeBox(context),
                child: Row(
                  children: [
                    Text(
                      'Mood',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(5, (index) {
                          final mood = index + 1;
                          final selected = _selectedMood == mood;
                          return InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: () => setState(() => _selectedMood = mood),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppTheme.primaryBlue
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '$mood',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: selected ? Colors.white : null,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Streak: $streak ${streak == 1 ? 'day' : 'days'}',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 14),
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: lastEntry == null
                    ? null
                    : () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EntryDetailScreen(entry: lastEntry),
                          ),
                        ),
                child: Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(minHeight: 110),
                  padding: const EdgeInsets.all(14),
                  decoration: AppTheme.wireframeBox(context),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Last entry preview',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        lastEntry?.text ?? 'No entries yet. Tap + New Entry to begin.',
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            NewEntryScreen(initialMood: _selectedMood),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('New Entry'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

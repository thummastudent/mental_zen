import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/journal_entry.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';
import '../entries/entry_detail_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final FirestoreService _firestore = FirestoreService();
  String _searchQuery = '';
  int? _selectedMood;
  String? _selectedTag;

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search entries',
              ),
              onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: AppTheme.wireframeBox(context),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Text('Filter: ', style: Theme.of(context).textTheme.bodySmall),
                  if (_selectedMood != null || _selectedTag != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ActionChip(
                        label: const Text('Clear'),
                        onPressed: () => setState(() {
                          _selectedMood = null;
                          _selectedTag = null;
                        }),
                      ),
                    ),
                  for (int m = 1; m <= 5; m++)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: FilterChip(
                        label: Text('Mood $m'),
                        selected: _selectedMood == m,
                        selectedColor:
                            AppTheme.primaryBlue.withValues(alpha: 0.2),
                        onSelected: (sel) =>
                            setState(() => _selectedMood = sel ? m : null),
                      ),
                    ),
                  for (final tag in ['sleep', 'school', 'gym', 'friends'])
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: FilterChip(
                        label: Text(tag),
                        selected: _selectedTag == tag,
                        selectedColor:
                            AppTheme.primaryBlue.withValues(alpha: 0.2),
                        onSelected: (sel) =>
                            setState(() => _selectedTag = sel ? tag : null),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: StreamBuilder<List<JournalEntry>>(
              stream: _firestore.streamEntries(uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final allEntries = snapshot.data ?? [];
                if (allEntries.isEmpty) {
                  return const Center(child: Text('No entries yet'));
                }

                final filtered = allEntries.where((entry) {
                  final matchesSearch = _searchQuery.isEmpty ||
                      entry.text.toLowerCase().contains(_searchQuery);
                  final matchesMood =
                      _selectedMood == null || entry.mood == _selectedMood;
                  final matchesTag =
                      _selectedTag == null || entry.tags.contains(_selectedTag);
                  return matchesSearch && matchesMood && matchesTag;
                }).toList();

                if (filtered.isEmpty) {
                  return const Center(child: Text('No matching entries found'));
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final entry = filtered[index];
                    final date = DateFormat.MMMd().format(entry.createdAt);
                    final firstTag =
                        entry.tags.isNotEmpty ? '  ${entry.tags.first}' : '';
                    return InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EntryDetailScreen(entry: entry),
                        ),
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: AppTheme.wireframeBox(context),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$date  Mood ${entry.mood}$firstTag',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              entry.text,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

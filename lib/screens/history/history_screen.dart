import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/journal_entry.dart';
import '../../services/firestore_service.dart';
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
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search journal entries...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                for (int m = 1; m <= 5; m++)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text('Mood $m'),
                      selected: _selectedMood == m,
                      onSelected: (sel) =>
                          setState(() => _selectedMood = sel ? m : null),
                    ),
                  ),
                for (final tag in ['sleep', 'school', 'gym', 'friends'])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text('#$tag'),
                      selected: _selectedTag == tag,
                      onSelected: (sel) =>
                          setState(() => _selectedTag = sel ? tag : null),
                    ),
                  ),
              ],
            ),
          ),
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

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final entry = filtered[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text(
                          entry.text,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          '${DateFormat.MMMd().format(entry.createdAt)} • Mood ${entry.mood}/5',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EntryDetailScreen(entry: entry),
                          ),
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

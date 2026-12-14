import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/journal_entry.dart';
import '../../services/firestore_service.dart';
import '../../services/storage_service.dart';
import '../../theme/app_theme.dart';
import 'new_entry_screen.dart';

class EntryDetailScreen extends StatelessWidget {
  final JournalEntry entry;

  const EntryDetailScreen({super.key, required this.entry});

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Entry?'),
        content: const Text(
          'This entry and any attached photo will be permanently deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    if (entry.photoUrl != null) {
      await StorageService().deletePhotoByUrl(entry.photoUrl!);
    }
    await FirestoreService().deleteEntry(uid: uid, entryId: entry.id);
    if (context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat.yMMMd().add_jm().format(entry.createdAt);
    final toneLabel = entry.aiTone ?? entry.baselineTone ?? 'Pending';
    final confidence = entry.aiConfidence ?? 'not sure';
    final scoreText =
        entry.aiScore != null ? ', score: ${entry.aiScore!.toStringAsFixed(2)}' : '';

    return Scaffold(
      appBar: AppBar(title: const Text('Entry Detail')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 120),
            padding: const EdgeInsets.all(14),
            decoration: AppTheme.wireframeBox(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(dateStr, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 8),
                Text(entry.text, style: Theme.of(context).textTheme.bodyLarge),
                if (entry.photoUrl != null) ...[
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(entry.photoUrl!, fit: BoxFit.cover),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Mood: ${entry.mood}',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'Tags: ${entry.tags.isEmpty ? 'None' : entry.tags.join(', ')}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: AppTheme.wireframeBox(context),
            child: Text(
              'Tone: $toneLabel ($confidence$scoreText)',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: 18),
          Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: 140,
              child: FilledButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => NewEntryScreen(existingEntry: entry),
                  ),
                ),
                child: const Text('Edit'),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: 140,
              child: FilledButton(
                onPressed: () => _confirmDelete(context),
                child: const Text('Delete'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

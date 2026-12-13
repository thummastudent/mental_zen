import 'package:flutter/material.dart';

// todo:Implement Entry Detail screen (full entry, user mood, AI tone label/confidence/score, Edit/Delete)
class EntryDetailScreen extends StatelessWidget {
  const EntryDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Entry Detail')),
      body: const Center(child: Text('Entry Detail Screen (Commit 7)')),
    );
  }
}

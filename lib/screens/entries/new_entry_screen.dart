import 'package:flutter/material.dart';

// todo: Implement New Entry screen (non-empty validation, mood slider, tag chips, photo picker/progress, Save)
class NewEntryScreen extends StatelessWidget {
  const NewEntryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Entry')),
      body: const Center(child: Text('New Entry Screen (Commit 6)')),
    );
  }
}

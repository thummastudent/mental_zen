import 'package:flutter/material.dart';

// todo: Implement Insights screen displaying weekly insights (or "Not enough data yet")
class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Weekly Insights')),
      body: const Center(child: Text('Insights Screen (Commit 9)')),
    );
  }
}

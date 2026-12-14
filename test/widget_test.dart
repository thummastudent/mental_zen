import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:mental_zen/models/journal_entry.dart';
import 'package:mental_zen/providers/auth_provider.dart';
import 'package:mental_zen/screens/auth/login_signup_screen.dart';
import 'package:mental_zen/screens/entries/new_entry_screen.dart';

void main() {
  testWidgets('LoginSignupScreen validates invalid email and short password',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthProvider(),
        child: const MaterialApp(home: LoginSignupScreen()),
      ),
    );

    await tester.tap(find.text('Log In'));
    await tester.pump();

    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);
  });

  testWidgets('NewEntryScreen blocks saving an empty entry',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: NewEntryScreen()),
    );

    await tester.tap(find.text('Save'));
    await tester.pump();

    expect(find.text('Entry cannot be empty.'), findsOneWidget);
  });

  test('JournalEntry.toClientMap excludes server-written AI fields', () {
    final entry = JournalEntry(
      id: 'e1',
      text: 'Had a good gym session',
      mood: 4,
      tags: ['gym'],
      createdAt: DateTime(2026, 12, 13),
      aiTone: 'positive',
      aiScore: 0.9,
      aiConfidence: 'high',
      baselineTone: 'positive',
    );

    final map = entry.toClientMap();
    expect(map['text'], 'Had a good gym session');
    expect(map['mood'], 4);
    expect(map['tags'], ['gym']);
    expect(map.containsKey('aiTone'), isFalse);
    expect(map.containsKey('aiScore'), isFalse);
    expect(map.containsKey('aiConfidence'), isFalse);
    expect(map.containsKey('baselineTone'), isFalse);
  });
}

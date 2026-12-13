import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'theme/app_theme.dart';
import 'widgets/auth_gate.dart';
// todo: Import MainShell, NewEntryScreen, EntryDetailScreen, InsightsScreen
// todo: Import cloud_firestore and enable offline persistence

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // TODO (Setup): Run `flutterfire configure` and pass DefaultFirebaseOptions.currentPlatform
  await Firebase.initializeApp();

  // todo: enable Firestore offline persistence here

  runApp(const MentalZenApp());
}

class MentalZenApp extends StatelessWidget {
  const MentalZenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: 'Mental Zen',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            home: const AuthGate(),
            // todo: Add named routes for /new-entry, /entry-detail, /insights
          );
        },
      ),
    );
  }
}

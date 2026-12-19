import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/mood_match_provider.dart';
import '../screens/home_screen.dart';
import '../screens/login_screen.dart';
import '../theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MoodMatchApp());
}

class MoodMatchApp extends StatelessWidget {
  const MoodMatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MoodMatchProvider()..initialize(),
      child: MaterialApp(
        title: 'MoodMatch for Spotify',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const _RootGate(),
      ),
    );
  }
}

class _RootGate extends StatelessWidget {
  const _RootGate();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MoodMatchProvider>();

    if (provider.isInitializing) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppTheme.spotifyGreen),
        ),
      );
    }

    return provider.isAuthenticated ? const HomeScreen() : const LoginScreen();
  }
}

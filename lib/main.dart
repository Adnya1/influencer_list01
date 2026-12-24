import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'repositories/auth_repository.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
  url: const String.fromEnvironment('SUPABASE_URL'),
  publishableKey: const String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  ),
);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Influencer Tracker',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5B1AE8)),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

// Session hai to Home, nahi to Auth screen
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = AuthRepository();
    return StreamBuilder<AuthState>(
      stream: repo.authChanges,
      builder: (context, snapshot) {
        final session = snapshot.data?.session ?? repo.currentSession;
        return session == null ? const AuthScreen() : const HomeScreen();
      },
    );
  }
}
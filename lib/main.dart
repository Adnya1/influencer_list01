import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'list_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://cynnmakuqzorqlccnxxa.supabase.co',
    publishableKey: 'sb_publishable_31bIxavutAfT5dlUWIc_kg_2PNPciyD',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Influencer Tracker',
      // Rang sirf yahan; baaki jagah Theme.of(context)
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5B1AE8)),
        useMaterial3: true,
      ),
      home: const ListScreen(),
    );
  }
}
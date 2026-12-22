import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://cynnmakuqzorqlccnxxa.supabase.co',
    publishableKey: 'sb_publishable_31bIxavutAfT5dlUWIc_kg_2PNPciyD',
  );
  runApp(MyApp());
}
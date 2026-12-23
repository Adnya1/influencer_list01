import 'package:supabase_flutter/supabase_flutter.dart';
import '../model/profile.dart';

class ProfileRepository {
  ProfileRepository([SupabaseClient? client])
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<List<Profile>> fetchAll() async {
    final rows = await _client
        .from('profiles')
        .select()
        .order('full_name')
        .timeout(const Duration(seconds: 10));
    return rows.map(Profile.fromMap).toList();
  }
}
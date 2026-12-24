import 'package:supabase_flutter/supabase_flutter.dart';
import '../model/profile.dart';

class AuthRepository {
  AuthRepository([SupabaseClient? client])
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  // Emits whenever the user logs in or out (auth gate listens to this)
  Stream<AuthState> get authChanges => _client.auth.onAuthStateChange;

  Session? get currentSession => _client.auth.currentSession;

  Future<void> signUp({
    required String fullName,
    required String email,
    required String password,
    required String role,
  }) async {
    final res = await _client.auth.signUp(email: email, password: password);
    final user = res.user;
    if (user == null) throw Exception('Sign up failed');

    // Create the profiles row (RLS: id must equal auth.uid())
    await _client.from('profiles').insert({
      'id': user.id,
      'full_name': fullName,
      'role': role,
    });
  }

  Future<void> signIn(String email, String password) async {
    await _client.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> signOut() => _client.auth.signOut();

  // Logged-in user's own profile (name + role)
  Future<Profile> myProfile() async {
    final id = _client.auth.currentUser!.id;
    final row = await _client
        .from('profiles')
        .select()
        .eq('id', id)
        .single()
        .timeout(const Duration(seconds: 10));
    return Profile.fromMap(row);
  }
}
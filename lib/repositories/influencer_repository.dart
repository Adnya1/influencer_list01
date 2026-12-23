import 'package:supabase_flutter/supabase_flutter.dart';
import '../model/influencer.dart';

class InfluencerRepository {
  InfluencerRepository([SupabaseClient? client])
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;
  static const _table = 'influencers';
  static const _timeout = Duration(seconds: 10);

  Future<List<Influencer>> fetchAll() async {
    final rows = await _client
        .from(_table)
        .select()
        .order('followers', ascending: false)
        .timeout(_timeout);
    return rows.map(Influencer.fromMap).toList();
  }

  Future<void> add(Influencer influencer) async {
    await _client.from(_table).insert(influencer.toMap()).timeout(_timeout);
  }

  Future<Influencer> update(Influencer influencer) async {
    final row = await _client
        .from(_table)
        .update(influencer.toMap())
        .eq('id', influencer.id)
        .select()
        .single()
        .timeout(_timeout);
    return Influencer.fromMap(row);
  }

  // Updates only the contacted column
  Future<void> setContacted(int id, bool value) async {
    await _client
        .from(_table)
        .update({'contacted': value})
        .eq('id', id)
        .timeout(_timeout);
  }

  Future<void> delete(int id) async {
    await _client.from(_table).delete().eq('id', id).timeout(_timeout);
  }
}
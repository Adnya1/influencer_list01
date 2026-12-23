import 'package:supabase_flutter/supabase_flutter.dart';
import '../model/campaign.dart';

class CampaignRepository {
  CampaignRepository([SupabaseClient? client])
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;
  static const _table = 'campaigns';
  static const _timeout = Duration(seconds: 10);

  // influencers(count) gives the influencer count per campaign
  Future<List<Campaign>> fetchAll() async {
    final rows = await _client
        .from(_table)
        .select('*, influencers(count)')
        .order('created_at', ascending: false)
        .timeout(_timeout);
    return rows.map(Campaign.fromMap).toList();
  }

  // Dropdown ke liye (id + name), bina count
  Future<List<Campaign>> fetchActive() async {
    final rows = await _client
        .from(_table)
        .select()
        .eq('status', 'active')
        .timeout(_timeout);
    return rows.map(Campaign.fromMap).toList();
  }

  Future<void> add(Campaign c) async {
    await _client.from(_table).insert(c.toMap()).timeout(_timeout);
  }

  Future<void> update(Campaign c) async {
    await _client.from(_table).update(c.toMap()).eq('id', c.id).timeout(_timeout);
  }
}
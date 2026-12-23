import 'package:supabase_flutter/supabase_flutter.dart';
import '../model/influencer.dart';

class InfluencerRepository {
  InfluencerRepository([SupabaseClient? client])
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;
  static const _table = 'influencers';
  static const _timeout = Duration(seconds: 10);

  // Join: campaign name + assigned member name
  static const _select =
      '*, campaigns(name), assignee:profiles!assigned_to(full_name)';

  String get myId => _client.auth.currentUser!.id;

  Future<List<Influencer>> fetch({
    String search = '',
    String? status,
    String? platform,
    bool assignedToMe = false,
  }) async {
    var query = _client.from(_table).select(_select);

    if (search.trim().isNotEmpty) query = query.ilike('name', '%${search.trim()}%');
    if (status != null) query = query.eq('status', status);
    if (platform != null) query = query.eq('platform', platform);
    if (assignedToMe) query = query.eq('assigned_to', myId);

    final rows = await query
        .order('followers', ascending: false)
        .timeout(_timeout);
    return rows.map(Influencer.fromMap).toList();
  }

  Future<void> add(Influencer i) async {
    await _client.from(_table).insert(i.toMap()).timeout(_timeout);
  }

  Future<void> update(Influencer i) async {
    await _client.from(_table).update(i.toMap()).eq('id', i.id).timeout(_timeout);
  }

  Future<void> setStatus(int id, String status) async {
    await _client
        .from(_table)
        .update({'status': status})
        .eq('id', id)
        .timeout(_timeout);
  }
    Future<Influencer> fetchOne(int id) async {
    final row = await _client
        .from(_table)
        .select(_select)
        .eq('id', id)
        .single()
        .timeout(_timeout);
    return Influencer.fromMap(row);
  }

  Future<void> delete(int id) async {
    await _client.from(_table).delete().eq('id', id).timeout(_timeout);
  }
}
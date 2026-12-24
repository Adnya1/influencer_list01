import 'package:supabase_flutter/supabase_flutter.dart';
import '../model/outreach_log.dart';

class OutreachLogRepository {
  OutreachLogRepository([SupabaseClient? client])
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;
  static const _table = 'outreach_logs';

  String get myId => _client.auth.currentUser!.id;

  // Live stream (Realtime websocket): new messages appear without refresh
Stream<List<OutreachLog>> watch(int influencerId) {
  return _client
      .from(_table)
      .stream(primaryKey: ['id'])
      .eq('influencer_id', influencerId)
      .map((rows) {
        final list = rows.map(OutreachLog.fromMap).toList();
        list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        return list;
      });
}

  // author_id is filled by the database (default auth.uid())
  Future<void> post(int influencerId, String message) async {
    await _client
        .from(_table)
        .insert({'influencer_id': influencerId, 'message': message})
        .timeout(const Duration(seconds: 10));
  }

  Future<void> delete(int id) async {
    await _client.from(_table).delete().eq('id', id);
  }
}
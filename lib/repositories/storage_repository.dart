import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

class StorageRepository {
  StorageRepository([SupabaseClient? client])
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;
  static const _bucket = 'media_kits';

  // Uploads the file and returns its PATH (bucket is private)
  Future<String> upload(File file) async {
    final userId = _client.auth.currentUser!.id;
    final ext = file.path.split('.').last;
    final path = '$userId/${DateTime.now().millisecondsSinceEpoch}.$ext';

    await _client.storage.from(_bucket).upload(path, file);
    return path;
  }

  // Temporary link (1 hour) for showing a private file
  Future<String> signedUrl(String path) {
    return _client.storage.from(_bucket).createSignedUrl(path, 3600);
  }
}
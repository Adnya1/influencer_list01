import 'package:flutter/material.dart';
import '../core/error_message.dart';
import '../model/influencer.dart';
import '../model/profile.dart';
import '../repositories/auth_repository.dart';
import '../repositories/influencer_repository.dart';
import 'campaigns_screen.dart';
import 'influencer_detail_screen.dart';
import 'influencer_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _repo = InfluencerRepository();
  final _auth = AuthRepository();
  late final Future<Profile> _me = _auth.myProfile();
  final _searchCtrl = TextEditingController();

  String? _status;
  String? _platform;
  bool _mine = false;
  late Future<List<Influencer>> _future = _load();

  Future<List<Influencer>> _load() => _repo.fetch(
        search: _searchCtrl.text,
        status: _status,
        platform: _platform,
        assignedToMe: _mine,
      );

 void _reload() {
  setState(() {
    _future = _load();
  });
}

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // Status badge: icon + text, not colour alone
  IconData _icon(String s) => switch (s) {
        'discovered' => Icons.search,
        'contacted' => Icons.mark_email_read,
        'negotiating' => Icons.handshake,
        'approved' => Icons.check_circle,
        'rejected' => Icons.cancel,
        _ => Icons.help_outline,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Influencer Pipeline'),
        actions: [
          FutureBuilder<Profile>(
            future: _me,
            builder: (context, snap) => IconButton(
              icon: const Icon(Icons.campaign),
              tooltip: 'Campaigns',
              onPressed: snap.hasData
                  ? () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              CampaignsScreen(isManager: snap.data!.isManager),
                        ),
                      )
                  : null,
            ),
          ),
          IconButton(
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
          IconButton(
            onPressed: _auth.signOut,
            icon: const Icon(Icons.logout),
            tooltip: 'Log out',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _searchCtrl,
              decoration: const InputDecoration(
                hintText: 'Search by name',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => _reload(),
            ),
          ),
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                FilterChip(
                  label: const Text('Assigned to me'),
                  selected: _mine,
                  onSelected: (v) {
                    _mine = v;
                    _reload();
                  },
                ),
                const SizedBox(width: 8),
                for (final s in Influencer.statuses) ...[
                  FilterChip(
                    label: Text(s),
                    selected: _status == s,
                    onSelected: (v) {
                      _status = v ? s : null;
                      _reload();
                    },
                  ),
                  const SizedBox(width: 8),
                ],
                for (final p in Influencer.platforms) ...[
                  FilterChip(
                    label: Text(p),
                    selected: _platform == p,
                    onSelected: (v) {
                      _platform = v ? p : null;
                      _reload();
                    },
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Influencer>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.error_outline,
                              size: 48, color: scheme.error),
                          const SizedBox(height: 8),
                          Text(
                            friendlyError(snap.error!),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          FilledButton(
                            onPressed: _reload,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                final list = snap.data!;
                if (list.isEmpty) {
                  return const Center(child: Text('No influencers found'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final p = list[i];
                    return Card(
                      child: ListTile(
                        title: Text(p.name, style: theme.textTheme.titleMedium),
                        subtitle: Text(
                          '${p.platform} • ${p.followers} followers\n'
                          'Campaign: ${p.campaignName ?? "None"} • '
                          'Owner: ${p.assignedName ?? "Unassigned"}',
                        ),
                        isThreeLine: true,
                        trailing: Chip(
                          avatar: Icon(_icon(p.status), size: 18),
                          label: Text(p.statusLabel),
                          visualDensity: VisualDensity.compact,
                        ),
                        onTap: () async {
                          final me = await _me;
                          if (!context.mounted) return;
                          final changed = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(
                              builder: (_) => InfluencerDetailScreen(
                                influencerId: p.id,
                                isManager: me.isManager,
                              ),
                            ),
                          );
                          if (changed == true) _reload();
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FutureBuilder<Profile>(
        future: _me,
        builder: (context, snap) => FloatingActionButton.extended(
          onPressed: snap.hasData
              ? () async {
                  final ok = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => InfluencerFormScreen(
                        isManager: snap.data!.isManager,
                      ),
                    ),
                  );
                  if (ok == true) _reload();
                }
              : null,
          icon: const Icon(Icons.add),
          label: const Text('Add'),
        ),
      ),
    );
  }
}
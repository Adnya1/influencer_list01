import 'package:flutter/material.dart';
import '../core/error_message.dart';
import '../model/influencer.dart';
import '../model/outreach_log.dart';
import '../repositories/influencer_repository.dart';
import '../repositories/outreach_log_repository.dart';
import '../repositories/storage_repository.dart';
import 'influencer_form_screen.dart';

class InfluencerDetailScreen extends StatefulWidget {
  const InfluencerDetailScreen({
    super.key,
    required this.influencerId,
    required this.isManager,
  });

  final int influencerId;
  final bool isManager;

  @override
  State<InfluencerDetailScreen> createState() => _InfluencerDetailScreenState();
}

class _InfluencerDetailScreenState extends State<InfluencerDetailScreen> {
  final _repo = InfluencerRepository();
  final _logs = OutreachLogRepository();
  final _storage = StorageRepository();
  final _msgCtrl = TextEditingController();

  late Future<Influencer> _future = _repo.fetchOne(widget.influencerId);
  late final Stream<List<OutreachLog>> _logStream =
      _logs.watch(widget.influencerId);

  bool _changed = false; // tells the list to reload on return

 void _reload() {
  setState(() {
    _future = _repo.fetchOne(widget.influencerId);
  });
}

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  void _snack(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  Future<void> _setStatus(String status) async {
    try {
      await _repo.setStatus(widget.influencerId, status);
      _changed = true;
      _reload();
    } catch (e) {
      _snack(friendlyError(e));
    }
  }

  Future<void> _edit(Influencer p) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            InfluencerFormScreen(existing: p, isManager: widget.isManager),
      ),
    );
    if (ok == true) {
      _changed = true;
      _reload();
    }
  }

  Future<void> _delete(Influencer p) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete influencer?'),
        content: Text('${p.name} and all its messages will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (sure != true) return;
    try {
      await _repo.delete(p.id);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      _snack(friendlyError(e));
    }
  }

  Future<void> _send() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    try {
      await _logs.post(widget.influencerId, text);
      _msgCtrl.clear();
    } catch (e) {
      _snack(friendlyError(e));
    }
  }

  Future<void> _deleteLog(int id) async {
    try {
      await _logs.delete(id);
    } catch (e) {
      _snack(friendlyError(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.pop(context, _changed);
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Influencer details')),
        body: FutureBuilder<Influencer>(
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
                      Icon(Icons.error_outline, size: 48, color: scheme.error),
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
            final p = snap.data!;

            return Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text(p.name, style: theme.textTheme.headlineSmall),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Chip(
                          avatar: const Icon(Icons.flag, size: 18),
                          label: Text('Status: ${p.statusLabel}'),
                        ),
                      ),
                      Card(
                        child: Column(
                          children: [
                            ListTile(
                              leading: const Icon(Icons.public),
                              title: const Text('Platform'),
                              subtitle: Text(p.platform),
                            ),
                            ListTile(
                              leading: const Icon(Icons.groups),
                              title: const Text('Followers'),
                              subtitle: Text('${p.followers}'),
                            ),
                            ListTile(
                              leading: const Icon(Icons.campaign),
                              title: const Text('Campaign'),
                              subtitle: Text(p.campaignName ?? 'None'),
                            ),
                            ListTile(
                              leading: const Icon(Icons.person),
                              title: const Text('Assigned to'),
                              subtitle: Text(p.assignedName ?? 'Unassigned'),
                            ),
                            ListTile(
                              leading: const Icon(Icons.notes),
                              title: const Text('Notes'),
                              subtitle: Text(
                                (p.notes == null || p.notes!.isEmpty)
                                    ? 'No notes'
                                    : p.notes!,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (p.mediaKitUrl != null) ...[
                        const SizedBox(height: 12),
                        Text('Media kit', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 8),
                        FutureBuilder<String>(
                          future: _storage.signedUrl(p.mediaKitUrl!),
                          builder: (context, s) {
                            if (s.hasError) {
                              return const Text('Could not load image');
                            }
                            if (!s.hasData) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            }
                            return ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(s.data!, height: 220),
                            );
                          },
                        ),
                      ],
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: () => _edit(p),
                        icon: const Icon(Icons.edit),
                        label: const Text('Edit'),
                      ),
                      // Manager only (RLS also enforces this)
                      if (widget.isManager) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: () => _setStatus('approved'),
                                icon: const Icon(Icons.check_circle),
                                label: const Text('Approve'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _setStatus('rejected'),
                                icon: const Icon(Icons.cancel),
                                label: const Text('Reject'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: scheme.error,
                            foregroundColor: scheme.onError,
                          ),
                          onPressed: () => _delete(p),
                          icon: const Icon(Icons.delete),
                          label: const Text('Delete'),
                        ),
                      ],
                      const Divider(height: 32),
                      Text(
                        'Outreach activity',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      StreamBuilder<List<OutreachLog>>(
                        stream: _logStream,
                        builder: (context, ls) {
                          if (ls.hasError) {
                            return Text(friendlyError(ls.error!));
                          }
                          if (!ls.hasData) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }
                          final items = ls.data!;
                          if (items.isEmpty) {
                            return const Text('No messages yet');
                          }
                          return Column(
                            children: [
                              for (final l in items)
                                Card(
                                  child: ListTile(
                                    title: Text(l.message),
                                    subtitle: Text(
                                      '${l.createdAt.day}/${l.createdAt.month} '
                                      '${l.createdAt.hour}:'
                                      '${l.createdAt.minute.toString().padLeft(2, '0')}',
                                    ),
                                    trailing: l.authorId == _logs.myId
                                        ? IconButton(
                                            icon: const Icon(
                                              Icons.delete_outline,
                                            ),
                                            tooltip: 'Delete my message',
                                            onPressed: () => _deleteLog(l.id),
                                          )
                                        : null,
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
                // Message box
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _msgCtrl,
                            decoration: const InputDecoration(
                              hintText: 'Add an outreach update',
                              border: OutlineInputBorder(),
                            ),
                            onSubmitted: (_) => _send(),
                          ),
                        ),
                        IconButton(
                          onPressed: _send,
                          icon: const Icon(Icons.send),
                          tooltip: 'Send',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
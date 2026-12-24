import 'package:flutter/material.dart';
import '../core/error_message.dart';
import '../model/campaign.dart';
import '../repositories/campaign_repository.dart';

class CampaignsScreen extends StatefulWidget {
  const CampaignsScreen({super.key, required this.isManager});

  final bool isManager;

  @override
  State<CampaignsScreen> createState() => _CampaignsScreenState();
}

class _CampaignsScreenState extends State<CampaignsScreen> {
  final _repo = CampaignRepository();
  late Future<List<Campaign>> _future = _repo.fetchAll();

  void _reload() {
  setState(() {
    _future = _repo.fetchAll();
  });
}

  // Create (existing == null) or edit
  Future<void> _openForm([Campaign? existing]) async {
    final nameCtrl = TextEditingController(text: existing?.name);
    final budgetCtrl = TextEditingController(
        text: existing == null ? '' : '${existing.budget}');
    String status = existing?.status ?? 'active';

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(existing == null ? 'New campaign' : 'Edit campaign'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              TextField(
                controller: budgetCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Budget (INR)'),
              ),
              DropdownButtonFormField<String>(
                initialValue: status,
                decoration: const InputDecoration(labelText: 'Status'),
                items: const [
                  DropdownMenuItem(value: 'active', child: Text('Active')),
                  DropdownMenuItem(
                      value: 'completed', child: Text('Completed')),
                ],
                onChanged: (v) => setLocal(() => status = v ?? 'active'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (saved != true) return;

    final name = nameCtrl.text.trim();
    final budget = int.tryParse(budgetCtrl.text.trim());
    if (name.isEmpty || budget == null) {
      _snack('Enter a name and a whole-number budget');
      return;
    }

    final c = Campaign(
      id: existing?.id ?? 0,
      name: name,
      budget: budget,
      status: status,
    );

    try {
      existing == null ? await _repo.add(c) : await _repo.update(c);
      _reload();
    } catch (e) {
      _snack(friendlyError(e));
    }
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Campaigns'),
        actions: [
          IconButton(onPressed: _reload, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: FutureBuilder<List<Campaign>>(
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
          final list = snap.data!;
          if (list.isEmpty) {
            return const Center(child: Text('No campaigns yet'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (context, i) {
              final c = list[i];
              return Card(
                child: ListTile(
                  title: Text(c.name),
                  subtitle: Text(
                    'Budget: INR ${c.budget} • ${c.influencerCount} influencers',
                  ),
                  leading: Icon(c.status == 'active'
                      ? Icons.play_circle_outline
                      : Icons.check_circle_outline),
                  trailing: widget.isManager
                      ? IconButton(
                          icon: const Icon(Icons.edit),
                          tooltip: 'Edit',
                          onPressed: () => _openForm(c),
                        )
                      : Text(c.status),
                ),
              );
            },
          );
        },
      ),
      // Only managers see this (RLS also blocks scouts)
      floatingActionButton: widget.isManager
          ? FloatingActionButton.extended(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add),
              label: const Text('New campaign'),
            )
          : null,
    );
  }
}
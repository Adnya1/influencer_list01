import 'package:flutter/material.dart';
import '../model/influencer.dart';
import '../repositories/influencer_repository.dart';
import 'form_screen.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key, required this.influencer});

  final Influencer influencer;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final _repo = InfluencerRepository();
  late Influencer _person = widget.influencer;

  void _showError(Object e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Something went wrong: $e')));
  }

  // Updates only the contacted column
  Future<void> _toggleContacted(bool value) async {
    try {
      await _repo.setContacted(_person.id, value);
      if (!mounted) return;
      setState(() => _person = _person.copyWith(contacted: value));
    } catch (e) {
      _showError(e);
    }
  }

  Future<void> _edit() async {
    final updated = await Navigator.push<Influencer>(
      context,
      MaterialPageRoute(builder: (_) => FormScreen(existing: _person)),
    );
    if (updated != null && mounted) setState(() => _person = updated);
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete influencer?'),
        content: Text('${_person.name} will be removed permanently.'),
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
    if (confirmed != true) return;

    try {
      await _repo.delete(_person.id);
      if (mounted) Navigator.pop(context); // the list reloads on return
    } catch (e) {
      _showError(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final notes = _person.notes;

    return Scaffold(
      appBar: AppBar(title: const Text('Influencer details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person),
                  title: const Text('Name'),
                  subtitle: Text(_person.name),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.public),
                  title: const Text('Platform'),
                  subtitle: Text(_person.platform),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.groups),
                  title: const Text('Followers'),
                  subtitle: Text('${_person.followers}'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.notes),
                  title: const Text('Notes'),
                  subtitle:
                      Text(notes == null || notes.isEmpty ? 'No notes' : notes),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.check_circle_outline),
                  title: const Text('Mark as contacted'),
                  value: _person.contacted,
                  onChanged: _toggleContacted,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: _edit,
            icon: const Icon(Icons.edit),
            label: const Text('Edit'),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            onPressed: _delete,
            icon: const Icon(Icons.delete),
            label: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
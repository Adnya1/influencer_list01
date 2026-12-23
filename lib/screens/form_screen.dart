import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../model/influencer.dart';
import '../repositories/influencer_repository.dart';

class FormScreen extends StatefulWidget {
  const FormScreen({super.key, this.existing});

  // null = new influencer, otherwise edit
  final Influencer? existing;

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _repo = InfluencerRepository();

  late final _nameCtrl = TextEditingController(text: widget.existing?.name);
  late final _followersCtrl = TextEditingController(
      text: widget.existing == null ? '' : '${widget.existing!.followers}');
  late final _notesCtrl = TextEditingController(text: widget.existing?.notes);
  late String? _platform =
      Influencer.platforms.contains(widget.existing?.platform)
          ? widget.existing!.platform
          : null;
  late bool _contacted = widget.existing?.contacted ?? false;
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _followersCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final notes = _notesCtrl.text.trim();
    final draft = Influencer(
      id: widget.existing?.id ?? 0,
      name: _nameCtrl.text.trim(),
      platform: _platform!,
      followers: int.parse(_followersCtrl.text.trim()),
      contacted: _contacted,
      notes: notes.isEmpty ? null : notes,
    );

    try {
      if (widget.existing == null) {
        await _repo.add(draft);
        if (mounted) Navigator.pop(context);
      } else {
        final saved = await _repo.update(draft);
        if (mounted) Navigator.pop(context, saved);
      }
    } catch (e) {
      
  if (!mounted) return;

  setState(() => _saving = false);

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text(
        'No internet connection. Please check your Wi-Fi and try again.',
      ),
      backgroundColor: Colors.red,
    ),
  );
}
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit influencer' : 'Add influencer')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Name cannot be empty' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _platform,
              decoration: const InputDecoration(labelText: 'Platform'),
              items: Influencer.platforms
                  .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                  .toList(),
              onChanged: (v) => setState(() => _platform = v),
              validator: (v) => v == null ? 'Choose a platform' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _followersCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(labelText: 'Followers'),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Enter follower count';
                if (int.tryParse(v.trim()) == null) return 'Enter a whole number';
                return null;
              },
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Contacted'),
              value: _contacted,
              onChanged: (v) => setState(() => _contacted = v),
            ),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Notes (optional)'),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
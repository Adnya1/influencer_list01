import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../core/error_message.dart';
import '../model/campaign.dart';
import '../model/influencer.dart';
import '../model/profile.dart';
import '../repositories/campaign_repository.dart';
import '../repositories/influencer_repository.dart';
import '../repositories/profile_repository.dart';
import '../repositories/storage_repository.dart';

class InfluencerFormScreen extends StatefulWidget {
  const InfluencerFormScreen(
      {super.key, this.existing, required this.isManager});

  final Influencer? existing; // null = add
  final bool isManager;

  @override
  State<InfluencerFormScreen> createState() => _InfluencerFormScreenState();
}

class _InfluencerFormScreenState extends State<InfluencerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _repo = InfluencerRepository();
  final _storage = StorageRepository();

  late final _nameCtrl = TextEditingController(text: widget.existing?.name);
  late final _followersCtrl = TextEditingController(
      text: widget.existing == null ? '' : '${widget.existing!.followers}');
  late final _notesCtrl = TextEditingController(text: widget.existing?.notes);

  late String? _platform = widget.existing?.platform;
  late String _status = widget.existing?.status ?? 'discovered';
  late int? _campaignId = widget.existing?.campaignId;
  late String? _assignedTo = widget.existing?.assignedTo;
  late String? _mediaPath = widget.existing?.mediaKitUrl;

  File? _picked; // image chosen but not yet uploaded
  bool _saving = false;

  late Future<(List<Campaign>, List<Profile>)> _lookups = _loadLookups();

  Future<(List<Campaign>, List<Profile>)> _loadLookups() async {
    final campaigns = await CampaignRepository().fetchActive();
    final profiles = await ProfileRepository().fetchAll();
    return (campaigns, profiles);
  }

 void _retryLookups() {
  setState(() {
    _lookups = _loadLookups();
  });
}

  @override
  void dispose() {
    _nameCtrl.dispose();
    _followersCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Camera'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    final x = await ImagePicker().pickImage(source: source);
    if (x != null) setState(() => _picked = File(x.path));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      // Upload first, so we have the path to store
      if (_picked != null) _mediaPath = await _storage.upload(_picked!);

      final notes = _notesCtrl.text.trim();
      final draft = Influencer(
        id: widget.existing?.id ?? 0,
        name: _nameCtrl.text.trim(),
        platform: _platform!,
        followers: int.parse(_followersCtrl.text.trim()),
        status: _status,
        campaignId: _campaignId,
        assignedTo: _assignedTo,
        mediaKitUrl: _mediaPath,
        notes: notes.isEmpty ? null : notes,
      );

      widget.existing == null
          ? await _repo.add(draft)
          : await _repo.update(draft);

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(friendlyError(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    final scheme = Theme.of(context).colorScheme;
    // Scouts cannot pick approved (RLS blocks it too)
    final statuses = widget.isManager
        ? Influencer.statuses
        : Influencer.statuses.where((s) => s != 'approved').toList();

    return Scaffold(
      appBar:
          AppBar(title: Text(isEdit ? 'Edit influencer' : 'Add influencer')),
      body: FutureBuilder<(List<Campaign>, List<Profile>)>(
        future: _lookups,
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
                    Text(friendlyError(snap.error!),
                        textAlign: TextAlign.center),
                    const SizedBox(height: 8),
                    FilledButton(
                        onPressed: _retryLookups, child: const Text('Retry')),
                  ],
                ),
              ),
            );
          }
          final (campaigns, profiles) = snap.data!;

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Name'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Name cannot be empty'
                      : null,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _platform,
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
                    if (v == null || v.trim().isEmpty) {
                      return 'Enter follower count';
                    }
                    if (int.tryParse(v.trim()) == null) {
                      return 'Enter a whole number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<int?>(
                  initialValue: _campaignId,
                  decoration: const InputDecoration(labelText: 'Campaign'),
                  items: [
                    const DropdownMenuItem<int?>(
                        value: null, child: Text('None')),
                    ...campaigns.map((c) => DropdownMenuItem<int?>(
                        value: c.id, child: Text(c.name))),
                  ],
                  onChanged: (v) => setState(() => _campaignId = v),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String?>(
                  initialValue: _assignedTo,
                  decoration: const InputDecoration(labelText: 'Assign to'),
                  items: [
                    const DropdownMenuItem<String?>(
                        value: null, child: Text('Unassigned')),
                    ...profiles.map((p) => DropdownMenuItem<String?>(
                        value: p.id, child: Text(p.fullName))),
                  ],
                  onChanged: (v) => setState(() => _assignedTo = v),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: statuses.contains(_status) ? _status : null,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: statuses
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) => setState(() => _status = v ?? _status),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _notesCtrl,
                  maxLines: 3,
                  decoration:
                      const InputDecoration(labelText: 'Notes (optional)'),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.upload_file),
                  label: Text(_picked != null
                      ? 'Image selected'
                      : (_mediaPath != null
                          ? 'Replace media kit'
                          : 'Upload media kit / rate card')),
                ),
                if (_picked != null) ...[
                  const SizedBox(height: 8),
                  Image.file(_picked!, height: 160),
                ],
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
          );
        },
      ),
    );
  }
}
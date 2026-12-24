class Influencer {
  static const platforms = ['Instagram', 'YouTube', 'LinkedIn', 'Facebook'];
  static const statuses = [
    'discovered',
    'contacted',
    'negotiating',
    'approved',
    'rejected',
  ];

  final int id;
  final String name;
  final String platform;
  final int followers;
  final String status;
  final int? campaignId;
  final String? campaignName; // from join
  final String? assignedTo;
  final String? assignedName; // from join
  final String? createdBy;
  final String? mediaKitUrl; // stores the file path in the bucket
  final String? notes;

  const Influencer({
    required this.id,
    required this.name,
    required this.platform,
    required this.followers,
    required this.status,
    this.campaignId,
    this.campaignName,
    this.assignedTo,
    this.assignedName,
    this.createdBy,
    this.mediaKitUrl,
    this.notes,
  });

  factory Influencer.fromMap(Map<String, dynamic> map) {
    // Joins arrive as nested maps (or null)
    final campaign = map['campaigns'] as Map<String, dynamic>?;
    final assignee = map['assignee'] as Map<String, dynamic>?;

    return Influencer(
      id: map['id'] as int,
      name: map['name'] as String,
      platform: map['platform'] as String,
      followers: (map['followers'] as num).toInt(),
      status: map['status'] as String,
      campaignId: map['campaign_id'] as int?,
      campaignName: campaign?['name'] as String?,
      assignedTo: map['assigned_to'] as String?,
      assignedName: assignee?['full_name'] as String?,
      createdBy: map['created_by'] as String?,
      mediaKitUrl: map['media_kit_url'] as String?,
      notes: map['notes'] as String?,
    );
  }

  // Only real columns, no joined fields, no id
  Map<String, dynamic> toMap() => {
        'name': name,
        'platform': platform,
        'followers': followers,
        'status': status,
        'campaign_id': campaignId,
        'assigned_to': assignedTo,
        'media_kit_url': mediaKitUrl,
        'notes': notes,
      };

  // Badge text and icon (not colour alone)
  String get statusLabel =>
      status[0].toUpperCase() + status.substring(1);
}
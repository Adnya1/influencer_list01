class Influencer {
  static const platforms = ['Instagram', 'YouTube', 'LinkedIn', 'Facebook'];

  final int id;
  final String name;
  final String platform;
  final int followers;
  final bool contacted;
  final String? notes;

  const Influencer({
    required this.id,
    required this.name,
    required this.platform,
    required this.followers,
    required this.contacted,
    this.notes,
  });

  factory Influencer.fromMap(Map<String, dynamic> map) {
    return Influencer(
      id: map['id'] as int,
      name: map['name'] as String,
      platform: map['platform'] as String,
      followers: (map['followers'] as num).toInt(),
      contacted: map['contacted'] as bool,
      notes: map['notes'] as String?,
    );
  }

  // id is not sent, the database creates it
  Map<String, dynamic> toMap() => {
        'name': name,
        'platform': platform,
        'followers': followers,
        'contacted': contacted,
        'notes': notes,
      };

  Influencer copyWith({bool? contacted}) => Influencer(
        id: id,
        name: name,
        platform: platform,
        followers: followers,
        contacted: contacted ?? this.contacted,
        notes: notes,
      );

  // 15000 -> 15.0K, 2500000 -> 2.5M
  String get followersText {
    if (followers >= 1000000) {
      return '${(followers / 1000000).toStringAsFixed(1)}M';
    }
    if (followers >= 1000) {
      return '${(followers / 1000).toStringAsFixed(1)}K';
    }
    return '$followers';
  }

  // First letter for the avatar
  String get initial => name.isEmpty ? '?' : name[0].toUpperCase();
}
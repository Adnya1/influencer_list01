class Influencer {
  final int id;
  final String name;
  final String platform;
  final int followers;
  final bool contacted;
  final String? notes;

  Influencer({
    required this.id,
    required this.name,
    required this.platform,
    required this.followers,
    required this.contacted,
    this.notes,
  });

  factory Influencer.fromMap(Map<String, dynamic> map) {
    return Influencer(
      id: map['id'],
      name: map['name'],
      platform: map['platform'],
      followers: map['followers'],
      contacted: map['contacted'],
      notes: map['notes'],
    );
  }
}
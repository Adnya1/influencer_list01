class Campaign {
  final int id;
  final String name;
  final int budget;
  final String status; // 'active' or 'completed'
  final int influencerCount; // count of influencers in this campaign

  const Campaign({
    required this.id,
    required this.name,
    required this.budget,
    required this.status,
    this.influencerCount = 0,
  });

  factory Campaign.fromMap(Map<String, dynamic> map) {
    // Joined count comes as: influencers: [{count: 3}]
    final counts = map['influencers'] as List?;
    final count = (counts != null && counts.isNotEmpty)
        ? (counts.first['count'] as num).toInt()
        : 0;

    return Campaign(
      id: map['id'] as int,
      name: map['name'] as String,
      budget: (map['budget'] as num).toInt(),
      status: map['status'] as String,
      influencerCount: count,
    );
  }

  // id and created_by are filled by the database
  Map<String, dynamic> toMap() => {
        'name': name,
        'budget': budget,
        'status': status,
      };
}
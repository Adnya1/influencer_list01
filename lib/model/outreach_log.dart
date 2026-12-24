class OutreachLog {
  final int id;
  final int influencerId;
  final String authorId;
  final String message;
  final DateTime createdAt;

  const OutreachLog({
    required this.id,
    required this.influencerId,
    required this.authorId,
    required this.message,
    required this.createdAt,
  });

  factory OutreachLog.fromMap(Map<String, dynamic> map) {
    return OutreachLog(
      id: map['id'] as int,
      influencerId: map['influencer_id'] as int,
      authorId: map['author_id'] as String,
      message: map['message'] as String,
      createdAt: DateTime.parse(map['created_at'] as String).toLocal(),
    );
  }
}
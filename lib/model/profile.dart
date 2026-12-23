class Profile {
  final String id;
  final String fullName;
  final String role; // 'scout' or 'manager'

  const Profile({
    required this.id,
    required this.fullName,
    required this.role,
  });

  bool get isManager => role == 'manager';

  factory Profile.fromMap(Map<String, dynamic> map) {
    return Profile(
      id: map['id'] as String,
      fullName: map['full_name'] as String,
      role: map['role'] as String,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'full_name': fullName,
        'role': role,
      };
}
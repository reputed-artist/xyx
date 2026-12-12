class UserProfile {
  final String id;
  final String username;
  final String displayName;
  final String gender;
  final String avatarUrl;
  final String backgroundPictureUrl;
  final String statusLine;
  final String bio;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  UserProfile({
    required this.id,
    required this.username,
    required this.displayName,
    required this.gender,
    this.avatarUrl = '',
    this.backgroundPictureUrl = '',
    this.statusLine = '💕 Living our love story',
    this.bio = '',
    this.createdAt,
    this.updatedAt,
  });

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id'] as String,
      username: map['username'] as String? ?? '',
      displayName: (map['full_name'] ?? map['display_name'] ?? '') as String,
      gender: map['gender'] as String? ?? 'prefer-not-to-say',
      avatarUrl: map['avatar_url'] as String? ?? '',
      backgroundPictureUrl: map['background_picture_url'] as String? ?? '',
      statusLine: map['status_line'] as String? ?? '💕 Living our love story',
      bio: map['bio'] as String? ?? '',
      createdAt: map['created_at'] != null ? DateTime.parse(map['created_at'] as String) : null,
      updatedAt: map['updated_at'] != null ? DateTime.parse(map['updated_at'] as String) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'full_name': displayName,
      'gender': gender,
      'avatar_url': avatarUrl,
      'background_picture_url': backgroundPictureUrl,
      'status_line': statusLine,
      'bio': bio,
    };
  }

  UserProfile copyWith({
    String? id,
    String? username,
    String? displayName,
    String? gender,
    String? avatarUrl,
    String? backgroundPictureUrl,
    String? statusLine,
    String? bio,
  }) {
    return UserProfile(
      id: id ?? this.id,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      gender: gender ?? this.gender,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      backgroundPictureUrl: backgroundPictureUrl ?? this.backgroundPictureUrl,
      statusLine: statusLine ?? this.statusLine,
      bio: bio ?? this.bio,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
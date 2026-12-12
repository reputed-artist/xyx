class Moment {
  final String id;
  final String userId;
  final String? partnerId;
  final String text;
  final String? imageUrl;
  final String? videoUrl;
  final String? fileName;
  int heartCount;
  final DateTime createdAt;
  bool isLiked;

  Moment({
    required this.id,
    required this.userId,
    this.partnerId,
    this.text = '',
    this.imageUrl,
    this.videoUrl,
    this.fileName,
    this.heartCount = 0,
    required this.createdAt,
    this.isLiked = false,
  });

  factory Moment.fromMap(Map<String, dynamic> map) {
    return Moment(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      partnerId: map['partner_id'] as String?,
      text: map['text'] as String? ?? '',
      imageUrl: map['image_url'] as String?,
      videoUrl: map['video_url'] as String?,
      fileName: map['file_name'] as String?,
      heartCount: map['heart_count'] as int? ?? 0,
      createdAt: DateTime.parse(map['created_at'] as String),
      isLiked: false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'partner_id': partnerId,
      'text': text,
      'image_url': imageUrl,
      'video_url': videoUrl,
      'file_name': fileName,
      'heart_count': heartCount,
      'created_at': createdAt.toIso8601String(),
    };
  }

  String get timeAgo {
    final now = DateTime.now();
    final diff = now.difference(createdAt);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    if (diff.inDays < 30) {
      final weeks = (diff.inDays / 7).floor();
      return '${weeks}w ago';
    }
    if (diff.inDays < 365) {
      final months = (diff.inDays / 30).floor();
      return '${months}mo ago';
    }
    return '${(diff.inDays / 365).floor()}y ago';
  }
}
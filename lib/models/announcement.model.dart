class Announcement {
  final String id;
  final String title;
  final String body;
  final String? imageUrl;
  final AnnouncementType type;
  final DateTime createdAt;
  final bool isPinned;

  Announcement({
    required this.id,
    required this.title,
    required this.body,
    this.imageUrl,
    required this.type,
    required this.createdAt,
    this.isPinned = false,
  });

  factory Announcement.fromJson(Map<String, dynamic> json) {
    return Announcement(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      body: json['body'] ?? json['content'] ?? '',
      imageUrl: json['imageUrl'],
      type: AnnouncementType.fromString(json['type'] ?? 'info'),
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      isPinned: json['isPinned'] ?? false,
    );
  }
}

enum AnnouncementType {
  info, warning, event, urgent;

  static AnnouncementType fromString(String s) {
    switch (s.toLowerCase()) {
      case 'warning': return AnnouncementType.warning;
      case 'event':   return AnnouncementType.event;
      case 'urgent':  return AnnouncementType.urgent;
      default:        return AnnouncementType.info;
    }
  }
}

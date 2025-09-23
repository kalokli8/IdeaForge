import 'package:hive/hive.dart';

part 'image_session.g.dart';

@HiveType(typeId: 3)
class ImageSession extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String prompt;

  @HiveField(3)
  String imageUrl;

  @HiveField(4)
  DateTime createdAt;

  @HiveField(5)
  DateTime updatedAt;

  @HiveField(6)
  DateTime? lastVisitedAt;

  ImageSession({
    required this.id,
    required this.title,
    required this.prompt,
    required this.imageUrl,
    required this.createdAt,
    required this.updatedAt,
    this.lastVisitedAt,
  });

  // Helper method to get a preview of the prompt
  String get preview {
    return prompt.length > 50 ? '${prompt.substring(0, 50)}...' : prompt;
  }

  // Helper method to get the last generation time
  String get lastGenerationTime {
    final now = DateTime.now();
    final difference = now.difference(updatedAt);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}

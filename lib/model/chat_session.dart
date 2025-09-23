import 'package:hive/hive.dart';
import 'message.dart';

part 'chat_session.g.dart';

@HiveType(typeId: 0)
class ChatSession extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  List<Message> messages;

  @HiveField(3)
  DateTime createdAt;

  @HiveField(4)
  DateTime updatedAt;

  @HiveField(5)
  DateTime? lastVisitedAt;

  ChatSession({
    required this.id,
    required this.title,
    required this.messages,
    required this.createdAt,
    required this.updatedAt,
    this.lastVisitedAt,
  });

  // Helper method to get a preview of the first user message
  String get preview {
    final firstUserMessage = messages.firstWhere(
      (msg) => msg.msgType == MessageType.user,
      orElse: () => Message(msg: 'New chat', msgType: MessageType.user),
    );
    return firstUserMessage.msg.length > 50
        ? '${firstUserMessage.msg.substring(0, 50)}...'
        : firstUserMessage.msg;
  }

  // Helper method to get the last message time
  String get lastMessageTime {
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

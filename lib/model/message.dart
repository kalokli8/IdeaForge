import 'package:hive/hive.dart';

part 'message.g.dart';

@HiveType(typeId: 1)
class Message {
  @HiveField(0)
  String msg;

  @HiveField(1)
  MessageType msgType;

  Message({required this.msg, required this.msgType});
}

@HiveType(typeId: 2)
enum MessageType {
  @HiveField(0)
  user,
  @HiveField(1)
  bot,
}

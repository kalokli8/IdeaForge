import 'package:equatable/equatable.dart';
import '../../model/message.dart';

abstract class ChatState extends Equatable {
  const ChatState();

  List<Message> get messages => [];

  @override
  List<Object> get props => [messages];
}

class ChatInitial extends ChatState {
  @override
  final List<Message> messages;

  const ChatInitial({this.messages = const []});

  @override
  List<Object> get props => [messages];
}

class ChatLoading extends ChatState {
  @override
  final List<Message> messages;

  const ChatLoading({required this.messages});

  @override
  List<Object> get props => [messages];
}

class ChatLoaded extends ChatState {
  @override
  final List<Message> messages;

  const ChatLoaded({required this.messages});

  @override
  List<Object> get props => [messages];
}

class ChatError extends ChatState {
  final String message;
  @override
  final List<Message> messages;

  const ChatError({required this.message, required this.messages});

  @override
  List<Object> get props => [message, messages];
}

class ChatTyping extends ChatState {
  @override
  final List<Message> messages;
  final String currentTypingText;
  final String fullText;

  const ChatTyping({
    required this.messages,
    required this.currentTypingText,
    required this.fullText,
  });

  @override
  List<Object> get props => [messages, currentTypingText, fullText];
}

class ChatSessionLoaded extends ChatState {
  @override
  final List<Message> messages;
  final String sessionId;

  const ChatSessionLoaded({
    required this.messages,
    required this.sessionId,
  });

  @override
  List<Object> get props => [messages, sessionId];
}

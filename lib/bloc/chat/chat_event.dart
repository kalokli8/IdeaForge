import 'package:equatable/equatable.dart';

abstract class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object> get props => [];
}

class ChatAskQuestion extends ChatEvent {
  final String question;

  const ChatAskQuestion(this.question);

  @override
  List<Object> get props => [question];
}

class ChatClearMessages extends ChatEvent {
  const ChatClearMessages();
}

class ChatScrollToBottom extends ChatEvent {
  const ChatScrollToBottom();
}

class ChatStartTyping extends ChatEvent {
  final String fullText;

  const ChatStartTyping(this.fullText);

  @override
  List<Object> get props => [fullText];
}

class ChatUpdateTypingText extends ChatEvent {
  final String currentText;

  const ChatUpdateTypingText(this.currentText);

  @override
  List<Object> get props => [currentText];
}

class ChatFinishTyping extends ChatEvent {
  const ChatFinishTyping();
}

class ChatLoadSession extends ChatEvent {
  final String sessionId;

  const ChatLoadSession(this.sessionId);

  @override
  List<Object> get props => [sessionId];
}

class ChatCreateNewSession extends ChatEvent {
  const ChatCreateNewSession();
}

class ChatSaveSession extends ChatEvent {
  const ChatSaveSession();
}

class ChatLoadMostRecentSession extends ChatEvent {
  const ChatLoadMostRecentSession();
}

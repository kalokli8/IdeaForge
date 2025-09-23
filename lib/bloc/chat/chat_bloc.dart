import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import '../../model/message.dart';
import '../../helper/error_handler.dart';
import '../../apis/apis.dart';
import '../../services/chat_storage_service.dart';
import 'chat_event.dart';
import 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final TextEditingController textController = TextEditingController();
  final ScrollController scrollController = ScrollController();
  final FocusNode textFieldFocusNode = FocusNode();
  Timer? _typingTimer;
  int _typingIndex = 0;
  String? _currentSessionId;

  ChatBloc()
      : super(ChatInitial(messages: [
          Message(msg: 'Hello, How can I help you?', msgType: MessageType.bot)
        ])) {
    on<ChatAskQuestion>(_onAskQuestion);
    on<ChatClearMessages>(_onClearMessages);
    on<ChatScrollToBottom>(_onScrollToBottom);
    on<ChatStartTyping>(_onStartTyping);
    on<ChatUpdateTypingText>(_onUpdateTypingText);
    on<ChatFinishTyping>(_onFinishTyping);
    on<ChatLoadSession>(_onLoadSession);
    on<ChatCreateNewSession>(_onCreateNewSession);
    on<ChatSaveSession>(_onSaveSession);
    on<ChatLoadMostRecentSession>(_onLoadMostRecentSession);
  }

  // Load the most recent chat session on initialization
  void _onLoadMostRecentSession(
      ChatLoadMostRecentSession event, Emitter<ChatState> emit) {
    final mostRecentSession =
        ChatStorageService.getMostRecentlyVisitedSession();
    if (mostRecentSession != null) {
      // Load the most recently visited session
      _currentSessionId = mostRecentSession.id;
      ChatStorageService.updateLastVisitedTime(mostRecentSession.id);
      emit(ChatSessionLoaded(
        messages: mostRecentSession.messages,
        sessionId: mostRecentSession.id,
      ));
    } else {
      // No existing sessions, create a new one
      final newSession = ChatStorageService.createNewChatSession();
      ChatStorageService.saveChatSession(newSession);
      _currentSessionId = newSession.id;
      emit(ChatSessionLoaded(
        messages: newSession.messages,
        sessionId: newSession.id,
      ));
    }

    // Scroll to bottom after loading session
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollDown();
    });
  }

  Future<void> _onAskQuestion(
      ChatAskQuestion event, Emitter<ChatState> emit) async {
    if (event.question.trim().isEmpty) {
      // Validation should be handled in UI layer
      return;
    }

    // Create new session if none exists
    if (_currentSessionId == null) {
      final newSession = ChatStorageService.createNewChatSession();
      await ChatStorageService.saveChatSession(newSession);
      _currentSessionId = newSession.id;
    }

    // Add user message and loading bot message
    final currentMessages = List<Message>.from(state.messages);
    final userMessage =
        Message(msg: _sanitizeText(event.question), msgType: MessageType.user);
    currentMessages.add(userMessage);
    currentMessages.add(Message(msg: '', msgType: MessageType.bot));

    // Save user message to session
    await ChatStorageService.addMessageToSession(
        _currentSessionId!, userMessage);

    emit(ChatLoading(messages: currentMessages));

    // Handle scroll behavior based on chat state
    if (currentMessages.length == 2) {
      // This is the first user message in a new chat
      // Scroll to bottom to prepare for ongoing conversation
      _scrollDown();
    } else {
      // Ongoing conversation - scroll to bottom
      _scrollDown();
    }

    try {
      // Build conversation history for context
      final conversationHistory = _buildConversationHistory(currentMessages);

      // GROK API CALL with conversation context
      final res = await APIs.getAnswerFromGrok(_sanitizeText(event.question),
          conversationHistory: conversationHistory);

      // Sanitize the response to prevent UTF-16 encoding errors
      final sanitizedResponse = _sanitizeText(res);

      // Remove loading message
      currentMessages.removeLast();

      // Create and save bot message immediately to prevent loss if user exits
      final botMessage =
          Message(msg: sanitizedResponse, msgType: MessageType.bot);
      currentMessages.add(botMessage);

      // Save bot message to session immediately
      if (_currentSessionId != null) {
        await ChatStorageService.addMessageToSession(
            _currentSessionId!, botMessage);
      }

      // Start typing animation with empty message (will be updated during typing)
      currentMessages[currentMessages.length - 1] =
          Message(msg: '', msgType: MessageType.bot);
      add(ChatStartTyping(sanitizedResponse));
    } catch (error) {
      // Remove loading message
      currentMessages.removeLast();
      final errorMessage = ErrorHandler.handleApiError(error,
          context: 'ChatBloc._onAskQuestion');
      emit(ChatError(message: errorMessage, messages: currentMessages));
    }
  }

  void _onClearMessages(ChatClearMessages event, Emitter<ChatState> emit) {
    emit(ChatInitial(messages: [
      Message(msg: 'Hello, How can I help you?', msgType: MessageType.bot)
    ]));
  }

  void _onScrollToBottom(ChatScrollToBottom event, Emitter<ChatState> emit) {
    _scrollDown();
  }

  void _onStartTyping(ChatStartTyping event, Emitter<ChatState> emit) {
    _typingIndex = 0;
    _typingTimer?.cancel();

    // Start typing animation
    _typingTimer = Timer.periodic(const Duration(milliseconds: 30), (timer) {
      if (_typingIndex < event.fullText.length) {
        _typingIndex++;
        add(ChatUpdateTypingText(event.fullText.substring(0, _typingIndex)));
      } else {
        timer.cancel();
        add(const ChatFinishTyping());
      }
    });

    // Emit initial typing state
    final currentMessages = List<Message>.from(state.messages);
    currentMessages[currentMessages.length - 1] =
        Message(msg: '', msgType: MessageType.bot);
    emit(ChatTyping(
      messages: currentMessages,
      currentTypingText: '',
      fullText: event.fullText,
    ));
  }

  void _onUpdateTypingText(
      ChatUpdateTypingText event, Emitter<ChatState> emit) {
    if (state is ChatTyping) {
      final typingState = state as ChatTyping;
      final currentMessages = List<Message>.from(typingState.messages);
      currentMessages[currentMessages.length - 1] =
          Message(msg: event.currentText, msgType: MessageType.bot);

      emit(ChatTyping(
        messages: currentMessages,
        currentTypingText: event.currentText,
        fullText: typingState.fullText,
      ));

      // Remove auto-scroll during typing to allow manual scrolling
      // _scrollDown();
    }
  }

  void _onFinishTyping(ChatFinishTyping event, Emitter<ChatState> emit) async {
    _typingTimer?.cancel();

    if (state is ChatTyping) {
      final typingState = state as ChatTyping;
      final currentMessages = List<Message>.from(typingState.messages);
      final botMessage =
          Message(msg: typingState.fullText, msgType: MessageType.bot);
      currentMessages[currentMessages.length - 1] = botMessage;

      // Bot message is already saved to session in _onAskQuestion
      // No need to save again here

      emit(ChatLoaded(messages: currentMessages));
      _scrollDown();
    }
  }

  // Helper method to scroll to bottom
  void _scrollDown() {
    if (scrollController.hasClients) {
      // With reverse: true, scroll to 0 to go to bottom
      scrollController.animateTo(
        0.0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.ease,
      );
    }
  }

  // Helper method to sanitize text and prevent UTF-16 encoding errors
  String _sanitizeText(String text) {
    try {
      // Remove or replace problematic characters that can cause UTF-16 issues
      String sanitized = text
          .replaceAll(
              RegExp(r'[\u0000-\u0008\u000B\u000C\u000E-\u001F\u007F-\u009F]'),
              '') // Remove control characters
          .replaceAll(RegExp(r'[\uFFFD]'),
              '?') // Replace replacement characters with question marks
          .trim();

      return sanitized.trim();
    } catch (e) {
      // If sanitization fails, return a safe fallback
      return 'Unable to display message content';
    }
  }

  // Helper method to build conversation history for API context
  List<Map<String, String>> _buildConversationHistory(List<Message> messages) {
    List<Map<String, String>> history = [];

    // Convert messages to API format, excluding the current user question and loading message
    // We need to exclude the last 2 messages: current user question and loading bot message
    for (int i = 0; i < messages.length - 2; i++) {
      final message = messages[i];
      history.add({
        'role': message.msgType == MessageType.user ? 'user' : 'assistant',
        'content': _sanitizeText(message.msg),
      });
    }

    return history;
  }

  // Load a specific chat session
  void _onLoadSession(ChatLoadSession event, Emitter<ChatState> emit) async {
    final session = ChatStorageService.getChatSession(event.sessionId);
    if (session != null) {
      _currentSessionId = session.id;
      // Update last visited time when loading a session
      await ChatStorageService.updateLastVisitedTime(session.id);
      emit(ChatSessionLoaded(
        messages: session.messages,
        sessionId: session.id,
      ));
      _scrollDown();
    }
  }

  // Create a new chat session
  void _onCreateNewSession(
      ChatCreateNewSession event, Emitter<ChatState> emit) async {
    final newSession = ChatStorageService.createNewChatSession();
    await ChatStorageService.saveChatSession(newSession);
    _currentSessionId = newSession.id;
    emit(ChatSessionLoaded(
      messages: newSession.messages,
      sessionId: newSession.id,
    ));

    // For new sessions, scroll to top to show welcome message
    // For ongoing sessions, scroll to bottom to show latest messages
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (newSession.messages.length == 1) {
        // New chat - scroll to top to show welcome message
        if (scrollController.hasClients) {
          scrollController.animateTo(
            0.0,
            duration: const Duration(milliseconds: 300),
            curve: Curves.ease,
          );
        }
      } else {
        // Ongoing chat - scroll to bottom to show latest messages
        _scrollDown();
      }
    });
  }

  // Save current chat session
  void _onSaveSession(ChatSaveSession event, Emitter<ChatState> emit) async {
    if (_currentSessionId != null) {
      await ChatStorageService.updateChatSessionMessages(
        _currentSessionId!,
        state.messages,
      );
    }
  }

  @override
  Future<void> close() {
    _typingTimer?.cancel();
    textController.dispose();
    scrollController.dispose();
    textFieldFocusNode.dispose();
    return super.close();
  }
}

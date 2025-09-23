import 'package:hive_flutter/hive_flutter.dart';
import '../model/chat_session.dart';
import '../model/message.dart';

class ChatStorageService {
  static const String _chatBoxName = 'chat_sessions';
  static Box<ChatSession>? _chatBox;

  // Initialize chat storage service (Hive is already initialized in Pref.initialize())
  static Future<void> init() async {
    // Open the chat sessions box (adapters are already registered in Pref.initialize())
    _chatBox = await Hive.openBox<ChatSession>(_chatBoxName);
  }

  // Get all chat sessions
  static List<ChatSession> getAllChatSessions() {
    if (_chatBox == null) return [];
    return _chatBox!.values.toList()
      ..sort((a, b) =>
          b.updatedAt.compareTo(a.updatedAt)); // Sort by most recent first
  }

  // Get the most recently visited chat session
  static ChatSession? getMostRecentlyVisitedSession() {
    if (_chatBox == null) return null;
    final sessions = _chatBox!.values.toList();
    if (sessions.isEmpty) return null;

    // Filter sessions that have lastVisitedAt and sort by it
    final visitedSessions =
        sessions.where((s) => s.lastVisitedAt != null).toList();
    if (visitedSessions.isEmpty) {
      // If no sessions have lastVisitedAt, return the most recently updated
      sessions.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return sessions.first;
    }

    // Sort by lastVisitedAt to get the most recently visited
    visitedSessions
        .sort((a, b) => b.lastVisitedAt!.compareTo(a.lastVisitedAt!));
    return visitedSessions.first;
  }

  // Save a chat session
  static Future<void> saveChatSession(ChatSession session) async {
    if (_chatBox == null) return;
    await _chatBox!.put(session.id, session);
  }

  // Get a specific chat session by ID
  static ChatSession? getChatSession(String id) {
    if (_chatBox == null) return null;
    return _chatBox!.get(id);
  }

  // Delete a chat session
  static Future<void> deleteChatSession(String id) async {
    if (_chatBox == null) return;
    await _chatBox!.delete(id);
  }

  // Create a new chat session
  static ChatSession createNewChatSession() {
    final now = DateTime.now();
    final id = 'chat_${now.millisecondsSinceEpoch}';

    return ChatSession(
      id: id,
      title: 'New Chat',
      messages: [
        Message(msg: 'Hello, How can I help you?', msgType: MessageType.bot)
      ],
      createdAt: now,
      updatedAt: now,
      lastVisitedAt: now,
    );
  }

  // Update chat session title based on first user message
  static Future<void> updateChatSessionTitle(
      String sessionId, String title) async {
    final session = getChatSession(sessionId);
    if (session != null) {
      session.title = title;
      session.updatedAt = DateTime.now();
      await saveChatSession(session);
    }
  }

  // Add a message to a chat session
  static Future<void> addMessageToSession(
      String sessionId, Message message) async {
    final session = getChatSession(sessionId);
    if (session != null) {
      session.messages.add(message);
      session.updatedAt = DateTime.now();

      // Update title if this is the first user message
      if (message.msgType == MessageType.user && session.title == 'New Chat') {
        session.title = message.msg.length > 30
            ? '${message.msg.substring(0, 30)}...'
            : message.msg;
      }

      await saveChatSession(session);
    }
  }

  // Update all messages in a chat session
  static Future<void> updateChatSessionMessages(
      String sessionId, List<Message> messages) async {
    final session = getChatSession(sessionId);
    if (session != null) {
      session.messages = messages;
      session.updatedAt = DateTime.now();
      await saveChatSession(session);
    }
  }

  // Update last visited time for a session
  static Future<void> updateLastVisitedTime(String sessionId) async {
    final session = getChatSession(sessionId);
    if (session != null) {
      session.lastVisitedAt = DateTime.now();
      await saveChatSession(session);
    }
  }

  // Close the Hive box
  static Future<void> close() async {
    if (_chatBox != null) {
      await _chatBox!.close();
    }
  }
}

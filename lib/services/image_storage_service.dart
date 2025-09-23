import 'package:hive_flutter/hive_flutter.dart';
import '../model/image_session.dart';

class ImageStorageService {
  static const String _imageBoxName = 'image_sessions';
  static Box<ImageSession>? _imageBox;

  // Initialize image storage service (Hive is already initialized in Pref.initialize())
  static Future<void> init() async {
    // Open the image sessions box (adapters are already registered in Pref.initialize())
    _imageBox = await Hive.openBox<ImageSession>(_imageBoxName);

    // Clean up any existing empty sessions
    await cleanupEmptySessions();
  }

  // Get all image sessions
  static List<ImageSession> getAllImageSessions() {
    if (_imageBox == null) return [];
    return _imageBox!.values.toList()
      ..sort((a, b) =>
          b.updatedAt.compareTo(a.updatedAt)); // Sort by most recent first
  }

  // Get the most recently visited image session
  static ImageSession? getMostRecentlyVisitedSession() {
    if (_imageBox == null) return null;
    final sessions = _imageBox!.values.toList();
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

  // Save an image session
  static Future<void> saveImageSession(ImageSession session) async {
    if (_imageBox == null) return;
    await _imageBox!.put(session.id, session);
  }

  // Get a specific image session by ID
  static ImageSession? getImageSession(String id) {
    if (_imageBox == null) return null;
    return _imageBox!.get(id);
  }

  // Delete an image session
  static Future<void> deleteImageSession(String id) async {
    if (_imageBox == null) return;
    await _imageBox!.delete(id);
  }

  // Create a new image session
  static ImageSession createNewImageSession(String prompt, String imageUrl) {
    final now = DateTime.now();
    final id = 'image_${now.millisecondsSinceEpoch}';

    return ImageSession(
      id: id,
      title: prompt.length > 30 ? '${prompt.substring(0, 30)}...' : prompt,
      prompt: prompt,
      imageUrl: imageUrl,
      createdAt: now,
      updatedAt: now,
      lastVisitedAt: now,
    );
  }

  // Update image session title
  static Future<void> updateImageSessionTitle(
      String sessionId, String title) async {
    final session = getImageSession(sessionId);
    if (session != null) {
      session.title = title;
      session.updatedAt = DateTime.now();
      await saveImageSession(session);
    }
  }

  // Update last visited time for a session
  static Future<void> updateLastVisitedTime(String sessionId) async {
    final session = getImageSession(sessionId);
    if (session != null) {
      session.lastVisitedAt = DateTime.now();
      await saveImageSession(session);
    }
  }

  // Clean up empty sessions (sessions with empty prompt or imageUrl)
  static Future<void> cleanupEmptySessions() async {
    if (_imageBox == null) return;

    final sessions = _imageBox!.values.toList();
    for (final session in sessions) {
      if (session.prompt.isEmpty || session.imageUrl.isEmpty) {
        await _imageBox!.delete(session.id);
      }
    }
  }

  // Close the Hive box
  static Future<void> close() async {
    if (_imageBox != null) {
      await _imageBox!.close();
    }
  }
}

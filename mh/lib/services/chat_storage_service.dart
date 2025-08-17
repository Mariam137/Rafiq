import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mh/models/chat_models.dart';

class ChatStorageService {
  static final ChatStorageService _instance = ChatStorageService._internal();
  factory ChatStorageService() => _instance;
  ChatStorageService._internal();

  static const String _chatSessionsKey = 'chat_sessions';
  static const String _currentSessionKey = 'current_session_id';

  /// Save all chat sessions to local storage
  Future<void> saveChatSessions(List<ChatSession> sessions) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final sessionsJson = sessions.map((s) => s.toJson()).toList();
      await prefs.setString(_chatSessionsKey, jsonEncode(sessionsJson));
    } catch (e) {
      print('Error saving chat sessions: $e');
    }
  }

  /// Load all chat sessions from local storage
  Future<List<ChatSession>> loadChatSessions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final sessionsString = prefs.getString(_chatSessionsKey);
      
      if (sessionsString == null) return [];
      
      final sessionsJson = jsonDecode(sessionsString) as List;
      return sessionsJson
          .map((json) => ChatSession.fromJson(json))
          .toList()
        ..sort((a, b) => b.lastUpdated.compareTo(a.lastUpdated));
    } catch (e) {
      print('Error loading chat sessions: $e');
      return [];
    }
  }

  /// Save a single chat session
  Future<void> saveChatSession(ChatSession session) async {
    try {
      final sessions = await loadChatSessions();
      final existingIndex = sessions.indexWhere((s) => s.id == session.id);
      
      if (existingIndex >= 0) {
        sessions[existingIndex] = session;
      } else {
        sessions.insert(0, session);
      }
      
      await saveChatSessions(sessions);
    } catch (e) {
      print('Error saving chat session: $e');
    }
  }

  /// Delete a chat session
  Future<void> deleteChatSession(String sessionId) async {
    try {
      final sessions = await loadChatSessions();
      sessions.removeWhere((s) => s.id == sessionId);
      await saveChatSessions(sessions);
    } catch (e) {
      print('Error deleting chat session: $e');
    }
  }

  /// Save current session ID
  Future<void> saveCurrentSessionId(String sessionId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_currentSessionKey, sessionId);
    } catch (e) {
      print('Error saving current session ID: $e');
    }
  }

  /// Load current session ID
  Future<String?> loadCurrentSessionId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_currentSessionKey);
    } catch (e) {
      print('Error loading current session ID: $e');
      return null;
    }
  }

  /// Clear all chat data
  Future<void> clearAllChats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_chatSessionsKey);
      await prefs.remove(_currentSessionKey);
    } catch (e) {
      print('Error clearing all chats: $e');
    }
  }

  /// Export chat sessions as JSON string
  Future<String?> exportChats() async {
    try {
      final sessions = await loadChatSessions();
      return jsonEncode(sessions.map((s) => s.toJson()).toList());
    } catch (e) {
      print('Error exporting chats: $e');
      return null;
    }
  }

  /// Import chat sessions from JSON string
  Future<bool> importChats(String jsonString) async {
    try {
      final sessionsJson = jsonDecode(jsonString) as List;
      final sessions = sessionsJson
          .map((json) => ChatSession.fromJson(json))
          .toList();
      
      await saveChatSessions(sessions);
      return true;
    } catch (e) {
      print('Error importing chats: $e');
      return false;
    }
  }
}

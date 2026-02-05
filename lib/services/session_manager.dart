// lib/services/session_manager.dart
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class SessionManager {
  static const String _sessionIdKey = 'session_id';
  static final Uuid _uuid = Uuid();

  static Future<String> getSessionId() async {
    final prefs = await SharedPreferences.getInstance();
    String? sessionId = prefs.getString(_sessionIdKey);

    if (sessionId == null) {
      sessionId = _uuid.v4();
      await prefs.setString(_sessionIdKey, sessionId);
      print('Session ID baru dibuat: $sessionId');
    }
    return sessionId;
  }
}
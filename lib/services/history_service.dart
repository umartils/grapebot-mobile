// // lib/services/history_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/chat_room.dart';
import '../models/history_message.dart';
import 'session_manager.dart';
import 'api.dart';

class HistoryService {
  // static const String baseUrl = 'http://192.168.1.2:5002/api'; // Sesuaikan dengan server Anda
static const String baseUrl = Api.baseUrl;
  // Get all chat rooms for current device
  static Future<List<ChatRoom>> getChatRooms() async {
    try {
      final sessionId = await SessionManager.getSessionId();
      final url = Uri.parse('$baseUrl/chat/rooms/$sessionId');

      print('🔵 Fetching rooms from: $url');
      print('🔵 Session ID: $sessionId');

      final response = await http.get(url).timeout(
        const Duration(seconds: 10),
      );

      print('🟢 Response status: ${response.statusCode}');
      print('🟢 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final List<dynamic> roomsJson = data['rooms'];
          print('🟢 Found ${roomsJson.length} rooms');
          return roomsJson.map((json) => ChatRoom.fromJson(json)).toList();
        } else {
          throw Exception('API returned success: false');
        }
      }
      throw Exception('Failed to load chat rooms: ${response.statusCode}');
    } catch (e) {
      print('🔴 Error getting chat rooms: $e');
      rethrow;
    }
  }

  // Get messages for specific room
  static Future<List<HistoryMessage>> getRoomMessages(String roomId) async {
    try {
      final sessionId = await SessionManager.getSessionId();
      final url = Uri.parse('$baseUrl/chat/messages/$sessionId/$roomId');

      print('🔵 Fetching messages from: $url');
      print('🔵 Session ID: $sessionId');
      print('🔵 Room ID: $roomId');

      final response = await http.get(url).timeout(
        const Duration(seconds: 10),
      );

      print('🟢 Response status: ${response.statusCode}');
      print('🟢 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final List<dynamic> messagesJson = data['messages'];
          print('🟢 Found ${messagesJson.length} messages');
          return messagesJson
              .map((json) => HistoryMessage.fromJson(json))
              .toList();
        } else {
          throw Exception('API returned success: false');
        }
      }
      throw Exception('Failed to load messages: ${response.statusCode}');
    } catch (e) {
      print('🔴 Error getting room messages: $e');
      rethrow;
    }
  }

  static Future<String> getRoomTitle(String roomId) async {
    try {
      final sessionId = await SessionManager.getSessionId();
      final url = Uri.parse('$baseUrl/chat/messages/$sessionId/$roomId');

      final response = await http.get(url).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final String title = data['room_title'] ?? 'Untitled Chat';
          return title.toString();
        } else {
          throw Exception('API returned success: false');
        }
      }
      throw Exception('Failed to load messages: ${response.statusCode}');
    } catch (e) {
      print('🔴 Error getting room messages: $e');
      rethrow;
    }
  }
}
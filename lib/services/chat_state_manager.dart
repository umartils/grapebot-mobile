// lib/services/chat_state_manager.dart
// import 'package:flutter/material.dart';
import '../models/chat_message.dart';

class ChatStateManager {
  // Singleton pattern
  static final ChatStateManager _instance = ChatStateManager._internal();
  factory ChatStateManager() => _instance;
  ChatStateManager._internal();

  // State untuk menyimpan messages per room
  final Map<String, List<ChatMessage>> _roomMessages = {};
  String? _currentRoomId;

  // Getter untuk current room messages
  List<ChatMessage> getCurrentMessages() {
    if (_currentRoomId == null) return [];
    return _roomMessages[_currentRoomId] ?? [];
  }

  // Set current room
  void setCurrentRoom(String roomId) {
    _currentRoomId = roomId;
    if (!_roomMessages.containsKey(roomId)) {
      _roomMessages[roomId] = [];
    }
  }

  // Add message to current room
  void addMessage(ChatMessage message) {
    if (_currentRoomId == null) return;
    if (!_roomMessages.containsKey(_currentRoomId)) {
      _roomMessages[_currentRoomId!] = [];
    }
    _roomMessages[_currentRoomId!]!.add(message);
  }

  // Clear current room messages
  void clearCurrentRoom() {
    if (_currentRoomId != null) {
      _roomMessages[_currentRoomId!] = [];
    }
  }

  // Clear all rooms
  void clearAllRooms() {
    _roomMessages.clear();
    _currentRoomId = null;
  }

  // Get current room ID
  String? getCurrentRoomId() => _currentRoomId;

  // Get message count for current room
  int getMessageCount() {
    return getCurrentMessages().length;
  }
}
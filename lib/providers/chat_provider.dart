import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/chat_message.dart';
import '../services/api_service.dart';

class ChatProvider extends ChangeNotifier {
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;

  List<ChatMessage> get messages => _messages;
  bool get isLoading => _isLoading;

  final Map<String, List<ChatMessage>> _chats = {};
  String _activeRoomId = "default";

  String get activeRoomId => _activeRoomId;
  List<ChatMessage> get currentMessages => _chats[_activeRoomId] ?? [];

  void switchRoom(String roomId) {
    _activeRoomId = roomId;
    _chats.putIfAbsent(roomId, () => []);
    notifyListeners();
  }
  void addMessage(ChatMessage message) {
    _messages.add(message);
    notifyListeners(); // ⬅️ Penting!
  }

  Future<void> sendMessage(String text) async {
    if (text.isEmpty || _isLoading) return;
    _isLoading = true;
    notifyListeners();

    addMessage(ChatMessage(text: text, isUserMessage: true));
    final botResponse = await ApiService.sendMessage(text);
    addMessage(ChatMessage(text: botResponse, isUserMessage: false));

    _isLoading = false;
    notifyListeners();
  }

  Future<void> sendImage(File imgFile) async {
    if (_isLoading) return;
    _isLoading = true;
    notifyListeners();

    addMessage(ChatMessage(imgFile: imgFile, isUserMessage: true));

    try {
      final result = await ApiService.sendImg(imgFile);
      addMessage(ChatMessage(
        text: result['ai_response'],
        imgUrl: result['image_url'],
        isUserMessage: false,
      ));
    } catch (e) {
      addMessage(ChatMessage(
        text: "Gagal mengirim gambar: $e",
        isUserMessage: false,
      ));
    }

    _isLoading = false;
    notifyListeners();
  }

  void clearChat() {
    _messages.clear();
    notifyListeners();
  }
}

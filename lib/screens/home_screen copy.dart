// lib/screens/chat_screen.dart
import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/chat_message.dart';
import '../services/api_service.dart';
import '../widgets/chat_bubble.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => ChatScreenState();
}

class ChatScreenState extends State<ChatScreen> {
  final GlobalKey<AnimatedListState> _listKey = GlobalKey();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  final TextEditingController _queryController = TextEditingController();
  bool _isLoading = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _scrollController.dispose();
    _queryController.dispose();
    super.dispose();
  }

  void _handleSendPressed() async {
    final userMessageText = _queryController.text;
    if (userMessageText.isEmpty || _isLoading) return;

    setState(() => _isLoading = true);

    // 1. Tampilkan pesan pengguna di UI
    _addMessage(ChatMessage(text: userMessageText, isUserMessage: true));
    _queryController.clear();

    // 2. Kirim pesan ke server dan tunggu balasan
    final botResponseText = await ApiService.sendMessage(userMessageText);

    // 3. Tampilkan balasan bot di UI
    _addMessage(ChatMessage(
      text: botResponseText, 
      isUserMessage: false
      )
    );

    setState(() => _isLoading = false);
  }

  // 🔹 Ganti agar bisa dipakai untuk kamera & galeri
  Future<void> _handleImageSelection(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(source: source);
    if (pickedFile == null || _isLoading) return;

    final imgFile = File(pickedFile.path);
    setState(() => _isLoading = true);

    // 1. Tampilkan gambar user di chat
    _addMessage(ChatMessage(imgFile: imgFile, isUserMessage: true));

    try {
      // 2. Kirim gambar ke server Flask
      final result = await ApiService.sendImg(imgFile);

      // 3. Tampilkan respons dari server
      _addMessage(ChatMessage(
        text: result['ai_response'],
        imgUrl: result['image_url'],
        isUserMessage: false,
        )
      );
    } catch (e) {
      _addMessage(ChatMessage(
        text: "Gagal mengirim gambar: $e",
        isUserMessage: false,
      ));
    }

    setState(() => _isLoading = false);
  }

  void _addMessage(ChatMessage message) {
    _messages.add(message);
    _listKey.currentState?.insertItem(_messages.length - 1);

    Timer(const Duration(milliseconds: 100), () {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        backgroundColor: Colors.blue,
        centerTitle: true,
        title: const Text("ChatBot", style: TextStyle(color: Colors.white)),
      ),
      body: Column(
        children: [
          Expanded(
            child: AnimatedList(
              key: _listKey,
              controller: _scrollController,
              initialItemCount: _messages.length,
              itemBuilder: (context, index, animation) {
                return ChatBubbleWidget(
                  message: _messages[index],
                  animation: animation,
                );
              },
            ),
          ),
          _buildTextComposer(),
        ],
      ),
    );
  }

  // 🔹 Tambahkan tombol kamera & galeri
  Widget _buildTextComposer() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          // Tombol kamera
          IconButton(
            icon: const Icon(Icons.camera_alt, color: Colors.green),
            onPressed: () => _handleImageSelection(ImageSource.camera),
          ),

          // Tombol galeri
          IconButton(
            icon: const Icon(Icons.image, color: Colors.orange),
            onPressed: () => _handleImageSelection(ImageSource.gallery),
          ),

          // Kolom teks
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: TextField(
                controller: _queryController,
                onSubmitted: (_) => _handleSendPressed(),
                decoration: const InputDecoration.collapsed(
                  hintText: "Ketik pesan...",
                ),
              ),
            ),
          ),

          // Tombol kirim teks
          IconButton(
            icon: _isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2.0),
                  )
                : const Icon(Icons.send, color: Colors.blue),
            onPressed: _handleSendPressed,
          ),
        ],
      ),
    );
  }
}

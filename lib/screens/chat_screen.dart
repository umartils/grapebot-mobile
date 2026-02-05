// lib/screens/home_screen.dart
import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/chat_message.dart';
import '../services/api_service.dart';
import '../widgets/chat_bubble.dart';
import '../services/room_manager.dart';
import '../services/chat_state_manager.dart';

class RoomChatScreen extends StatefulWidget {
  const RoomChatScreen({super.key});

  @override
  State<RoomChatScreen> createState() => RoomChatScreenState();
}

class RoomChatScreenState extends State<RoomChatScreen>
    with SingleTickerProviderStateMixin {
  GlobalKey<AnimatedListState> _listKey = GlobalKey();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _queryController = TextEditingController();
  bool _isLoading = false;
  final ImagePicker _picker = ImagePicker();
  String? _currentRoomId;
  late AnimationController _fabAnimationController;
  bool _showScrollToBottom = false;

  String? _apiStatus;
  // Timer? _apiStatusTimer;

  final ChatStateManager _chatState = ChatStateManager();

  @override
  void initState() {
    super.initState();
    _loadCurrentRoom();
    _fabAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scrollController.addListener(_scrollListener);

    _checkApiStatusAndUpdate();
    // _apiStatusTimer =
    //     Timer.periodic(const Duration(seconds: 5), (timer) {
    //   _checkApiStatusAndUpdate();
    // });
  }

   Future<void> _checkApiStatusAndUpdate() async {
    final status = await ApiService.checkApiStatus();
    if (mounted) { // Penting: pastikan widget masih ada sebelum memanggil setState
      setState(() {
        _apiStatus = status;
      });
    }
  }

  void _scrollListener() {
    if (_scrollController.hasClients) {
      final showButton = _scrollController.offset <
          _scrollController.position.maxScrollExtent - 100;
      if (showButton != _showScrollToBottom) {
        setState(() => _showScrollToBottom = showButton);
        if (showButton) {
          _fabAnimationController.forward();
        } else {
          _fabAnimationController.reverse();
        }
      }
    }
  }
 
  Future<void> _loadCurrentRoom() async {
    final roomId = await RoomManager.getCurrentRoomId();
    setState(() {
      _currentRoomId = roomId;
      _chatState.setCurrentRoom(roomId);
    });
    debugPrint("Room aktif: $_currentRoomId");

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _queryController.dispose();
    _fabAnimationController.dispose();
    // _apiStatusTimer?.cancel();
    super.dispose();
  }

  Future<void> _createNewRoom() async {
    final newRoomId = await RoomManager.createNewRoom();
    setState(() {
      _currentRoomId = newRoomId;
      _chatState.setCurrentRoom(newRoomId);
      _listKey = GlobalKey<AnimatedListState>();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 12),
            Text('Percakapan baru'),
          ],
        ),
        backgroundColor: Colors.green[600],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _handleSendPressed() async {
    final userMessageText = _queryController.text.trim();
    if (userMessageText.isEmpty || _isLoading) return;

    setState(() => _isLoading = true);

    _addMessage(ChatMessage(text: userMessageText, isUserMessage: true));
    _queryController.clear();

    final botResponseText = await ApiService.sendMessage(userMessageText);

    _addMessage(ChatMessage(
      text: botResponseText,
      isUserMessage: false,
    ));

    setState(() => _isLoading = false);
  }

  Future<void> _handleImageSelection(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(source: source);
    if (pickedFile == null || _isLoading) return;

    final imgFile = File(pickedFile.path);
    setState(() => _isLoading = true);

    _addMessage(ChatMessage(imgFile: imgFile, isUserMessage: true));

    try {
      final result = await ApiService.sendImg(imgFile);
      _addMessage(ChatMessage(
        text: result['ai_response'],
        imgUrl: result['image_url'],
        isUserMessage: false,
      ));
    } catch (e) {
      _addMessage(ChatMessage(
        text: "Gagal mengirim gambar: $e",
        isUserMessage: false,
      ));
    }

    setState(() => _isLoading = false);
  }

  void _addMessage(ChatMessage message) {
    // Simpan ke ChatStateManager
    _chatState.addMessage(message);

    final messages = _chatState.getCurrentMessages();
    _listKey.currentState?.insertItem(messages.length - 1);

    Timer(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });

    // Trigger rebuild untuk update UI
    setState(() {});
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'Pilih Sumber Gambar',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.purple[50],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.camera_alt, color: Colors.purple[700]),
              ),
              title: const Text('Kamera'),
              subtitle: const Text('Ambil foto baru'),
              onTap: () {
                Navigator.pop(context);
                _handleImageSelection(ImageSource.camera);
              },
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.photo_library, color: Colors.blue[700]),
              ),
              title: const Text('Galeri'),
              subtitle: const Text('Pilih dari galeri'),
              onTap: () {
                Navigator.pop(context);
                _handleImageSelection(ImageSource.gallery);
              },
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Ambil messages dari ChatStateManager
    final messages = _chatState.getCurrentMessages();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        toolbarHeight: 70,

        elevation: 0,
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        
        title: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.purple[400]!, Colors.purple[700]!],
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.purple.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(Icons.smart_toy_outlined, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'GrapeBot',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _apiStatus == "active"
                              ? Colors.green
                              : (_apiStatus == "off" ) ?Colors.red 
                              : Colors.grey,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _apiStatus == "active" ? 'Online' 
                        : (_apiStatus == "off") ? 'Offline' 
                        : 'Checking connection...',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Container(
            child: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.purple[50],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.add_circle_outline,
                    color: Colors.purple[700], size: 22),
              ),
              tooltip: "Percakapan Baru",
              onPressed: _createNewRoom,
            ),
          ),

          Container(
            margin: const EdgeInsets.only(right: 10),
            child: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.refresh,
                    color: Colors.grey[700], size: 22),
              ),
              tooltip: 'Refresh',
              onPressed: _checkApiStatusAndUpdate,
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // Divider
              // Messages List
              Expanded(
                child: messages.isEmpty
                    ? _buildEmptyState()
                    : AnimatedList(
                        key: _listKey,
                        controller: _scrollController,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 20,
                        ),
                        initialItemCount: messages.length,
                        itemBuilder: (context, index, animation) {
                          return ChatBubbleWidget(
                            message: messages[index],
                            animation: animation,
                          );
                        },
                      ),
              ),

              // Input Area
              _buildModernTextComposer(),
            ],
          ),

          // Scroll to Bottom Button
          if (_showScrollToBottom)
            Positioned(
              right: 16,
              bottom: 90,
              child: ScaleTransition(
                scale: CurvedAnimation(
                  parent: _fabAnimationController,
                  curve: Curves.easeInOut,
                ),
                child: FloatingActionButton.small(
                  backgroundColor: Colors.white,
                  elevation: 4,
                  onPressed: () {
                    if (_scrollController.hasClients) {
                      _scrollController.animateTo(
                        _scrollController.position.maxScrollExtent,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                      );
                    }
                  },
                  child: Icon(Icons.arrow_downward, color: Colors.purple[700]),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(40),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.purple[100]!, Colors.purple[50]!],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.purple.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Icon(
                Icons.chat_bubble_outline,
                size: 72,
                color: Colors.purple[700],
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Halo!',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Saya GrapeBot Assistant',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    'Saya dapat membantu Anda:',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildFeatureItem(
                    Icons.camera_alt,
                    'Mendeteksi penyakit daun anggur',
                    Colors.blue,
                  ),
                  const SizedBox(height: 12),
                  _buildFeatureItem(
                    Icons.chat,
                    'Menjawab pertanyaan Anda',
                    Colors.blue,
                  ),
                  const SizedBox(height: 12),
                  _buildFeatureItem(
                    Icons.healing,
                    'Memberikan solusi perawatan',
                    Colors.blue,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.tips_and_updates,
                      color: Colors.orange[700], size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Mulai dengan kirim foto atau ketik pesan',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.orange[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String text, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildModernTextComposer() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.15),
            spreadRadius: 0,
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Attachment Button
              Container(
                decoration: BoxDecoration(
                  color: _isLoading ? Colors.blue[50] : Colors.blue[100],
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: _isLoading ? null : _showImageSourceDialog,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: _isLoading
                          ? Icon(
                              Icons.add_photo_alternate_outlined,
                              color: Colors.blue[100],
                              size: 24,
                            )
                          : Icon(
                              Icons.add_photo_alternate_outlined,
                              color: Colors.blue[700],
                              size: 24,
                            ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Text Input
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: TextField(
                    controller: _queryController,
                    onSubmitted: (_) => _handleSendPressed(),
                    onChanged: (value) => setState(() {}),
                    maxLines: null,
                    textCapitalization: TextCapitalization.sentences,
                    style: const TextStyle(fontSize: 15),
                    decoration: InputDecoration(
                      hintText: "Ketik pesan...",
                      hintStyle: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 15,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Send Button
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  // gradient: LinearGradient(
                  //   colors: _queryController.text.trim().isEmpty && !_isLoading
                  //       ? [Colors.grey[300]!, Colors.grey[350]!]
                  //       : [Colors.blue[100]!, Colors.blue[50]!],
                  // ),
                  color: _queryController.text.trim().isEmpty && !_isLoading
                      ? Colors.grey[300]
                      : Colors.blue[100],
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: _isLoading ? null : _handleSendPressed,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: _isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Icon(
                              Icons.send_rounded,
                              color: _queryController.text.trim().isEmpty && !_isLoading
                                  ? Colors.white
                                  : Colors.blue,
                              size: 24,
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

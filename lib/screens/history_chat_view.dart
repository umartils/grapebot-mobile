// lib/screens/history_chat_view.dart
import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/chat_room.dart';
import '../models/chat_message.dart';
// import '../models/history_message.dart';
import '../services/history_service.dart';
import '../services/api_service.dart';
import '../services/room_manager.dart';
import '../services/chat_state_manager.dart';
import '../widgets/chat_bubble.dart';

class HistoryChatView extends StatefulWidget {
  final ChatRoom room;
 
  const HistoryChatView({Key? key, required this.room}) : super(key: key);

  @override
  State<HistoryChatView> createState() => _HistoryChatViewState();
}

class _HistoryChatViewState extends State<HistoryChatView> with SingleTickerProviderStateMixin {
  final GlobalKey<AnimatedListState> _listKey = GlobalKey();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _queryController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  String? _roomTitle;
  bool _isLoadingTitle =true;
  
  List<ChatMessage> _messages = [];
  bool _isLoading = true;
  bool _isSending = false;
  String? _errorMessage;
  
  late AnimationController _fabAnimationController;
  bool _showScrollToBottom = false;
  
  final ChatStateManager _chatState = ChatStateManager();

  @override
  void initState() {
    super.initState();
    _fabAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scrollController.addListener(_scrollListener);
    _loadRoomTitle();
    _loadHistoryMessages();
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

  @override
  void dispose() {
    _scrollController.dispose();
    _queryController.dispose();
    _fabAnimationController.dispose();
    super.dispose();
  }

  Future<void> _loadHistoryMessages() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Set room ID aktif
      await RoomManager.setCurrentRoomId(widget.room.roomId);
      _chatState.setCurrentRoom(widget.room.roomId);
      
      // Load messages dari server
      final historyMessages = await HistoryService.getRoomMessages(widget.room.roomId);
      
      // Convert HistoryMessage ke ChatMessage
      _messages = historyMessages.map((msg) {
        return ChatMessage(
          imgUrl: msg.hasImage ? msg.imgUrl : null,
          text: msg.message,
          isUserMessage: msg.isUserMessage,
          timestamp: DateTime.parse(msg.timestamp),
        );
      }).toList();
      
      // Save ke ChatStateManager
      for (var message in _messages) {
        _chatState.addMessage(message);
      }
      
      setState(() {
        _isLoading = false;
      });

      // Scroll to bottom setelah load
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
        }
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _loadRoomTitle() async {
    try {
      final title = await HistoryService.getRoomTitle(widget.room.roomId);
      setState(() {
        _roomTitle = title;
        _isLoadingTitle = false;
      });
    } catch (e) {
      setState(() {
        _roomTitle = 'Untitled Chat';
        _isLoadingTitle = false;
      });
    }
  }

  void _handleSendPressed() async {
    final userMessageText = _queryController.text.trim();
    if (userMessageText.isEmpty || _isSending) return;

    setState(() => _isSending = true);

    _addMessage(ChatMessage(
      text: userMessageText,
      isUserMessage: true,
      timestamp: DateTime.now(),
    ));
    _queryController.clear();

    try {
      final botResponseText = await ApiService.sendMessage(userMessageText);

      _addMessage(ChatMessage(
        text: botResponseText,
        isUserMessage: false,
        timestamp: DateTime.now(),
      ));
    } catch (e) {
      _addMessage(ChatMessage(
        text: "Error: $e",
        isUserMessage: false,
        timestamp: DateTime.now(),
      ));
    }

    setState(() => _isSending = false);
  }

  Future<void> _handleImageSelection(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(source: source);
    if (pickedFile == null || _isSending) return;

    final imgFile = File(pickedFile.path);
    setState(() => _isSending = true);

    _addMessage(ChatMessage(
      imgFile: imgFile,
      isUserMessage: true,
      timestamp: DateTime.now(),
    ));

    try {
      final result = await ApiService.sendImg(imgFile);
      _addMessage(ChatMessage(
        text: result['ai_response'],
        imgUrl: result['image_url'],
        isUserMessage: false,
        timestamp: DateTime.now(),
      ));
    } catch (e) {
      _addMessage(ChatMessage(
        text: "Gagal mengirim gambar: $e",
        isUserMessage: false,
        timestamp: DateTime.now(),
      ));
    }

    setState(() => _isSending = false);
  }

  void _addMessage(ChatMessage message) {
    setState(() {
      _messages.add(message);
    });
    
    _chatState.addMessage(message);
    _listKey.currentState?.insertItem(_messages.length - 1);

    Timer(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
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
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        toolbarHeight: 70,
        
        elevation: 0,
        backgroundColor: Colors.white,
        leading: Container(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.purple),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _isLoadingTitle
                ? const SizedBox(
                    width: 100,
                    child: LinearProgressIndicator(
                      backgroundColor: Colors.grey,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.purple),
                    ),
                  )
                : Text(
                    _roomTitle ?? 'Untitled Chat',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'History Chat',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: IconButton(
              icon: const Icon(Icons.refresh, color: Colors.purple),
              onPressed: (){
                _loadRoomTitle();
                _loadHistoryMessages();
              } ,
            ),
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.orange[700]!),
            ),
            const SizedBox(height: 16),
            Text(
              'Memuat pesan...',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 80,
                color: Colors.red[300],
              ),
              const SizedBox(height: 16),
              Text(
                'Gagal memuat pesan',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _loadHistoryMessages,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange[700],
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Stack(
      children: [
        Column(
          children: [
            // Divider
            Container(
              height: 1,
              color: Colors.grey[200],
            ),
            
            // Messages List
            Expanded(
              child: _messages.isEmpty
                  ? _buildEmptyState()
                  : AnimatedList(
                      key: _listKey,
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 20,
                      ),
                      initialItemCount: _messages.length,
                      itemBuilder: (context, index, animation) {
                        return ChatBubbleWidget(
                          message: _messages[index],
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
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_bubble_outline,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Tidak ada pesan',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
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
                  // gradient: LinearGradient(
                  //   colors: [Colors.purple[100]!, Colors.purple[50]!],
                  // ),
                  color: Colors.purple[100],
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: _showImageSourceDialog,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Icon(
                        Icons.add_photo_alternate_outlined,
                        color: Colors.purple[700],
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
                  //   colors: _queryController.text.trim().isEmpty && !_isSending
                  //       ? [Colors.grey[300]!, Colors.grey[350]!]
                  //       : [Colors.purple[400]!, Colors.purple[700]!],
                  // ),
                  color: _queryController.text.trim().isEmpty && !_isSending
                      ? Colors.grey[300]
                      : Colors.blue[100],
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: _isSending ? null : _handleSendPressed,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: _isSending
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Icon(
                              Icons.send_rounded,
                              // color: Colors.white,
                              color: _queryController.text.trim().isEmpty && !_isSending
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
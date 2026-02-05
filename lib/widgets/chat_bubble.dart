// lib/widgets/chat_bubble.dart
import 'package:bubble/bubble.dart';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import 'package:intl/intl.dart'; // untuk format waktu
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

class ChatBubbleWidget extends StatelessWidget {
  final ChatMessage message;
  final Animation<double> animation;

  const ChatBubbleWidget({
    super.key,
    required this.message,
    required this.animation,
  });

  @override
  Widget build(BuildContext context) {
    final isUserMessage = message.isUserMessage;
    final Widget bubbleContent = _buildContent(context, isUserMessage);

    return SizeTransition(
      sizeFactor: animation,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5.0, horizontal: 10.0),
        child: Bubble(
          child: bubbleContent,
          color: isUserMessage ? Color.fromARGB(255, 179, 103, 203) : const Color(0xFFE0E0E0),
          nip: isUserMessage ? BubbleNip.rightTop : BubbleNip.leftTop,
          elevation: 2,
          alignment:
              isUserMessage ? Alignment.centerRight : Alignment.centerLeft,
          margin: BubbleEdges.only(
            top: 8,
            left: isUserMessage ? 50 : 0,
            right: isUserMessage ? 0 : 50,
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, bool isUserMessage) {
    final timeString = DateFormat('HH:mm').format(message.timestamp);

    List<Widget> contentWidgets = [];

    // Widget content;
    if (message.imgUrl != null) {
      contentWidgets.add(
        _buildImageContent(
          context, 
          Image.network(
            message.imgUrl!,
            errorBuilder: (context, error, stackTrace) {
              print('Error loading image: $error');
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
                decoration: BoxDecoration(
                  // color: Colors.red[100],
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.broken_image, 
                      color: Colors.red[700],
                      size: 50,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Gagal memuat gambar',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.red[700],
                      ),
                    ),
                  ],
                ),
              );
            },
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Container(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: CircularProgressIndicator(
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                        : null,
                  ),
                ),
              );
            },
          ),
        ),
      );
    }

    if (message.imgFile != null) {
      contentWidgets.add(
        _buildImageContent(
          context, 
          Image.file(message.imgFile!)
        )
      );
    }

    
    if (message.text != null && message.text!.isNotEmpty) {
    contentWidgets.add(
      Padding(
        padding: const EdgeInsets.only(top: 8.0),
        child: _buildTextContent(isUserMessage),
      ),
    );
  }

  // 🔹 Tambahkan waktu di bawah semua konten
  contentWidgets.add(
    Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Text(
        timeString,
        style: TextStyle(
          fontSize: 11,
          color: isUserMessage ? Colors.white70 : Colors.black54,
        ),
      ),
    ),
  );

    // 🔹 Tambahkan waktu di bawah pesan
    return Column(
    crossAxisAlignment:
        isUserMessage ? CrossAxisAlignment.end : CrossAxisAlignment.start,
    children: contentWidgets,
    );
  }

  Widget _buildTextContent(bool isUserMessage) {
    return MarkdownBody(
      data: message.text ?? '',
      styleSheet: MarkdownStyleSheet(
        p: TextStyle(
          color: isUserMessage ? Colors.white : Colors.black,
          fontSize: 15,
        ),
        code: TextStyle(
          backgroundColor: isUserMessage ? Colors.white12 : Colors.grey[300],
          fontFamily: 'monospace',
        ),
        h1: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        h2: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        strong: TextStyle(
          color: isUserMessage ? Colors.white : Colors.black,
          fontWeight: FontWeight.bold,
        ),
      ),
      selectable: true, // agar bisa di-copy teks-nya
    );
  }

  Widget _buildImageContent(BuildContext context, Image imageWidget) {
    return GestureDetector(
      onTap: () {
        showGeneralDialog(
          context: context,
          barrierDismissible: true,
          barrierLabel: '',
          barrierColor: Colors.black38, // transparan gelap di belakang
          transitionDuration: const Duration(milliseconds: 350),
          pageBuilder: (context, anim1, anim2) {
            return Stack(
              children: [
                // 🔹 Efek blur background
                BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                  child: Container(color: Colors.black38),
                ),

                // 🔹 Konten utama (gambar + tombol close)
                Center(
                  child: Material(
                    color: Colors.transparent,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // 🔹 Gambar bisa di-zoom & digeser
                        InteractiveViewer(
                          clipBehavior: Clip.none,
                          minScale: 0.8,
                          maxScale: 4.0,
                          child: Container(
                            width: MediaQuery.of(context).size.width * 0.96, // maksimal 90% lebar
                            decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.5),
                                  blurRadius: 25,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            clipBehavior: Clip.hardEdge,
                            child: imageWidget,
                          ),
                        ),

                        // 🔹 Tombol close fleksibel
                        Positioned(
                          top: 7,
                          right: 7,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black45,
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.close, color: Colors.white),
                              onPressed: () => Navigator.pop(context),
                              tooltip: 'Tutup',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
          transitionBuilder: (context, anim1, anim2, child) {
            final curved = CurvedAnimation(parent: anim1, curve: Curves.easeOutCubic);
            return FadeTransition(
              opacity: curved,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.9, end: 1.0).animate(curved),
                child: child,
              ),
            );
          },
        );
      },
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.6,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8.0),
          child: imageWidget,
        ),
      ),
    );
  }


}

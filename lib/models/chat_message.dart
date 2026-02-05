import 'dart:io';

class ChatMessage {
  final String? text;
  final File? imgFile;
  final String? imgUrl;
  final bool isUserMessage;
  final DateTime timestamp;

  ChatMessage({
    this.text, 
    this.imgFile,
    this.imgUrl,
    DateTime? timestamp,
    required this.isUserMessage,
  }) : timestamp = timestamp ?? DateTime.now() {
    
    if (text == null && imgFile == null && imgUrl == null) {
      // Log detail untuk developer
      print('⚠️ ChatMessage Error Details:');
      print('   text: $text');
      print('   imgFile: $imgFile');
      print('   imgUrl: $imgUrl');
      print('   timestamp: ${timestamp ?? DateTime.now()}');
      
      
      throw ArgumentError(
        'Pesan tidak dapat ditampilkan karena tidak memiliki konten'
      );
    }
  }

  // Helper methods
  bool get hasText => text != null && text!.isNotEmpty;
  bool get hasImage => imgFile != null || (imgUrl != null && imgUrl!.isNotEmpty);
  bool get hasContent => hasText || hasImage;
  
  @override
  String toString() {
    return 'ChatMessage(text: $text, imgFile: ${imgFile?.path}, imgUrl: $imgUrl, isUser: $isUserMessage)';
  }
}
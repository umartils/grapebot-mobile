// lib/models/chat_room.dart
class ChatRoom {
  final String roomId;
  final String title;
  final String lastMessageTime;
  final int messageCount;
  final String lastMessage;

  ChatRoom({
    required this.roomId,
    required this.title,
    required this.lastMessageTime,
    required this.messageCount,
    required this.lastMessage,
  });

  factory ChatRoom.fromJson(Map<String, dynamic> json) {
    return ChatRoom(
      roomId: json['room_id'] ?? '',
      title: json['title'] ?? 'Untitled Room',
      lastMessageTime: json['last_message_time'] ?? '',
      messageCount: json['message_count'] ?? 0,
      lastMessage: json['last_message'] ?? '',
    );
  }

  // Format timestamp untuk display
  String get formattedTime {
    try {
      final dateTime = DateTime.parse(lastMessageTime);
      final now = DateTime.now();
      final difference = now.difference(dateTime);

      if (difference.inDays == 0) {
        return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
      } else if (difference.inDays == 1) {
        return 'Kemarin';
      } else if (difference.inDays < 7) {
        return '${difference.inDays} hari lalu';
      } else {
        return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
      }
    } catch (e) {
      return lastMessageTime;
    }
  }

  String get previewMessage {
    if (lastMessage.length > 50) {
      return '${lastMessage.substring(0, 50)}...';
    }
    return lastMessage;
  }
}

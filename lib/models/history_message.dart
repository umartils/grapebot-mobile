// lib/models/history_message.dart
import '../services/api.dart';

class HistoryMessage {
  final String role;
  final String? imgUrl;
  final String? message;
  final String timestamp;

  HistoryMessage({
    required this.role,
    this.imgUrl,
    this.message,
    required this.timestamp,
  });

  factory HistoryMessage.fromJson(Map<String, dynamic> json) {
    String? imageUrl = json['imgUrl'] ?? json['image_url'];

    // Validasi dan clean up URL
    if (imageUrl != null && imageUrl.isNotEmpty) {
      // Skip file:/// path
      if (imageUrl.startsWith('file:///')) {
        print('Skipping local file path: $imageUrl');
        imageUrl = null;
      } 
      // Convert semua path relatif (dimulai dengan /) ke absolute URL
      else if (imageUrl.startsWith('/')) {
        final baseUrl = Api.baseUrl;
        imageUrl = '$baseUrl$imageUrl';
        print('Converted to absolute URL: $imageUrl');
      }
      // Jika sudah http/https, biarkan
      else if (imageUrl.startsWith('http://') || 
               imageUrl.startsWith('https://')) {
        print('Valid URL: $imageUrl');
        // Keep as is
      }
      // Path relatif tanpa / di depan (uploads/xxx atau processed/xxx)
      else if (!imageUrl.contains('://')) {
        final baseUrl = Api.baseUrl;
        imageUrl = '$baseUrl/$imageUrl';
        print('Converted relative path to absolute URL: $imageUrl');
      }
      // Invalid scheme
      else {
        print('Invalid URL scheme: $imageUrl');
        imageUrl = null;
      }
    } else {
      imageUrl = null;
    }

    return HistoryMessage(
      role: json['role'] ?? '',
      imgUrl: imageUrl,
      message: json['message'],
      timestamp: json['timestamp'] ?? '',
    );
  }

  bool get isUserMessage => role.toLowerCase() == 'user';
  bool get hasImage => imgUrl != null && imgUrl!.isNotEmpty;
  bool get hasText => message != null && message!.isNotEmpty;
  bool get hasContent => hasText || hasImage;
}
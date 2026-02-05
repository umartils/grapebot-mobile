import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'session_manager.dart';
import 'room_manager.dart';
import 'api.dart';

class ApiService {
  // static const String _baseUrl = "http://192.168.1.2:5002";
  static const String _baseUrl = Api.baseUrl;

  static Future<String> checkApiStatus() async {
    try {
      
      final response = await http.get(
        Uri.parse(_baseUrl),
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        return "active";
      } else {
        print("Server merespons dengan kode status: ${response.statusCode}");
        return "off";
      }
    } catch (e) {
      print("Error saat memeriksa status API: $e");
      return "off";
    }
  }
  
  static Future<String> sendMessage(String message) async {
    try {
      final sessionId = await SessionManager.getSessionId();
      final roomId = await RoomManager.getCurrentRoomId(); // ambil room aktif

      final response = await http.post(
        Uri.parse("$_baseUrl/chat"),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode({
          'session_id': sessionId,
          'room_id': roomId,
          'message': message,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return data['response'] ?? "Maaf, terjadi kesalahan pada server.";
      } else {
        return "Error: Gagal memuat data (Status code: ${response.statusCode})";
      }
    } catch (e) {
      print("Error sending message: $e");
      return "Error: Tidak dapat terhubung ke server. $e  ";
    }
  }

  static Future<Map<String, dynamic>> sendImg(File imgFile) async {
    try {
      final sessionId = await SessionManager.getSessionId();
      final roomId = await RoomManager.getCurrentRoomId();

      var request =
          http.MultipartRequest('POST', Uri.parse("$_baseUrl/upload_img"));
      request.fields['session_id'] = sessionId;
      request.fields['room_id'] = roomId;

      request.files
          .add(await http.MultipartFile.fromPath('image', imgFile.path));

      var streamResponse = await request.send();
      var response = await http.Response.fromStream(streamResponse);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return {
          'text': data['response'] ?? 'Gambar berhasil diunggah.',
          'image_url': data['image_url'] ?? null,
          'ai_response': data['ai_response'],
        };
      } else {
        return {
          'text':
              "Error: Gagal mengunggah gambar (Status code: ${response.statusCode})",
          'image_url': null,
          'ai_response': null
        };
      }
    } catch (e) {
      print("Error sending image: $e");
      return {
        'text': "Error: Tidak dapat terhubung ke server.",
        'image_url': null,
        'ai_response': null
      };
    }
  }
}

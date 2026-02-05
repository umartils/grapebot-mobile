// lib/services/api_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'session_manager.dart';

class ApiService {
  // Ganti IP address sesuai dengan IP komputer Anda
  static const String _baseUrl = "http://192.168.1.20:5002";

  static Future<String> sendMessage(String message) async {
    try {
      final sessionId = await SessionManager.getSessionId();

      final response = await http.post(
        Uri.parse("$_baseUrl/chat"),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode({
          'session_id': sessionId,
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
      return "Error: Tidak dapat terhubung ke server.";
    }
  }

  static Future<Map<String, dynamic>> sendImg(File imgFile) async {
    try {
      final sessionId = await  SessionManager.getSessionId();
      var request = http.MultipartRequest('POST', Uri.parse("$_baseUrl/upload_image"));
      request.fields['session_id'] = sessionId;
      
      request.files.add(
        await http.MultipartFile.fromPath(
          'image',
          imgFile.path
        ),
      );
      var streamResponse = await request.send();
      var response = await http.Response.fromStream(streamResponse);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return {
          'text': data['response'] ?? 'Gambar berhasil diunggah.',
          'image_url': data['image_url'], // ← ambil image_url
          'ai_response': data['ai_response'], // ← ambil ai_response
        };
      } else {
        return {
          'text':
              "Error: Gagal mengunggah gambar (Status code: ${response.statusCode})",
          'image_url': null,
          'ai_response': null
        };
      }
    }catch (e) {
      print("Error sending image: $e");
      return {
        'text': "Error: Tidak dapat terhubung ke server.",
        'image_url': null,
        'ai_response': null
        };
    }
  }
}
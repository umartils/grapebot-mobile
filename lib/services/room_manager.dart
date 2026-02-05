//lib/services/room_manager.dart
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class RoomManager {
  static const String _roomIdKey = 'room_id';
  static final Uuid _uuid = Uuid();

  // Ambil room_id yang aktif
  static Future<String> getCurrentRoomId() async {
    final prefs = await SharedPreferences.getInstance();
    String? roomId = prefs.getString(_roomIdKey);

    if (roomId == null) {
      roomId = _uuid.v4(); // buat baru pertama kali aplikasi dibuka
      await prefs.setString(_roomIdKey, roomId);
      print('Room ID baru dibuat: $roomId');
    }
    return roomId;
  }

  // Buat room baru (misal ketika user klik tombol "Percakapan Baru")
  static Future<String> createNewRoom() async {
    final prefs = await SharedPreferences.getInstance();
    final newRoomId = _uuid.v4();
    await prefs.setString(_roomIdKey, newRoomId);
    print('Room ID baru dibuat: $newRoomId');
    return newRoomId;
  }

  // ✅ Set room_id tertentu sebagai room aktif (untuk history)
  static Future<void> setCurrentRoomId(String roomId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_roomIdKey, roomId);
    print('Room ID diset ke: $roomId');
  }

  // ✅ (Opsional) Hapus room_id aktif
  static Future<void> clearCurrentRoomId() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_roomIdKey);
    print('Room ID dihapus');
  }
}
import 'package:flutter/material.dart';
import 'dart:async';
import '../services/api_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreen();
}

class _HomeScreen extends State<HomeScreen> {
  String _currentTime = '';
  String _currentDate = '';
  Timer? _timer;
  Icon? _timeIcon;
  bool _isCheckingConnection = false;

  @override
  void initState() {
    super.initState();
    _updateTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateTime();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _updateTime() {
    final now = DateTime.now();
    setState(() {
      _currentTime =
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
      _currentDate = _getIndonesianDate(now);

      if (now.hour >= 6 && now.hour < 11) {
        _timeIcon = const Icon(Icons.wb_cloudy_outlined);
      }
      else if (now.hour >= 11 && now.hour < 15) {
        _timeIcon = const Icon(Icons.wb_sunny_outlined);
      } 
      else if (now.hour >= 15 && now.hour < 18) {
        _timeIcon = const Icon(Icons.wb_cloudy_outlined);
      } 
      else {
        _timeIcon = const Icon(Icons.nights_stay_outlined);
      } 
    });
  }

  String _getIndonesianDate(DateTime date) {
    const days = [
      'Minggu',
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu'
    ];
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember'
    ];

    return '${days[date.weekday % 7]}, ${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Future<void> _checkServerConnection(BuildContext context) async {
    if (_isCheckingConnection) return;

    setState(() => _isCheckingConnection = true);

    if (!mounted) return;
    final navigatorContext = Navigator.of(context);
    
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.purple[700]!),
              ),
              const SizedBox(height: 16),
              const Text('Memeriksa koneksi...'),
            ],
          ),
        ),
      ),
    );

    try {
      // Gunakan fungsi checkApiStatus dari ApiService
      final status = await ApiService.checkApiStatus();

      // Check mounted sebelum operasi UI
      if (!mounted) return;
      
      // Close loading dialog menggunakan navigator reference
      navigatorContext.pop();

      // Delay sedikit untuk memastikan dialog tertutup
      await Future.delayed(const Duration(milliseconds: 100));
      
      if (!mounted) return;

      final isConnected = status == "active";

      // Gunakan mounted context untuk show dialog
      if (mounted) {
        _showConnectionDialog(
          isConnected: isConnected,
          message: isConnected 
              ? 'Server terhubung dengan baik' 
              : 'Server tidak merespons',
          serverInfo: isConnected
              ? 'Status: Online\nServer siap menerima request'
              : 'Status: Offline\nPastikan server Flask berjalan',
        );
      }
    } catch (e) {
      if (!mounted) return;
      
      navigatorContext.pop();
      
      await Future.delayed(const Duration(milliseconds: 100));
      
      if (!mounted) return;
      
      if (mounted) {
        _showConnectionDialog(
          isConnected: false,
          message: 'Error saat memeriksa koneksi',
          serverInfo: e.toString(),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isCheckingConnection = false);
      }
    }
  }

  void _showConnectionDialog({
    required bool isConnected,
    required String message,
    required String serverInfo,
  }) {
    if (!mounted) return;
    
    showDialog(
      context: context, // Gunakan context dari State
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isConnected ? Colors.green[100] : Colors.red[100],
                shape: BoxShape.circle,
              ),
              child: Icon(
                isConnected ? Icons.check_circle : Icons.error,
                color: isConnected ? Colors.green[700] : Colors.red[700],
                size: 32,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                isConnected ? 'Terhubung' : 'Tidak Terhubung',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isConnected ? Colors.green[700] : Colors.red[700],
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 8),
                      Text(
                        'Detail:',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    serverInfo,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ),
            if (!isConnected) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.tips_and_updates, 
                        size: 18, 
                        color: Colors.orange[700]),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Pastikan server Flask berjalan',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.orange[900],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (!isConnected)
          TextButton.icon(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _checkServerConnection(context); // Pass context dari State
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Coba Lagi'),
            style: TextButton.styleFrom(
              foregroundColor: Colors.purple[700],
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: isConnected ? Colors.green[700] : Colors.grey[500],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Selamat Datang!',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[800],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Deteksi Penyakit Daun Anggur',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () => _checkServerConnection(context),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.1),
                              spreadRadius: 1,
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.wifi_find_outlined,
                          color: Color(0xFF9810FA),
                          size: 28,
                        ),
                      ),
                    )
                  ],
                ),

                const SizedBox(height: 24),

                // Info Card (Jam, Tanggal, Suhu)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.purple[700]!,
                        Colors.purple[500]!,
                        // Color.fromARGB(255, 158, 32, 248),
                        // Color(0xFFAD46FF),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.purple.withOpacity(0.3),
                        spreadRadius: 1,
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _currentTime,
                                style: const TextStyle(
                                  fontSize: 48,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _currentDate,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white.withOpacity(0.9),
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Icon(
                              _timeIcon!.icon,
                              color: Colors.white,
                              size: 50,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                // Menu Title
                Text(
                  'Fitur Utama',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),

                const SizedBox(height: 16),

                // Menu Grid (4 Icons)
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  children: [
                    _buildMenuCard(
                      context,
                      icon: Icons.camera_alt_outlined,
                      title: 'Scan Daun',
                      subtitle: 'Deteksi penyakit',
                      color: Colors.green,
                      onTap: () {
                        // Navigate to scan page
                        print('Navigate to Scan Page');
                      },
                    ),
                    _buildMenuCard(
                      context,
                      icon: Icons.chat_bubble_outline,
                      title: 'Chatbot',
                      subtitle: 'Konsultasi AI',
                      color: Colors.blue,
                      onTap: () {
                        // Navigate to chatbot page
                        print('Navigate to Chatbot Page');
                      },
                    ),
                    _buildMenuCard(
                      context,
                      icon: Icons.history,
                      title: 'Riwayat',
                      subtitle: 'Lihat history',
                      color: Colors.orange,
                      onTap: () {
                        // Navigate to history page
                        print('Navigate to History Page');
                      },
                    ),
                    _buildMenuCard(
                      context,
                      icon: Icons.menu_book,
                      title: 'Panduan Aplikasi',
                      subtitle: 'Cara Penggunaan',
                      color: Colors.red,
                      onTap: () {
                        // Navigate to guide page
                        print('Navigate to Guide Page');
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // Tips Section
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        spreadRadius: 1,
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.lightbulb_outline,
                            color: Colors.amber[700],
                            size: 24,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Tips Hari Ini',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[800],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Periksa daun anggur Anda secara rutin setiap pagi untuk mendeteksi tanda-tanda penyakit lebih awal. Pencegahan lebih baik daripada pengobatan!',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 10,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                icon,
                size: 40,
                color: color,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

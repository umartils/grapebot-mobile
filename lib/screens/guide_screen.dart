import 'package:flutter/material.dart';

class InfoScreen extends StatefulWidget {
  const InfoScreen({Key? key}) : super(key: key);

  @override
  State<InfoScreen> createState() => _InfoScreenState();
}

class _InfoScreenState extends State<InfoScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<GuideStep> _guides = [
    GuideStep(
      title: 'Selamat Datang di GrapeBot!',
      description: 'Aplikasi Android berbasis AI yang membantu Anda mengidentifikasi dan mengatasi masalah pada tanaman anggur.',
      icon: Icons.info_outline_rounded,
      color: Colors.purple,
      tips: [
        'Gunakan foto yang jelas untuk hasil terbaik',
        'Pastikan pencahayaan cukup saat mengambil foto',
        'Fokuskan kamera pada area yang bermasalah',
      ],
    ),
    GuideStep(
      title: 'Cara Scan Daun',
      description: 'Ambil foto daun anggur untuk deteksi otomatis penyakit menggunakan AI.',
      icon: Icons.camera_alt,
      color: Colors.green,
      steps: [
        'Buka halaman Chat',
        'Tap icon kamera atau galeri',
        'Ambil foto daun yang ingin diperiksa',
        'AI akan menganalisis dan memberikan hasil',
        'Lihat diagnosis dan rekomendasi pengobatan',
      ],
      tips: [
        'Ambil foto dari jarak 20-30 cm',
        'Pastikan seluruh daun terlihat jelas',
        'Hindari bayangan yang menutupi daun',
      ],
    ),
    GuideStep(
      title: 'Menggunakan Chatbot',
      description: 'Konsultasikan masalah tanaman anggur Anda dengan AI assistant.',
      icon: Icons.chat_bubble,
      color: Colors.blue,
      steps: [
        'Buka menu Chat dari bottom navigation',
        'Ketik pertanyaan atau keluhan Anda',
        'Kirim foto daun jika diperlukan',
        'AI akan memberikan jawaban dan solusi',
        'Lanjutkan percakapan untuk detail lebih',
      ],
      tips: [
        'Deskripsikan gejala dengan detail',
        'Sebutkan berapa lama gejala muncul',
        'Tanyakan tentang pencegahan dan perawatan',
      ],
    ),
    GuideStep(
      title: 'Melihat Riwayat',
      description: 'Akses kembali percakapan dan diagnosis sebelumnya.',
      icon: Icons.history,
      color: Colors.orange,
      steps: [
        'Buka menu History',
        'Lihat daftar percakapan sebelumnya',
        'Tap pada room chat untuk membuka',
        'Lanjutkan percakapan dari riwayat',
        'Data tersimpan berdasarkan device',
      ],
      tips: [
        'Gunakan search untuk cari chat lama',
        'Swipe untuk hapus riwayat (segera hadir)',
        'History membantu tracking perkembangan',
      ],
    ),
    GuideStep(
      title: 'Fitur Home',
      description: 'Akses cepat ke semua fitur utama aplikasi.',
      icon: Icons.home,
      color: Colors.purple,
      steps: [
        'Lihat info waktu, tanggal, dan cuaca',
        'Akses Scan Daun untuk deteksi cepat',
        'Buka Chatbot untuk konsultasi',
        'Cek Riwayat percakapan',
        'Baca Panduan lengkap penyakit',
      ],
      tips: [
        'Home adalah pusat kontrol aplikasi',
        'Tips harian muncul di bagian bawah',
        'Update cuaca membantu perencanaan',
      ],
    ),
    GuideStep(
      title: 'Tips & Best Practices',
      description: 'Dapatkan hasil maksimal dari GrapeBot.',
      icon: Icons.tips_and_updates,
      color: Colors.amber,
      tips: [
        'Lakukan scan rutin setiap minggu',
        'Dokumentasikan perkembangan dengan foto',
        'Konsultasi segera saat gejala muncul',
        'Ikuti rekomendasi pencegahan dari AI',
        'Simpan riwayat untuk referensi',
        'Gunakan cahaya natural saat foto',
        'Bersihkan lensa kamera sebelum scan',
      ],
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue[400]!, Colors.blue[700]!],
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(Icons.menu_book, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Cara Penggunaan',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  Text(
                    'Panduan lengkap GrapeBot',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${_currentPage + 1}/${_guides.length}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[700],
                ),
              ),
            ),
          ],
        ),
      ),

      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemCount: _guides.length,
                itemBuilder: (context, index) {
                  return _buildGuidePage(_guides[index]);
                },
              ),
            ),
            _buildPageIndicator(),
            // _buildNavigationButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildGuidePage(GuideStep guide) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      child: Column(
        children: [
          // Icon
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [guide.color.withOpacity(0.2), guide.color.withOpacity(0.1)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: guide.color.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Icon(
              guide.icon,
              size: 80,
              color: guide.color,
            ),
          ),
          const SizedBox(height: 17),

          // Title
          Text(
            guide.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
              height: 1.3,
            ),
          ),
          const SizedBox(height: 10),

          // Description
          Text(
            guide.description,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
              height: 1.6,
            ),
          ),
          const SizedBox(height: 15),

          // Steps
          if (guide.steps != null && guide.steps!.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.format_list_numbered, color: guide.color),
                      const SizedBox(width: 8),
                      Text(
                        'Langkah-langkah:',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ...guide.steps!.asMap().entries.map((entry) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: guide.color.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                '${entry.key + 1}',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: guide.color,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                entry.value,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[700],
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Tips
          if (guide.tips.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.amber[100]!, Colors.orange[100]!],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.lightbulb, color: Colors.orange[700]),
                      const SizedBox(width: 8),
                      Text(
                        'Tips:',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange[900],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...guide.tips.map((tip) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.check_circle,
                            size: 18,
                            color: Colors.orange[700],
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              tip,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey[800],
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPageIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(_guides.length, (index) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: _currentPage == index ? 24 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: _currentPage == index
                  ? Colors.blue[500]
                  : Colors.grey[300],
              borderRadius: BorderRadius.circular(4),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          if (_currentPage > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  _pageController.previousPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                },
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  side: BorderSide(color: Colors.blue[700]!),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.arrow_back, size: 18, color: Colors.blue[700]),
                    const SizedBox(width: 6),
                    Text(
                      'Sebelumnya',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.blue[700],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (_currentPage > 0) const SizedBox(width: 12),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue[400]!, Colors.blue[700]!],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    if (_currentPage < _guides.length - 1) {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _currentPage == _guides.length - 1
                              ? 'Selesai'
                              : 'Selanjutnya',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.arrow_forward, size: 18, color: Colors.white),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class GuideStep {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final List<String>? steps;
  final List<String> tips;

  GuideStep({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    this.steps,
    this.tips = const [],
  });
}
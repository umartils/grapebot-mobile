import 'package:flutter/material.dart';

class PanduanScreen extends StatefulWidget {
  const PanduanScreen({Key? key}) : super(key: key);

  @override
  State<PanduanScreen> createState() => _PanduanScreenState();
}

class _PanduanScreenState extends State<PanduanScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';

  final List<DiseaseInfo> _diseases = [
    DiseaseInfo(
      name: 'Black Rot',
      scientificName: 'Guignardia bidwellii',
      severity: 'Tinggi',
      symptoms: [
        'Bercak coklat kemerahan pada daun',
        'Buah mengering dan berkerut (mumifikasi)',
        'Lesi berbentuk lingkaran dengan tepi gelap',
        'Pycnidia (titik hitam) pada area yang terinfeksi',
      ],
      causes: [
        'Jamur Guignardia bidwellii',
        'Kelembaban tinggi (di atas 85%)',
        'Suhu optimal 20-25°C',
        'Hujan berkepanjangan',
      ],
      treatments: [
        'Aplikasi fungisida berbasis tembaga',
        'Pemangkasan bagian tanaman yang terinfeksi',
        'Perbaikan drainase dan sirkulasi udara',
        'Sanitasi kebun dengan membersihkan debris',
      ],
      prevention: [
        'Gunakan varietas tahan penyakit',
        'Jaga jarak tanam yang cukup',
        'Hindari penyiraman berlebihan',
        'Aplikasi fungisida preventif',
      ],
      color: Colors.purple,
      icon: Icons.coronavirus_outlined,
    ),
    DiseaseInfo(
      name: 'Leaf Blight (Isariopsis)',
      scientificName: 'Isariopsis clavispora',
      severity: 'Sedang',
      symptoms: [
        'Bercak angular pada daun',
        'Warna coklat keabu-abuan',
        'Daun menguning dan gugur prematur',
        'Pertumbuhan jamur putih keabu-abuan',
      ],
      causes: [
        'Jamur Isariopsis clavispora',
        'Kelembaban tinggi',
        'Suhu hangat 24-28°C',
        'Drainase buruk',
      ],
      treatments: [
        'Aplikasi fungisida sistemik',
        'Pembuangan daun terinfeksi',
        'Meningkatkan sirkulasi udara',
        'Pengendalian kelembaban',
      ],
      prevention: [
        'Pemangkasan teratur untuk ventilasi',
        'Hindari pemupukan nitrogen berlebih',
        'Monitoring rutin',
        'Rotasi fungisida',
      ],
      color: Colors.orange,
      icon: Icons.eco_outlined,
    ),
    DiseaseInfo(
      name: 'Healthy (Sehat)',
      scientificName: '-',
      severity: 'Normal',
      symptoms: [
        'Daun berwarna hijau cerah dan segar',
        'Tidak ada bercak atau lesi',
        'Pertumbuhan normal dan seragam',
        'Tekstur daun halus dan tidak kering',
      ],
      causes: [
        'Perawatan yang baik',
        'Nutrisi seimbang',
        'Kondisi lingkungan optimal',
        'Tidak ada infeksi patogen',
      ],
      treatments: [
        'Tidak diperlukan perawatan khusus',
        'Lanjutkan perawatan rutin',
        'Monitoring berkala',
        'Pertahankan kondisi optimal',
      ],
      prevention: [
        'Pemupukan teratur dan seimbang',
        'Penyiraman yang cukup',
        'Pemangkasan sanitasi',
        'Inspeksi rutin untuk deteksi dini',
      ],
      color: Colors.green,
      icon: Icons.check_circle_outline,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<DiseaseInfo> get _filteredDiseases {
    if (_searchQuery.isEmpty) return _diseases;
    return _diseases.where((disease) =>
      disease.name.toLowerCase().contains(_searchQuery.toLowerCase())
    ).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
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
            child: const Icon(Icons.info_outline, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Pusat Informasi',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.purple[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${_diseases.length} Penyakit',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.purple[700],
                ),
              ),
            ),
          ],
        )
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Column(
                children: [
                  const SizedBox(height: 3),
                  // Search Bar
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: TextField(
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                      decoration: InputDecoration(
                        hintText: 'Cari penyakit...',
                        hintStyle: TextStyle(color: Colors.grey[400]),
                        prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 15,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Tab Bar
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: TabBar(
                      controller: _tabController,
                      indicator: BoxDecoration(
                        color: Colors.purple[700],
                        borderRadius: BorderRadius.circular(15),
                      ),
                      labelColor: Colors.white,
                      unselectedLabelColor: Colors.grey[600],
                      labelStyle: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      tabs: const [
                        Tab(text: 'Daftar Penyakit'),
                        Tab(text: 'Panduan Umum'),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Tab 1: Disease List
                  _buildDiseaseList(),
                  // Tab 2: General Guide
                  _buildGeneralGuide(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiseaseList() {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: _filteredDiseases.length,
      itemBuilder: (context, index) {
        final disease = _filteredDiseases[index];
        return _buildDiseaseCard(disease);
      },
    );
  }

  Widget _buildDiseaseCard(DiseaseInfo disease) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            _showDiseaseDetail(disease);
          },
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: disease.color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        disease.icon,
                        color: disease.color,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            disease.name,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[800],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            disease.scientificName,
                            style: TextStyle(
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _getSeverityColor(disease.severity),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        disease.severity,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Gejala Utama:',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 8),
                ...disease.symptoms.take(2).map((symptom) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      Icon(
                        Icons.fiber_manual_record,
                        size: 6,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          symptom,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'Lihat Detail',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: disease.color,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward,
                      size: 16,
                      color: disease.color,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGeneralGuide() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _buildGuideSection(
          icon: Icons.warning_amber_outlined,
          title: 'Cara Mendeteksi Penyakit',
          color: Colors.orange,
          items: [
            'Periksa daun secara rutin setiap pagi',
            'Perhatikan perubahan warna atau tekstur',
            'Cek bagian bawah daun untuk jamur/hama',
            'Dokumentasikan dengan foto untuk tracking',
          ],
        ),
        const SizedBox(height: 16),
        _buildGuideSection(
          icon: Icons.health_and_safety_outlined,
          title: 'Pencegahan Umum',
          color: Colors.green,
          items: [
            'Jaga kebersihan area penanaman',
            'Pastikan sirkulasi udara baik',
            'Hindari kelembaban berlebih',
            'Gunakan pupuk seimbang',
            'Lakukan pemangkasan rutin',
          ],
        ),
        const SizedBox(height: 16),
        _buildGuideSection(
          icon: Icons.local_hospital_outlined,
          title: 'Penanganan Awal',
          color: Colors.red,
          items: [
            'Isolasi tanaman yang terinfeksi',
            'Buang bagian yang sakit segera',
            'Gunakan sarung tangan saat menangani',
            'Bersihkan alat pemangkas setelah digunakan',
            'Konsultasi dengan ahli jika perlu',
          ],
        ),
        const SizedBox(height: 16),
        _buildTipCard(),
      ],
    );
  }

  Widget _buildGuideSection({
    required IconData icon,
    required String title,
    required Color color,
    required List<String> items,
  }) {
    return Container(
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
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 6),
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700],
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildTipCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue[400]!, Colors.blue[600]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.lightbulb,
            color: Colors.white,
            size: 40,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tips Pro',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Gunakan fitur scan untuk deteksi lebih akurat dan konsultasi dengan chatbot untuk solusi spesifik.',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withOpacity(0.9),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getSeverityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'tinggi':
        return Colors.red;
      case 'sedang':
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  void _showDiseaseDetail(DiseaseInfo disease) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, controller) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          child: ListView(
            controller: controller,
            padding: const EdgeInsets.all(24),
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: disease.color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(
                      disease.icon,
                      color: disease.color,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          disease.name,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[800],
                          ),
                        ),
                        Text(
                          disease.scientificName,
                          style: TextStyle(
                            fontSize: 14,
                            fontStyle: FontStyle.italic,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildDetailSection('Gejala', disease.symptoms, Icons.sick),
              _buildDetailSection('Penyebab', disease.causes, Icons.bug_report),
              _buildDetailSection('Pengobatan', disease.treatments, Icons.medical_services),
              _buildDetailSection('Pencegahan', disease.prevention, Icons.shield),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailSection(String title, List<String> items, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.purple[700], size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...items.map((item) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 8),
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: Colors.purple[700],
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  item,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        )),
        const SizedBox(height: 20),
      ],
    );
  }
}

class DiseaseInfo {
  final String name;
  final String scientificName;
  final String severity;
  final List<String> symptoms;
  final List<String> causes;
  final List<String> treatments;
  final List<String> prevention;
  final Color color;
  final IconData icon;

  DiseaseInfo({
    required this.name,
    required this.scientificName,
    required this.severity,
    required this.symptoms,
    required this.causes,
    required this.treatments,
    required this.prevention,
    required this.color,
    required this.icon,
  });
}
import 'package:flutter/material.dart';
import '../models/jasa_model.dart';
import '../models/kriteria_model.dart';
import '../models/penilaian_model.dart';
import '../services/local_database.dart';
import '../utils/saw_calculation.dart';
import 'hasil_screen.dart';

class PenilaianScreen extends StatefulWidget {
  final Jasa jasa;

  const PenilaianScreen({super.key, required this.jasa});

  @override
  State<PenilaianScreen> createState() => _PenilaianScreenState();
}

class _PenilaianScreenState extends State<PenilaianScreen> {
  List<Kriteria> _kriteriaList = [];
  late Map<int, double> _nilaiMap;
  late Map<int, double> _bobotMap;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _nilaiMap = {};
    _bobotMap = {};
    _loadData();
  }

  Future<void> _loadData() async {
    final kriteriaList = await LocalDatabase.getKriteria();
    setState(() {
      _kriteriaList = kriteriaList;
      for (var kriteria in _kriteriaList) {
        _nilaiMap[kriteria.id!] = 5.0;
        _bobotMap[kriteria.id!] = kriteria.bobotDefault;
      }
      _isLoading = false;
    });
  }

  bool _simpanDanHitung() {
    bool allRated = true;
    for (var kriteria in _kriteriaList) {
      if (_nilaiMap[kriteria.id!] == null || _nilaiMap[kriteria.id!] == 0) {
        allRated = false;
        break;
      }
    }

    if (!allRated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mohon beri penilaian untuk semua kriteria'),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }

    final allKriteria = _kriteriaList;
    final bobotMap = <int, double>{};
    for (var k in allKriteria) {
      bobotMap[k.id!] = k.bobotDefault;
    }

    final jasaId = widget.jasa.id!;

    final newPenilaianList = _nilaiMap.entries.map((entry) {
      return Penilaian(
        userId: 1,
        jasaId: jasaId,
        kriteriaId: entry.key,
        nilai: entry.value,
      );
    }).toList();

    LocalDatabase.addPenilaian(newPenilaianList);

    final hasilList = SAWCalculation.hitungRanking(
      penilaianPerJasa: {
        jasaId: newPenilaianList,
      },
      listKriteria: allKriteria,
      bobotMap: bobotMap,
      userId: 1,
    );

    final skorAkhir = hasilList.isNotEmpty ? hasilList.first.skorAkhir : 0.0;
    final ranking = hasilList.isNotEmpty ? hasilList.first.ranking ?? 1 : 1;

    final namaKriteriaMap = <String, String>{};
    for (var k in _kriteriaList) {
      namaKriteriaMap[k.id.toString()] = k.namaKriteria;
    }

    LocalDatabase.addRiwayatPenilaian(
      jasaId: jasaId,
      namaJasa: widget.jasa.namaJasa,
      nilaiPerKriteria: _nilaiMap,
      namaKriteriaMap: namaKriteriaMap,
      skorAkhir: skorAkhir,
      ranking: ranking,
      totalJasa: 1,
    );

    return true;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Beri Penilaian'),
          backgroundColor: const Color(0xFF6C63FF),
          foregroundColor: Colors.white,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_kriteriaList.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Beri Penilaian'),
          backgroundColor: const Color(0xFF6C63FF),
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.rule, size: 80, color: Colors.grey[300]),
              const SizedBox(height: 16),
              Text(
                'Belum ada kriteria',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[500]),
              ),
              const SizedBox(height: 8),
              Text(
                'Tambahkan kriteria terlebih dahulu di menu Kelola Kriteria',
                style: TextStyle(color: Colors.grey[400]),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Beri Penilaian'),
        backgroundColor: const Color(0xFF6C63FF),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF6C63FF).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: const Color(0xFF6C63FF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.camera_alt, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.jasa.namaJasa,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Text(
                          widget.jasa.alamat,
                          style: TextStyle(color: Colors.grey[600], fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.blue, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Geser slider untuk memberi penilaian 1-10',
                      style: TextStyle(color: Colors.blue[700], fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ..._kriteriaList.map((kriteria) => _buildKriteriaSlider(kriteria)),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total Bobot:', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(
                    '${(_bobotMap.values.fold(0.0, (sum, val) => sum + val) * 100).toInt()}%',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF6C63FF)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  final success = _simpanDanHitung();
                  if (success) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const HasilScreen()),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Penilaian berhasil disimpan!'),
                        backgroundColor: Color(0xFF6C63FF),
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 3,
                ),
                child: const Text(
                  'Simpan & Hitung',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKriteriaSlider(Kriteria kriteria) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                kriteria.namaKriteria,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF6C63FF).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${_nilaiMap[kriteria.id!]?.toInt() ?? 5}',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF6C63FF)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            kriteria.deskripsi ?? '',
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
          const SizedBox(height: 8),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: const Color(0xFF6C63FF),
              inactiveTrackColor: Colors.grey[300],
              thumbColor: const Color(0xFF6C63FF),
              overlayColor: const Color(0xFF6C63FF).withValues(alpha: 0.2),
              trackHeight: 4,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
            ),
            child: Slider(
              value: _nilaiMap[kriteria.id!] ?? 5,
              min: 1,
              max: 10,
              divisions: 9,
              onChanged: (value) {
                setState(() {
                  _nilaiMap[kriteria.id!] = value;
                });
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                kriteria.tipe == 'cost' ? 'Murah' : 'Rendah',
                style: TextStyle(fontSize: 10, color: Colors.grey[600]),
              ),
              Text(
                kriteria.tipe == 'cost' ? 'Mahal' : 'Tinggi',
                style: TextStyle(fontSize: 10, color: Colors.grey[600]),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../models/hasil_model.dart';
import '../models/kriteria_model.dart';
import '../services/mock_data.dart';
import '../utils/saw_calculation.dart';

class HasilScreen extends StatefulWidget {
  const HasilScreen({super.key});

  @override
  State<HasilScreen> createState() => _HasilScreenState();
}

class _HasilScreenState extends State<HasilScreen> {
  late List<HasilPerhitungan> _hasilList;
  late List<Kriteria> _kriteriaList;

  @override
  void initState() {
    super.initState();
    _kriteriaList = MockData.getKriteria();
    _hitungSAW();
  }

  void _hitungSAW() {
    final penilaianData = MockData.getPenilaian();
    final bobotMap = <int, double>{};

    for (var kriteria in _kriteriaList) {
      bobotMap[kriteria.id!] = kriteria.bobotDefault;
    }

    _hasilList = SAWCalculation.hitungRanking(
      penilaianPerJasa: penilaianData,
      listKriteria: _kriteriaList,
      bobotMap: bobotMap,
      userId: 1,
    );

    // Tambahkan info jasa
    final jasaList = MockData.getJasa();
    for (int i = 0; i < _hasilList.length; i++) {
      final jasa = jasaList.firstWhere((j) => j.id == _hasilList[i].jasaId);
      _hasilList[i] = HasilPerhitungan(
        id: _hasilList[i].id,
        userId: _hasilList[i].userId,
        jasaId: _hasilList[i].jasaId,
        skorAkhir: _hasilList[i].skorAkhir,
        ranking: _hasilList[i].ranking,
        namaJasa: jasa.namaJasa,
        avgRating: jasa.avgRating,
        totalReview: jasa.totalReview,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            const Text(
              'Hasil Ranking',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Jasa Foto & Video Terbaik untuk Kamu',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 20),
            // Metode Info
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calculate, color: Colors.blue, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Menggunakan Metode SAW (Simple Additive Weighting)',
                      style: TextStyle(color: Colors.blue[700], fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Ranking List
            ..._hasilList.asMap().entries.map((entry) {
              final index = entry.key;
              final hasil = entry.value;
              return _buildRankingCard(hasil, index + 1);
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildRankingCard(HasilPerhitungan hasil, int position) {
    Color medalColor;
    String medalEmoji;

    switch (position) {
      case 1:
        medalColor = Colors.amber;
        medalEmoji = '🥇';
        break;
      case 2:
        medalColor = Colors.grey;
        medalEmoji = '🥈';
        break;
      case 3:
        medalColor = Colors.brown;
        medalEmoji = '🥉';
        break;
      default:
        medalColor = Colors.grey[400]!;
        medalEmoji = '$position';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: position == 1
                ? Colors.amber.withValues(alpha: 0.2)
                : Colors.grey.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
        border: position == 1
            ? Border.all(color: Colors.amber.withValues(alpha: 0.5), width: 2)
            : null,
      ),
      child: Row(
        children: [
          // Medal
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: medalColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                medalEmoji,
                style: const TextStyle(fontSize: 24),
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasil.namaJasa ?? 'Jasa ${hasil.jasaId}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      '${hasil.avgRating ?? 0} (${hasil.totalReview ?? 0} review)',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Score Bar
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: hasil.skorAkhir,
                          backgroundColor: Colors.grey[200],
                          valueColor: AlwaysStoppedAnimation<Color>(
                            position == 1 ? Colors.amber : const Color(0xFF6C63FF),
                          ),
                          minHeight: 8,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${(hasil.skorAkhir * 100).toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: position == 1 ? Colors.amber : const Color(0xFF6C63FF),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

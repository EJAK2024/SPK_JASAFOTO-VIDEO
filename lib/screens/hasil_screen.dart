import 'package:flutter/material.dart';
import '../models/hasil_model.dart';
import '../models/jasa_model.dart';
import '../services/local_database.dart';
import '../utils/saw_calculation.dart';
import 'jasa_detail_screen.dart';

class HasilScreen extends StatefulWidget {
  final bool showAppBar;
  const HasilScreen({super.key, this.showAppBar = true});

  @override
  State<HasilScreen> createState() => _HasilScreenState();
}

class _HasilScreenState extends State<HasilScreen> {
  List<HasilPerhitungan> _hasilList = [];
  List<Jasa> _jasaList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final kriteriaList = await LocalDatabase.getKriteria();
    final jasaList = await LocalDatabase.getJasa();
    final penilaianData = await LocalDatabase.getPenilaianPerJasa();

    final bobotMap = <int, double>{};
    for (var kriteria in kriteriaList) {
      bobotMap[kriteria.id!] = kriteria.bobotDefault;
    }

    var hasilList = SAWCalculation.hitungRanking(
      penilaianPerJasa: penilaianData,
      listKriteria: kriteriaList,
      bobotMap: bobotMap,
      userId: 1,
    );

    for (int i = 0; i < hasilList.length; i++) {
      final jasa = jasaList.firstWhere(
        (j) => j.id == hasilList[i].jasaId,
        orElse: () => Jasa(namaJasa: 'Unknown', alamat: ''),
      );
      hasilList[i] = HasilPerhitungan(
        id: hasilList[i].id,
        userId: hasilList[i].userId,
        jasaId: hasilList[i].jasaId,
        skorAkhir: hasilList[i].skorAkhir,
        ranking: hasilList[i].ranking,
        namaJasa: jasa.namaJasa,
        avgRating: jasa.avgRating,
        totalReview: jasa.totalReview,
      );
    }

    setState(() {
      _jasaList = jasaList;
      _hasilList = hasilList;
      _isLoading = false;
    });
  }

  Future<void> _toggleFavorite(int jasaId) async {
    final isFav = await LocalDatabase.isFavorite(jasaId);
    if (isFav) {
      await LocalDatabase.removeFavorite(jasaId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Dihapus dari favorit'), backgroundColor: Colors.red),
        );
      }
    } else {
      await LocalDatabase.addFavorite(jasaId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ditambahkan ke favorit'), backgroundColor: Color(0xFF6C63FF)),
        );
      }
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final content = _isLoading
        ? const Center(child: CircularProgressIndicator())
        : _hasilList.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.leaderboard, size: 80, color: Colors.grey[300]),
                    const SizedBox(height: 16),
                    Text(
                      'Belum ada penilaian',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[500]),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Beri penilaian pada jasa untuk melihat hasil ranking',
                      style: TextStyle(color: Colors.grey[400]),
                    ),
                  ],
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF6C63FF), Color(0xFF4A45B2)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          const Icon(Icons.emoji_events, color: Colors.amber, size: 48),
                          const SizedBox(height: 12),
                          const Text(
                            'Hasil Perhitungan SAW',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_hasilList.length} jasa telah dinilai',
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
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
                              'Metode SAW (Simple Additive Weighting)',
                              style: TextStyle(color: Colors.blue[700], fontSize: 12, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    ..._hasilList.asMap().entries.map((entry) {
                      final index = entry.key;
                      final hasil = entry.value;
                      return _buildRankingCard(hasil, index + 1);
                    }),
                  ],
                ),
              );

    if (widget.showAppBar) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Hasil Ranking'),
          backgroundColor: const Color(0xFF6C63FF),
          foregroundColor: Colors.white,
        ),
        body: content,
      );
    }

    return SafeArea(child: content);
  }

  Widget _buildRankingCard(HasilPerhitungan hasil, int position) {
    Color medalColor;
    String medalEmoji;
    Color bgColor;

    switch (position) {
      case 1:
        medalColor = Colors.amber;
        medalEmoji = '🥇';
        bgColor = Colors.amber.withValues(alpha: 0.05);
        break;
      case 2:
        medalColor = Colors.grey[600]!;
        medalEmoji = '🥈';
        bgColor = Colors.grey.withValues(alpha: 0.05);
        break;
      case 3:
        medalColor = Colors.brown;
        medalEmoji = '🥉';
        bgColor = Colors.brown.withValues(alpha: 0.05);
        break;
      default:
        medalColor = Colors.grey[400]!;
        medalEmoji = '$position';
        bgColor = Colors.white;
    }

    final jasa = _jasaList.firstWhere(
      (j) => j.id == hasil.jasaId,
      orElse: () => Jasa(namaJasa: 'Unknown', alamat: ''),
    );

    return FutureBuilder<bool>(
      future: LocalDatabase.isFavorite(hasil.jasaId),
      builder: (context, snapshot) {
        final isFav = snapshot.data ?? false;
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: position == 1
                    ? Colors.amber.withValues(alpha: 0.15)
                    : Colors.grey.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
            border: position == 1
                ? Border.all(color: Colors.amber.withValues(alpha: 0.3), width: 2)
                : Border.all(color: Colors.grey.withValues(alpha: 0.1)),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => JasaDetailScreen(jasa: jasa)),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: medalColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(medalEmoji, style: const TextStyle(fontSize: 24)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                hasil.namaJasa ?? 'Jasa ${hasil.jasaId}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.star, color: Colors.amber, size: 14),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${hasil.avgRating ?? 0}',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '(${hasil.totalReview ?? 0} review)',
                                    style: TextStyle(color: Colors.grey[500], fontSize: 12),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () => _toggleFavorite(hasil.jasaId),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isFav ? Colors.red.withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              isFav ? Icons.favorite : Icons.favorite_border,
                              color: isFav ? Colors.red : Colors.grey,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: hasil.skorAkhir,
                              backgroundColor: Colors.grey[200],
                              valueColor: AlwaysStoppedAnimation<Color>(
                                position == 1 ? Colors.amber : const Color(0xFF6C63FF),
                              ),
                              minHeight: 10,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${(hasil.skorAkhir * 100).toStringAsFixed(1)}%',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: position == 1 ? Colors.amber[700] : const Color(0xFF6C63FF),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

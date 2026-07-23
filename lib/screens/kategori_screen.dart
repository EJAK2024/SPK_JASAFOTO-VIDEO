import 'package:flutter/material.dart';
import '../models/jasa_model.dart';
import '../services/local_database.dart';
import 'jasa_detail_screen.dart';

class KategoriScreen extends StatefulWidget {
  final String kategoriNama;
  final IconData kategoriIcon;
  final Color kategoriColor;

  const KategoriScreen({
    super.key,
    required this.kategoriNama,
    required this.kategoriIcon,
    required this.kategoriColor,
  });

  @override
  State<KategoriScreen> createState() => _KategoriScreenState();
}

class _KategoriScreenState extends State<KategoriScreen> {
  List<Jasa> _filteredJasa = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadJasa();
  }

  Future<void> _loadJasa() async {
    final allJasa = await LocalDatabase.getJasa();
    final lowerKategori = widget.kategoriNama.toLowerCase();

    final filtered = allJasa.where((jasa) {
      final lowerNama = jasa.namaJasa.toLowerCase();
      final lowerDeskripsi = (jasa.deskripsi ?? '').toLowerCase();

      if (lowerKategori.contains('foto') && lowerKategori.contains('prewedding')) {
        return lowerNama.contains('foto') ||
            lowerNama.contains('photo') ||
            lowerNama.contains('studio') ||
            lowerDeskripsi.contains('foto') ||
            lowerDeskripsi.contains('prewedding');
      }
      if (lowerKategori.contains('video') && lowerKategori.contains('prewedding')) {
        return lowerNama.contains('video') ||
            lowerNama.contains('cinema') ||
            lowerDeskripsi.contains('video') ||
            lowerDeskripsi.contains('prewedding');
      }
      if (lowerKategori.contains('foto') && lowerKategori.contains('wisuda')) {
        return lowerNama.contains('foto') ||
            lowerNama.contains('photo') ||
            lowerNama.contains('wisuda') ||
            lowerDeskripsi.contains('foto') ||
            lowerDeskripsi.contains('wisuda');
      }
      if (lowerKategori.contains('video') && lowerKategori.contains('wisuda')) {
        return lowerNama.contains('video') ||
            lowerNama.contains('cinema') ||
            lowerNama.contains('wisuda') ||
            lowerDeskripsi.contains('video') ||
            lowerDeskripsi.contains('wisuda');
      }
      return true;
    }).toList();

    setState(() {
      _filteredJasa = filtered;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.kategoriNama),
        backgroundColor: const Color(0xFF6C63FF),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _filteredJasa.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(widget.kategoriIcon, size: 80, color: Colors.grey[300]),
                      const SizedBox(height: 16),
                      Text(
                        'Belum ada jasa',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[500]),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Jasa ${widget.kategoriNama} belum tersedia',
                        style: TextStyle(color: Colors.grey[400]),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _filteredJasa.length,
                  itemBuilder: (context, index) {
                    return _buildJasaCard(_filteredJasa[index]);
                  },
                ),
    );
  }

  Widget _buildJasaCard(Jasa jasa) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => JasaDetailScreen(jasa: jasa)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    widget.kategoriColor.withValues(alpha: 0.8),
                    widget.kategoriColor.withValues(alpha: 0.5),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(widget.kategoriIcon, color: Colors.white, size: 35),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    jasa.namaJasa,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        '${jasa.avgRating}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${jasa.totalReview} review',
                        style: TextStyle(color: Colors.grey[500], fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.location_on, color: Colors.grey[400], size: 14),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          jasa.alamat,
                          style: TextStyle(color: Colors.grey[500], fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

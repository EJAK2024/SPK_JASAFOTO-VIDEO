import 'package:flutter/material.dart';
import '../screens/splash_screen.dart';
import 'edit_profil_screen.dart';
import 'riwayat_penilaian_screen.dart';
import 'favorit_screen.dart';
import '../services/local_database.dart';

class ProfilScreen extends StatefulWidget {
  final String userNama;
  final String userEmail;
  const ProfilScreen({super.key, required this.userNama, required this.userEmail});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  String _nama = '';
  String _email = '';
  String _role = 'user';
  String _fotoProfil = '';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = await LocalDatabase.getCurrentUser();
    if (user != null) {
      setState(() {
        _nama = user['nama'] ?? widget.userNama;
        _email = user['email'] ?? widget.userEmail;
        _role = user['role'] ?? 'user';
        _fotoProfil = user['fotoProfil'] ?? '';
      });
    } else {
      setState(() {
        _nama = widget.userNama;
        _email = widget.userEmail;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Profile Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF6C63FF), Color(0xFF4A45B2)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  // Avatar
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: _fotoProfil.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Image.asset(
                              _fotoProfil,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.person,
                                size: 40,
                                color: Color(0xFF6C63FF),
                              ),
                            ),
                          )
                        : const Icon(
                            Icons.person,
                            size: 40,
                            color: Color(0xFF6C63FF),
                          ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _nama,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _email,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: _role == 'admin'
                          ? Colors.amber.withValues(alpha: 0.3)
                          : Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _role == 'admin' ? Icons.shield : Icons.person,
                          size: 14,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _role == 'admin' ? 'Admin' : 'User',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Menu Items
            _buildMenuItem(
              context,
              Icons.edit,
              'Edit Profil',
              'Ubah data diri anda',
              () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const EditProfilScreen()),
                );
                if (result == true) {
                  _loadProfile();
                }
              },
            ),
            _buildMenuItem(
              context,
              Icons.history,
              'Riwayat Penilaian',
              'Lihat penilaian sebelumnya',
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const RiwayatPenilaianScreen()),
                );
              },
            ),
            _buildMenuItem(
              context,
              Icons.favorite,
              'Favorit',
              'Jasa foto/video favorit',
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const FavoritScreen()),
                );
              },
            ),
            _buildMenuItem(
              context,
              Icons.notifications,
              'Notifikasi',
              'Pengaturan notifikasi',
              () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Fitur notifikasi segera hadir'),
                    backgroundColor: Color(0xFF6C63FF),
                  ),
                );
              },
            ),
            _buildMenuItem(
              context,
              Icons.help,
              'Bantuan',
              'FAQ dan dukungan',
              () {
                _showBantuanDialog(context);
              },
            ),
            _buildMenuItem(
              context,
              Icons.info,
              'Tentang Aplikasi',
              'MemoryLens_ v1.0.0',
              () {
                _showTentangDialog(context);
              },
            ),
            const SizedBox(height: 16),
            // Logout Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Logout'),
                      content: const Text('Apakah anda yakin ingin keluar?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Batal'),
                        ),
                        TextButton(
                          onPressed: () async {
                            await LocalDatabase.clearCurrentUser();
                            if (context.mounted) {
                              Navigator.pop(context);
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const SplashScreen(),
                                ),
                              );
                            }
                          },
                          child: const Text(
                            'Logout',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  );
                },
                icon: const Icon(Icons.logout, color: Colors.red),
                label: const Text(
                  'Logout',
                  style: TextStyle(color: Colors.red),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFF6C63FF).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: const Color(0xFF6C63FF)),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: Colors.grey[600], fontSize: 12),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }

  void _showBantuanDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bantuan'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildFAQ('Bagaimana cara menilai jasa?', 'Buka detail jasa lalu klik tombol "Beri Penilaian". Geser slider untuk memberi nilai 1-10 pada setiap kriteria.'),
              _buildFAQ('Apa itu metode SAW?', 'SAW (Simple Additive Weighting) adalah metode pengambilan keputusan dengan mengalikan bobot kriteria dengan nilai normalisasi.'),
              _buildFAQ('Bagaimana cara menyimpan favorit?', 'Klik ikon hati pada hasil ranking untuk menambahkan atau menghapus dari favorit.'),
              _buildFAQ('Dimana saya melihat riwayat penilaian?', 'Buka menu Profil lalu pilih "Riwayat Penilaian".'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Widget _buildFAQ(String question, String answer) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            answer,
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
          const Divider(),
        ],
      ),
    );
  }

  void _showTentangDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFF6C63FF),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.camera_alt, color: Colors.white),
            ),
            const SizedBox(width: 12),
            const Text('MemoryLens_'),
          ],
        ),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('SPK Pemilihan Jasa Foto & Video Terbaik untuk Mahasiswa'),
            const SizedBox(height: 12),
            Text('Versi 1.0.0', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
            const SizedBox(height: 4),
            Text('Metode: SAW (Simple Additive Weighting)', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}

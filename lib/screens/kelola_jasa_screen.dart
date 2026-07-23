import 'package:flutter/material.dart';
import '../models/jasa_model.dart';
import '../services/local_database.dart';

class KelolaJasaScreen extends StatefulWidget {
  const KelolaJasaScreen({super.key});

  @override
  State<KelolaJasaScreen> createState() => _KelolaJasaScreenState();
}

class _KelolaJasaScreenState extends State<KelolaJasaScreen> {
  List<Jasa> _jasaList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadJasa();
  }

  Future<void> _loadJasa() async {
    final list = await LocalDatabase.getJasa();
    setState(() {
      _jasaList = list;
      _isLoading = false;
    });
  }

  void _showForm({Jasa? jasa}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _FormJasaScreen(
          jasa: jasa,
          onSaved: () {
            _loadJasa();
          },
        ),
      ),
    );
  }

  void _confirmDelete(Jasa jasa) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Jasa'),
        content: Text(
          'Menghapus "${jasa.namaJasa}" akan menghapus semua penilaian dan review terkait. Lanjutkan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () async {
              await LocalDatabase.deleteJasa(jasa.id!);
              if (ctx.mounted) Navigator.pop(ctx);
              _loadJasa();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Jasa berhasil dihapus'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Jasa'),
        backgroundColor: const Color(0xFF6C63FF),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _jasaList.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.store, size: 80, color: Colors.grey[300]),
                      const SizedBox(height: 16),
                      Text(
                        'Belum ada jasa',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[500]),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tambahkan jasa foto/video untuk dinilai',
                        style: TextStyle(color: Colors.grey[400]),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _jasaList.length,
                  itemBuilder: (ctx, index) {
                    final j = _jasaList[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    const Color(0xFF6C63FF).withValues(alpha: 0.8),
                                    const Color(0xFF4A45B2).withValues(alpha: 0.5),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.camera_alt, color: Colors.white, size: 28),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    j.namaJasa,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    j.alamat,
                                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(Icons.star, color: Colors.amber, size: 14),
                                      const SizedBox(width: 2),
                                      Text(
                                        '${j.avgRating ?? 0}',
                                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                                      ),
                                      const SizedBox(width: 8),
                                      Icon(Icons.location_on, color: Colors.grey[400], size: 12),
                                      const SizedBox(width: 2),
                                      Text(
                                        '${j.distance ?? 0} km',
                                        style: TextStyle(color: Colors.grey[500], fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Color(0xFF6C63FF), size: 20),
                                  onPressed: () => _showForm(jasa: j),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                                  onPressed: () => _confirmDelete(j),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(),
        backgroundColor: const Color(0xFF6C63FF),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

// ==================== FORM SCREEN ====================
class _FormJasaScreen extends StatefulWidget {
  final Jasa? jasa;
  final VoidCallback onSaved;

  const _FormJasaScreen({this.jasa, required this.onSaved});

  @override
  State<_FormJasaScreen> createState() => _FormJasaScreenState();
}

class _FormJasaScreenState extends State<_FormJasaScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _namaCtrl;
  late TextEditingController _deskripsiCtrl;
  late TextEditingController _alamatCtrl;
  late TextEditingController _noHpCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _jamCtrl;
  late TextEditingController _jarakCtrl;

  @override
  void initState() {
    super.initState();
    _namaCtrl = TextEditingController(text: widget.jasa?.namaJasa ?? '');
    _deskripsiCtrl = TextEditingController(text: widget.jasa?.deskripsi ?? '');
    _alamatCtrl = TextEditingController(text: widget.jasa?.alamat ?? '');
    _noHpCtrl = TextEditingController(text: widget.jasa?.noHp ?? '');
    _emailCtrl = TextEditingController(text: widget.jasa?.email ?? '');
    _jamCtrl = TextEditingController(text: widget.jasa?.jamOperasional ?? '');
    _jarakCtrl = TextEditingController(
      text: widget.jasa?.distance != null ? widget.jasa!.distance.toString() : '',
    );
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _deskripsiCtrl.dispose();
    _alamatCtrl.dispose();
    _noHpCtrl.dispose();
    _emailCtrl.dispose();
    _jamCtrl.dispose();
    _jarakCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.jasa == null ? 'Tambah Jasa' : 'Edit Jasa'),
        backgroundColor: const Color(0xFF6C63FF),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildField(_namaCtrl, 'Nama Jasa', Icons.store, required: true),
              const SizedBox(height: 12),
              _buildField(_deskripsiCtrl, 'Deskripsi', Icons.description),
              const SizedBox(height: 12),
              _buildField(_alamatCtrl, 'Alamat', Icons.location_on, required: true),
              const SizedBox(height: 12),
              _buildField(_noHpCtrl, 'No. HP', Icons.phone),
              const SizedBox(height: 12),
              _buildField(_emailCtrl, 'Email', Icons.email),
              const SizedBox(height: 12),
              _buildField(_jamCtrl, 'Jam Operasional', Icons.access_time),
              const SizedBox(height: 12),
              _buildField(_jarakCtrl, 'Jarak dari Kampus (km)', Icons.route, isNumber: true),
              const SizedBox(height: 24),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: () async {
                    if (!_formKey.currentState!.validate()) return;

                    final jasa = Jasa(
                      id: widget.jasa?.id,
                      namaJasa: _namaCtrl.text.trim(),
                      deskripsi: _deskripsiCtrl.text.trim(),
                      alamat: _alamatCtrl.text.trim(),
                      noHp: _noHpCtrl.text.trim(),
                      email: _emailCtrl.text.trim(),
                      jamOperasional: _jamCtrl.text.trim(),
                      distance: double.tryParse(_jarakCtrl.text) ?? 0.0,
                      avgRating: widget.jasa?.avgRating ?? 0.0,
                      totalReview: widget.jasa?.totalReview ?? 0,
                    );

                    if (widget.jasa == null) {
                      await LocalDatabase.addJasa(jasa);
                    } else {
                      await LocalDatabase.updateJasa(jasa);
                    }

                    if (mounted) {
                      widget.onSaved();
                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              widget.jasa == null ? 'Jasa berhasil ditambahkan' : 'Jasa berhasil diperbarui',
                            ),
                            backgroundColor: const Color(0xFF6C63FF),
                          ),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6C63FF),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    widget.jasa == null ? 'Tambah Jasa' : 'Simpan Perubahan',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    bool required = false,
    bool isNumber = false,
  }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF6C63FF)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF6C63FF)),
        ),
      ),
      validator: required
          ? (val) {
              if (val == null || val.trim().isEmpty) {
                return '$label wajib diisi';
              }
              return null;
            }
          : null,
    );
  }
}

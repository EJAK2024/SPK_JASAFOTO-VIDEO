import 'package:flutter/material.dart';
import '../models/kriteria_model.dart';
import '../services/local_database.dart';

class KelolaKriteriaScreen extends StatefulWidget {
  const KelolaKriteriaScreen({super.key});

  @override
  State<KelolaKriteriaScreen> createState() => _KelolaKriteriaScreenState();
}

class _KelolaKriteriaScreenState extends State<KelolaKriteriaScreen> {
  List<Kriteria> _kriteriaList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadKriteria();
  }

  Future<void> _loadKriteria() async {
    final list = await LocalDatabase.getKriteria();
    setState(() {
      _kriteriaList = list;
      _isLoading = false;
    });
  }

  double get _totalBobot =>
      _kriteriaList.fold(0.0, (sum, k) => sum + k.bobotDefault);

  void _showForm({Kriteria? kriteria}) {
    final namaCtrl = TextEditingController(text: kriteria?.namaKriteria ?? '');
    final deskripsiCtrl = TextEditingController(text: kriteria?.deskripsi ?? '');
    final bobotCtrl = TextEditingController(
      text: kriteria != null ? (kriteria.bobotDefault * 100).toInt().toString() : '',
    );
    String tipe = kriteria?.tipe ?? 'benefit';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(kriteria == null ? 'Tambah Kriteria' : 'Edit Kriteria'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: namaCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nama Kriteria',
                    hintText: 'Contoh: Harga',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: deskripsiCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi (opsional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: tipe,
                  decoration: const InputDecoration(
                    labelText: 'Tipe',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'benefit', child: Text('Benefit (semakin tinggi semakin baik)')),
                    DropdownMenuItem(value: 'cost', child: Text('Cost (semakin rendah semakin baik)')),
                  ],
                  onChanged: (val) {
                    if (val != null) setDialogState(() => tipe = val);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: bobotCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Bobot (%)',
                    hintText: 'Contoh: 20',
                    border: OutlineInputBorder(),
                    suffixText: '%',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () async {
                final nama = namaCtrl.text.trim();
                final bobot = double.tryParse(bobotCtrl.text) ?? 0;
                if (nama.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Nama kriteria wajib diisi'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }
                if (bobot <= 0 || bobot > 100) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Bobot harus antara 1-100%'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                final newKriteria = Kriteria(
                  id: kriteria?.id,
                  namaKriteria: nama,
                  deskripsi: deskripsiCtrl.text.trim(),
                  tipe: tipe,
                  bobotDefault: bobot / 100,
                );

                if (kriteria == null) {
                  await LocalDatabase.addKriteria(newKriteria);
                } else {
                  await LocalDatabase.updateKriteria(newKriteria);
                }

                if (ctx.mounted) Navigator.pop(ctx);
                _loadKriteria();
              },
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
              ),
              child: Text(kriteria == null ? 'Tambah' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(Kriteria kriteria) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Kriteria'),
        content: Text(
          'Menghapus "${kriteria.namaKriteria}" akan menghapus semua penilaian yang ada. Lanjutkan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () async {
              await LocalDatabase.deleteKriteria(kriteria.id!);
              if (ctx.mounted) Navigator.pop(ctx);
              _loadKriteria();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Kriteria berhasil dihapus & penilaian di-reset'),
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
        title: const Text('Kelola Kriteria'),
        backgroundColor: const Color(0xFF6C63FF),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _kriteriaList.isEmpty
              ? Center(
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
                        'Tambahkan kriteria untuk penilaian SAW',
                        style: TextStyle(color: Colors.grey[400]),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    // Total bobot warning
                    Container(
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _totalBobot == 1.0
                            ? Colors.green.withValues(alpha: 0.1)
                            : Colors.orange.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _totalBobot == 1.0 ? Icons.check_circle : Icons.warning,
                            color: _totalBobot == 1.0 ? Colors.green : Colors.orange,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Total Bobot: ${(_totalBobot * 100).toInt()}%'
                                '${_totalBobot == 1.0 ? ' (Sempurna)' : ' (sebaiknya 100%)'}',
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              color: _totalBobot == 1.0 ? Colors.green[700] : Colors.orange[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                    // List
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _kriteriaList.length,
                        itemBuilder: (ctx, index) {
                          final k = _kriteriaList[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: k.tipe == 'benefit'
                                      ? Colors.green.withValues(alpha: 0.1)
                                      : Colors.orange.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Center(
                                  child: Text(
                                    '${index + 1}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: k.tipe == 'benefit' ? Colors.green : Colors.orange,
                                    ),
                                  ),
                                ),
                              ),
                              title: Text(
                                k.namaKriteria,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              subtitle: Text(
                                '${k.tipe.toUpperCase()} | Bobot: ${(k.bobotDefault * 100).toInt()}%'
                                    '${k.deskripsi != null && k.deskripsi!.isNotEmpty ? ' | ${k.deskripsi}' : ''}',
                                style: TextStyle(color: Colors.grey[600], fontSize: 12),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit, color: Color(0xFF6C63FF), size: 20),
                                    onPressed: () => _showForm(kriteria: k),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                                    onPressed: () => _confirmDelete(k),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(),
        backgroundColor: const Color(0xFF6C63FF),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

class Kriteria {
  final int? id;
  final String namaKriteria;
  final String? deskripsi;
  final String tipe; // 'benefit' or 'cost'
  final double bobotDefault;

  Kriteria({
    this.id,
    required this.namaKriteria,
    this.deskripsi,
    required this.tipe,
    required this.bobotDefault,
  });

  factory Kriteria.fromJson(Map<String, dynamic> json) {
    return Kriteria(
      id: json['id'],
      namaKriteria: json['nama_kriteria'],
      deskripsi: json['deskripsi'],
      tipe: json['tipe'],
      bobotDefault: json['bobot_default']?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama_kriteria': namaKriteria,
      'deskripsi': deskripsi,
      'tipe': tipe,
      'bobot_default': bobotDefault,
    };
  }
}

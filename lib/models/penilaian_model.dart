class Penilaian {
  final int? id;
  final int userId;
  final int jasaId;
  final int kriteriaId;
  final double nilai;
  final String? namaJasa;
  final String? namaKriteria;

  Penilaian({
    this.id,
    required this.userId,
    required this.jasaId,
    required this.kriteriaId,
    required this.nilai,
    this.namaJasa,
    this.namaKriteria,
  });

  factory Penilaian.fromJson(Map<String, dynamic> json) {
    return Penilaian(
      id: json['id'],
      userId: json['user_id'],
      jasaId: json['jasa_id'],
      kriteriaId: json['kriteria_id'],
      nilai: json['nilai']?.toDouble() ?? 0.0,
      namaJasa: json['nama_jasa'],
      namaKriteria: json['nama_kriteria'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'jasa_id': jasaId,
      'kriteria_id': kriteriaId,
      'nilai': nilai,
    };
  }
}

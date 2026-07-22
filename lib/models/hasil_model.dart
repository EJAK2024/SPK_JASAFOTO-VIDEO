class HasilPerhitungan {
  final int? id;
  final int userId;
  final int jasaId;
  final double skorAkhir;
  final int? ranking;
  final String? namaJasa;
  final String? fotoCover;
  final double? avgRating;
  final int? totalReview;

  HasilPerhitungan({
    this.id,
    required this.userId,
    required this.jasaId,
    required this.skorAkhir,
    this.ranking,
    this.namaJasa,
    this.fotoCover,
    this.avgRating,
    this.totalReview,
  });

  factory HasilPerhitungan.fromJson(Map<String, dynamic> json) {
    return HasilPerhitungan(
      id: json['id'],
      userId: json['user_id'],
      jasaId: json['jasa_id'],
      skorAkhir: json['skor_akhir']?.toDouble() ?? 0.0,
      ranking: json['ranking'],
      namaJasa: json['nama_jasa'],
      fotoCover: json['foto_cover'],
      avgRating: json['avg_rating']?.toDouble(),
      totalReview: json['total_review'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'jasa_id': jasaId,
      'skor_akhir': skorAkhir,
      'ranking': ranking,
    };
  }
}

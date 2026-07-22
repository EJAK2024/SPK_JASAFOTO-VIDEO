class Review {
  final int? id;
  final int userId;
  final int jasaId;
  final String? komentar;
  final int rating;
  final DateTime? createdAt;
  final String? namaUser;
  final String? fotoProfil;

  Review({
    this.id,
    required this.userId,
    required this.jasaId,
    this.komentar,
    required this.rating,
    this.createdAt,
    this.namaUser,
    this.fotoProfil,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'],
      userId: json['user_id'],
      jasaId: json['jasa_id'],
      komentar: json['komentar'],
      rating: json['rating'] ?? 0,
      createdAt: json['created_at'],
      namaUser: json['nama_user'],
      fotoProfil: json['foto_profil'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'jasa_id': jasaId,
      'komentar': komentar,
      'rating': rating,
    };
  }
}

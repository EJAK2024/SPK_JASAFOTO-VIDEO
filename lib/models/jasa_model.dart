class Jasa {
  final int? id;
  final String namaJasa;
  final String? deskripsi;
  final String? fotoCover;
  final String alamat;
  final double? latitude;
  final double? longitude;
  final String? noHp;
  final String? email;
  final String? website;
  final String? jamOperasional;
  final double? avgRating;
  final int? totalReview;
  final double? distance;

  Jasa({
    this.id,
    required this.namaJasa,
    this.deskripsi,
    this.fotoCover,
    required this.alamat,
    this.latitude,
    this.longitude,
    this.noHp,
    this.email,
    this.website,
    this.jamOperasional,
    this.avgRating,
    this.totalReview,
    this.distance,
  });

  factory Jasa.fromJson(Map<String, dynamic> json) {
    return Jasa(
      id: json['id'],
      namaJasa: json['nama_jasa'],
      deskripsi: json['deskripsi'],
      fotoCover: json['foto_cover'],
      alamat: json['alamat'],
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      noHp: json['no_hp'],
      email: json['email'],
      website: json['website'],
      jamOperasional: json['jam_operasional'],
      avgRating: json['avg_rating']?.toDouble(),
      totalReview: json['total_review'],
      distance: json['distance']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama_jasa': namaJasa,
      'deskripsi': deskripsi,
      'foto_cover': fotoCover,
      'alamat': alamat,
      'latitude': latitude,
      'longitude': longitude,
      'no_hp': noHp,
      'email': email,
      'website': website,
      'jam_operasional': jamOperasional,
    };
  }
}

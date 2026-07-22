class User {
  final int? id;
  final String namaLengkap;
  final String email;
  final String? noHp;
  final String? alamat;
  final String? fotoProfil;
  final String role; // 'admin' or 'user'
  final DateTime? createdAt;

  User({
    this.id,
    required this.namaLengkap,
    required this.email,
    this.noHp,
    this.alamat,
    this.fotoProfil,
    this.role = 'user',
    this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      namaLengkap: json['nama_lengkap'],
      email: json['email'],
      noHp: json['no_hp'],
      alamat: json['alamat'],
      fotoProfil: json['foto_profil'],
      role: json['role'] ?? 'user',
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama_lengkap': namaLengkap,
      'email': email,
      'no_hp': noHp,
      'alamat': alamat,
      'foto_profil': fotoProfil,
      'role': role,
    };
  }
}

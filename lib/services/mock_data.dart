import '../models/jasa_model.dart';
import '../models/kriteria_model.dart';
import '../models/penilaian_model.dart';
import '../models/review_model.dart';

class MockData {
  // Akun dummy untuk login
  static const Map<String, Map<String, String>> akun = {
    'user@demo.com': {'password': 'password123', 'nama': 'Budi Santoso'},
    'admin@memorylens.com': {
      'password': 'admin123',
      'nama': 'Admin MemoryLens'
    },
  };
  // Data Kriteria
  static List<Kriteria> getKriteria() {
    return [
      Kriteria(
          id: 1,
          namaKriteria: 'Harga',
          tipe: 'cost',
          bobotDefault: 0.20,
          deskripsi: 'Biaya jasa foto/video'),
      Kriteria(
          id: 2,
          namaKriteria: 'Kualitas Hasil',
          tipe: 'benefit',
          bobotDefault: 0.20,
          deskripsi: 'Resolusi dan kejernihan foto/video'),
      Kriteria(
          id: 3,
          namaKriteria: 'Portofolio',
          tipe: 'benefit',
          bobotDefault: 0.15,
          deskripsi: 'Pengalaman dan hasil kerja sebelumnya'),
      Kriteria(
          id: 4,
          namaKriteria: 'Waktu Pengerjaan',
          tipe: 'cost',
          bobotDefault: 0.10,
          deskripsi: 'Kecepatan deadline pengerjaan'),
      Kriteria(
          id: 5,
          namaKriteria: 'Jarak/Lokasi',
          tipe: 'cost',
          bobotDefault: 0.10,
          deskripsi: 'Jarak dari kampus pengguna'),
      Kriteria(
          id: 6,
          namaKriteria: 'Review/Testimoni',
          tipe: 'benefit',
          bobotDefault: 0.15,
          deskripsi: 'Rating dari pelanggan sebelumnya'),
      Kriteria(
          id: 7,
          namaKriteria: 'Paket Ditawarkan',
          tipe: 'benefit',
          bobotDefault: 0.10,
          deskripsi: 'Edit, cetak, album, dll'),
    ];
  }

  // Data Jasa Foto/Video
  static List<Jasa> getJasa() {
    return [
      Jasa(
        id: 1,
        namaJasa: 'Studio ABC Photography',
        deskripsi:
            'Studio fotografi profesional dengan pengalaman 5 tahun melayani mahasiswa.',
        alamat: 'Jl. Merdeka No. 10, Kota',
        latitude: -6.200000,
        longitude: 106.816666,
        noHp: '081234567890',
        email: 'studioabc@email.com',
        jamOperasional: '08:00 - 21:00',
        avgRating: 4.8,
        totalReview: 120,
        distance: 2.5,
      ),
      Jasa(
        id: 2,
        namaJasa: 'FotoPro Studio',
        deskripsi:
            'Spesialis foto wisuda dan prewedding dengan harga terjangkau.',
        alamat: 'Jl. Sudirman No. 25, Kota',
        latitude: -6.210000,
        longitude: 106.820000,
        noHp: '081234567891',
        email: 'fotopro@email.com',
        jamOperasional: '09:00 - 20:00',
        avgRating: 4.6,
        totalReview: 89,
        distance: 5.0,
      ),
      Jasa(
        id: 3,
        namaJasa: 'CinematicX Video',
        deskripsi:
            'Jasa videografi cinematic untuk acara wisuda dan dokumentasi.',
        alamat: 'Jl. Gatot Subroto No. 5, Kota',
        latitude: -6.195000,
        longitude: 106.810000,
        noHp: '081234567892',
        email: 'cinematicx@email.com',
        jamOperasional: '08:00 - 22:00',
        avgRating: 4.9,
        totalReview: 150,
        distance: 1.8,
      ),
      Jasa(
        id: 4,
        namaJasa: 'SnapShot Photography',
        deskripsi: 'Foto produk dan portrait dengan kualitas tinggi.',
        alamat: 'Jl. Thamrin No. 12, Kota',
        latitude: -6.185000,
        longitude: 106.825000,
        noHp: '081234567893',
        email: 'snapshot@email.com',
        jamOperasional: '10:00 - 19:00',
        avgRating: 4.3,
        totalReview: 67,
        distance: 7.2,
      ),
      Jasa(
        id: 5,
        namaJasa: 'MegaPhoto Studio',
        deskripsi: 'Paket lengkap foto video dengan harga mahasiswa.',
        alamat: 'Jl. Ahmad Yani No. 8, Kota',
        latitude: -6.205000,
        longitude: 106.830000,
        noHp: '081234567894',
        email: 'megaphoto@email.com',
        jamOperasional: '08:00 - 20:00',
        avgRating: 4.5,
        totalReview: 95,
        distance: 4.5,
      ),
    ];
  }

  // Data Penilaian (simulasi)
  static Map<int, List<Penilaian>> getPenilaian() {
    return {
      1: [
        Penilaian(userId: 1, jasaId: 1, kriteriaId: 1, nilai: 7), // Harga
        Penilaian(userId: 1, jasaId: 1, kriteriaId: 2, nilai: 9), // Kualitas
        Penilaian(userId: 1, jasaId: 1, kriteriaId: 3, nilai: 9), // Portofolio
        Penilaian(userId: 1, jasaId: 1, kriteriaId: 4, nilai: 7), // Waktu
        Penilaian(userId: 1, jasaId: 1, kriteriaId: 5, nilai: 8), // Jarak
        Penilaian(userId: 1, jasaId: 1, kriteriaId: 6, nilai: 9), // Review
        Penilaian(userId: 1, jasaId: 1, kriteriaId: 7, nilai: 8), // Paket
      ],
      2: [
        Penilaian(userId: 1, jasaId: 2, kriteriaId: 1, nilai: 8), // Harga
        Penilaian(userId: 1, jasaId: 2, kriteriaId: 2, nilai: 7), // Kualitas
        Penilaian(userId: 1, jasaId: 2, kriteriaId: 3, nilai: 7), // Portofolio
        Penilaian(userId: 1, jasaId: 2, kriteriaId: 4, nilai: 8), // Waktu
        Penilaian(userId: 1, jasaId: 2, kriteriaId: 5, nilai: 6), // Jarak
        Penilaian(userId: 1, jasaId: 2, kriteriaId: 6, nilai: 8), // Review
        Penilaian(userId: 1, jasaId: 2, kriteriaId: 7, nilai: 7), // Paket
      ],
      3: [
        Penilaian(userId: 1, jasaId: 3, kriteriaId: 1, nilai: 6), // Harga
        Penilaian(userId: 1, jasaId: 3, kriteriaId: 2, nilai: 10), // Kualitas
        Penilaian(userId: 1, jasaId: 3, kriteriaId: 3, nilai: 10), // Portofolio
        Penilaian(userId: 1, jasaId: 3, kriteriaId: 4, nilai: 6), // Waktu
        Penilaian(userId: 1, jasaId: 3, kriteriaId: 5, nilai: 9), // Jarak
        Penilaian(userId: 1, jasaId: 3, kriteriaId: 6, nilai: 10), // Review
        Penilaian(userId: 1, jasaId: 3, kriteriaId: 7, nilai: 9), // Paket
      ],
      4: [
        Penilaian(userId: 1, jasaId: 4, kriteriaId: 1, nilai: 9), // Harga
        Penilaian(userId: 1, jasaId: 4, kriteriaId: 2, nilai: 7), // Kualitas
        Penilaian(userId: 1, jasaId: 4, kriteriaId: 3, nilai: 6), // Portofolio
        Penilaian(userId: 1, jasaId: 4, kriteriaId: 4, nilai: 8), // Waktu
        Penilaian(userId: 1, jasaId: 4, kriteriaId: 5, nilai: 5), // Jarak
        Penilaian(userId: 1, jasaId: 4, kriteriaId: 6, nilai: 7), // Review
        Penilaian(userId: 1, jasaId: 4, kriteriaId: 7, nilai: 6), // Paket
      ],
      5: [
        Penilaian(userId: 1, jasaId: 5, kriteriaId: 1, nilai: 8), // Harga
        Penilaian(userId: 1, jasaId: 5, kriteriaId: 2, nilai: 8), // Kualitas
        Penilaian(userId: 1, jasaId: 5, kriteriaId: 3, nilai: 8), // Portofolio
        Penilaian(userId: 1, jasaId: 5, kriteriaId: 4, nilai: 7), // Waktu
        Penilaian(userId: 1, jasaId: 5, kriteriaId: 5, nilai: 7), // Jarak
        Penilaian(userId: 1, jasaId: 5, kriteriaId: 6, nilai: 8), // Review
        Penilaian(userId: 1, jasaId: 5, kriteriaId: 7, nilai: 9), // Paket
      ],
    };
  }

  // Data Review
  static List<Review> getReviews(int jasaId) {
    List<Review> allReviews = [
      Review(
          userId: 1,
          jasaId: 1,
          komentar: 'Hasil foto sangat bagus dan pelayanan ramah!',
          rating: 5,
          namaUser: 'Budi Santoso'),
      Review(
          userId: 2,
          jasaId: 1,
          komentar: 'Recommended banget untuk foto wisuda.',
          rating: 5,
          namaUser: 'Siti Aminah'),
      Review(
          userId: 3,
          jasaId: 1,
          komentar: 'Harga sesuai kualitas, hasil memuaskan.',
          rating: 4,
          namaUser: 'Rizki Pratama'),
      Review(
          userId: 4,
          jasaId: 2,
          komentar: 'Tempatnya cozy dan fotonya kekinian.',
          rating: 4,
          namaUser: 'Dewi Lestari'),
      Review(
          userId: 5,
          jasaId: 2,
          komentar: 'Paketnya lengkap dan harga terjangkau.',
          rating: 5,
          namaUser: 'Andi Wijaya'),
      Review(
          userId: 6,
          jasaId: 3,
          komentar: 'Videonya cinematic banget, suka!',
          rating: 5,
          namaUser: 'Maya Putri'),
      Review(
          userId: 7,
          jasaId: 3,
          komentar: 'Editor videonya jago, hasil epic.',
          rating: 5,
          namaUser: 'Fajar Nugroho'),
      Review(
          userId: 8,
          jasaId: 4,
          komentar: 'Fotonya biasa aja sih.',
          rating: 3,
          namaUser: 'Rina Marlina'),
      Review(
          userId: 9,
          jasaId: 5,
          komentar: 'Paket hemat tapi hasil oke.',
          rating: 4,
          namaUser: 'Dimas Aditya'),
      Review(
          userId: 10,
          jasaId: 5,
          komentar: 'Cocok untuk mahasiswa!',
          rating: 5,
          namaUser: 'Nina Sari'),
    ];

    return allReviews.where((r) => r.jasaId == jasaId).toList();
  }
}

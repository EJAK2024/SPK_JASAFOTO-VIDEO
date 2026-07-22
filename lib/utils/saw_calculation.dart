import '../models/kriteria_model.dart';
import '../models/penilaian_model.dart';
import '../models/hasil_model.dart';

class SAWCalculation {
  // Hitung normalisasi matriks keputusan
  static double hitungNormalisasi({
    required double nilai,
    required double nilaiMax,
    required double nilaiMin,
    required String tipe,
  }) {
    if (tipe == 'benefit') {
      // Benefit: nilai / nilaiMax
      return nilaiMax != 0 ? nilai / nilaiMax : 0;
    } else {
      // Cost: nilaiMin / nilai
      return nilai != 0 ? nilaiMin / nilai : 0;
    }
  }

  // Hitung skor akhir SAW untuk satu jasa
  static double hitungSkorJasa({
    required List<Penilaian> penilaianJasa,
    required List<Kriteria> listKriteria,
    required Map<int, double> bobotMap,
  }) {
    double skorAkhir = 0;

    // Hitung nilai max dan min untuk setiap kriteria
    Map<int, double> nilaiMaxMap = {};
    Map<int, double> nilaiMinMap = {};

    for (var kriteria in listKriteria) {
      nilaiMaxMap[kriteria.id!] = 0;
      nilaiMinMap[kriteria.id!] = double.infinity;
    }

    // Cari max dan min untuk setiap kriteria
    for (var penilaian in penilaianJasa) {
      if (penilaian.nilai > (nilaiMaxMap[penilaian.kriteriaId] ?? 0)) {
        nilaiMaxMap[penilaian.kriteriaId] = penilaian.nilai;
      }
      if (penilaian.nilai < (nilaiMinMap[penilaian.kriteriaId] ?? double.infinity)) {
        nilaiMinMap[penilaian.kriteriaId] = penilaian.nilai;
      }
    }

    // Hitung normalisasi dan skor
    for (var penilaian in penilaianJasa) {
      double bobot = bobotMap[penilaian.kriteriaId] ?? 0;
      String tipe = listKriteria
          .firstWhere((k) => k.id == penilaian.kriteriaId)
          .tipe;
      double nilaiMax = nilaiMaxMap[penilaian.kriteriaId] ?? 1;
      double nilaiMin = nilaiMinMap[penilaian.kriteriaId] ?? 0;

      double normalisasi = hitungNormalisasi(
        nilai: penilaian.nilai,
        nilaiMax: nilaiMax,
        nilaiMin: nilaiMin,
        tipe: tipe,
      );

      skorAkhir += bobot * normalisasi;
    }

    return skorAkhir;
  }

  // Hitung ranking untuk semua jasa
  static List<HasilPerhitungan> hitungRanking({
    required Map<int, List<Penilaian>> penilaianPerJasa,
    required List<Kriteria> listKriteria,
    required Map<int, double> bobotMap,
    required int userId,
  }) {
    List<HasilPerhitungan> hasil = [];

    penilaianPerJasa.forEach((jasaId, penilaianList) {
      double skor = hitungSkorJasa(
        penilaianJasa: penilaianList,
        listKriteria: listKriteria,
        bobotMap: bobotMap,
      );

      hasil.add(HasilPerhitungan(
        userId: userId,
        jasaId: jasaId,
        skorAkhir: skor,
      ));
    });

    // Urutkan berdasarkan skor tertinggi
    hasil.sort((a, b) => b.skorAkhir.compareTo(a.skorAkhir));

    // Assign ranking
    for (int i = 0; i < hasil.length; i++) {
      hasil[i] = HasilPerhitungan(
        id: hasil[i].id,
        userId: hasil[i].userId,
        jasaId: hasil[i].jasaId,
        skorAkhir: hasil[i].skorAkhir,
        ranking: i + 1,
        namaJasa: hasil[i].namaJasa,
        fotoCover: hasil[i].fotoCover,
        avgRating: hasil[i].avgRating,
        totalReview: hasil[i].totalReview,
      );
    }

    return hasil;
  }
}

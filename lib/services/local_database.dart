import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/jasa_model.dart';
import '../models/kriteria_model.dart';
import '../models/penilaian_model.dart';
import 'mock_data.dart';

class LocalDatabase {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    await _seedDefaultData();
  }

  static SharedPreferences get prefs => _prefs!;

  // ==================== SEED DEFAULT DATA ====================
  static Future<void> _seedDefaultData() async {
    // Seed accounts
    if (!_prefs!.containsKey('registered_emails')) {
      final defaultEmails = [
        {
          'email': 'user@demo.com',
          'password': 'password123',
          'nama': 'Budi Santoso',
          'role': 'user',
          'fotoProfil': '',
        },
        {
          'email': 'admin@memorylens.com',
          'password': 'admin123',
          'nama': 'Admin MemoryLens',
          'role': 'admin',
          'fotoProfil': '',
        },
      ];
      await _prefs!.setString('registered_emails', jsonEncode(defaultEmails));
    }

    // Seed kriteria
    if (!_prefs!.containsKey('kriteria_list')) {
      final kriteria = MockData.getKriteria();
      final data = kriteria.map((k) => k.toJson()).toList();
      await _prefs!.setString('kriteria_list', jsonEncode(data));
    }

    // Seed jasa
    if (!_prefs!.containsKey('jasa_list')) {
      final jasa = MockData.getJasa();
      final data = jasa.map((j) => j.toJson()).toList();
      await _prefs!.setString('jasa_list', jsonEncode(data));
    }

    // Seed penilaian
    if (!_prefs!.containsKey('penilaian_data')) {
      final penilaianMap = MockData.getPenilaian();
      final data = <String, dynamic>{};
      for (var entry in penilaianMap.entries) {
        data[entry.key.toString()] = entry.value.map((p) => p.toJson()).toList();
      }
      await _prefs!.setString('penilaian_data', jsonEncode(data));
    }
  }

  // ==================== EMAIL DATABASE ====================
  static Future<List<Map<String, String>>> getAllEmails() async {
    final data = _prefs!.getString('registered_emails') ?? '[]';
    final List list = jsonDecode(data);
    return list.map((e) => Map<String, String>.from(e)).toList();
  }

  static Future<bool> isEmailRegistered(String email) async {
    final emails = await getAllEmails();
    return emails.any((e) => e['email'] == email);
  }

  static Future<Map<String, String>?> getAccountByEmail(String email) async {
    final emails = await getAllEmails();
    try {
      return emails.firstWhere((e) => e['email'] == email);
    } catch (_) {
      return null;
    }
  }

  static Future<void> registerEmail({
    required String email,
    required String password,
    required String nama,
    String role = 'user',
  }) async {
    final emails = await getAllEmails();
    emails.add({
      'email': email,
      'password': password,
      'nama': nama,
      'role': role,
      'fotoProfil': '',
    });
    await _prefs!.setString('registered_emails', jsonEncode(emails));
  }

  // ==================== CURRENT USER SESSION ====================
  static Future<void> saveCurrentUser({
    required String email,
    required String nama,
    required String role,
    String fotoProfil = '',
  }) async {
    await _prefs!.setString('current_user', jsonEncode({
      'email': email,
      'nama': nama,
      'role': role,
      'fotoProfil': fotoProfil,
    }));
  }

  static Future<Map<String, String>?> getCurrentUser() async {
    final data = _prefs!.getString('current_user');
    if (data == null) return null;
    return Map<String, String>.from(jsonDecode(data));
  }

  static Future<void> clearCurrentUser() async {
    await _prefs!.remove('current_user');
  }

  // ==================== PROFILE EDIT ====================
  static Future<void> updateProfile({
    required String email,
    required String nama,
    required String role,
    String fotoProfil = '',
  }) async {
    final emails = await getAllEmails();
    for (var i = 0; i < emails.length; i++) {
      if (emails[i]['email'] == email) {
        emails[i]['nama'] = nama;
        emails[i]['role'] = role;
        emails[i]['fotoProfil'] = fotoProfil;
        break;
      }
    }
    await _prefs!.setString('registered_emails', jsonEncode(emails));

    await saveCurrentUser(
      email: email,
      nama: nama,
      role: role,
      fotoProfil: fotoProfil,
    );
  }

  // ==================== FAVORITES ====================
  static Future<List<int>> getFavoriteJasaIds() async {
    final data = _prefs!.getString('favorite_jasa_ids');
    if (data == null) return [];
    return List<int>.from(jsonDecode(data));
  }

  static Future<void> addFavorite(int jasaId) async {
    final favorites = await getFavoriteJasaIds();
    if (!favorites.contains(jasaId)) {
      favorites.add(jasaId);
      await _prefs!.setString('favorite_jasa_ids', jsonEncode(favorites));
    }
  }

  static Future<void> removeFavorite(int jasaId) async {
    final favorites = await getFavoriteJasaIds();
    favorites.remove(jasaId);
    await _prefs!.setString('favorite_jasa_ids', jsonEncode(favorites));
  }

  static Future<bool> isFavorite(int jasaId) async {
    final favorites = await getFavoriteJasaIds();
    return favorites.contains(jasaId);
  }

  // ==================== RATING HISTORY ====================
  static Future<void> addRiwayatPenilaian({
    required int jasaId,
    required String namaJasa,
    required Map<int, double> nilaiPerKriteria,
    required Map<String, String> namaKriteriaMap,
    required double skorAkhir,
    required int ranking,
    int? totalJasa,
  }) async {
    final riwayat = await getRiwayatPenilaian();
    riwayat.add({
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'jasaId': jasaId.toString(),
      'namaJasa': namaJasa,
      'nilaiPerKriteria': jsonEncode(nilaiPerKriteria.map((k, v) => MapEntry(k.toString(), v))),
      'namaKriteriaMap': jsonEncode(namaKriteriaMap),
      'skorAkhir': skorAkhir.toString(),
      'ranking': ranking.toString(),
      'totalJasa': (totalJasa ?? 0).toString(),
      'timestamp': DateTime.now().toIso8601String(),
    });
    await _prefs!.setString('riwayat_penilaian', jsonEncode(riwayat));
  }

  static Future<List<Map<String, String>>> getRiwayatPenilaian() async {
    final data = _prefs!.getString('riwayat_penilaian');
    if (data == null) return [];
    final List list = jsonDecode(data);
    return list.map((e) => Map<String, String>.from(e)).toList();
  }

  static Future<void> clearRiwayatPenilaian() async {
    await _prefs!.remove('riwayat_penilaian');
  }

  // ==================== KRITERIA CRUD ====================
  static Future<List<Kriteria>> getKriteria() async {
    final data = _prefs!.getString('kriteria_list') ?? '[]';
    final List list = jsonDecode(data);
    return list.map((e) => Kriteria.fromJson(e)).toList();
  }

  static Future<Kriteria?> getKriteriaById(int id) async {
    final list = await getKriteria();
    try {
      return list.firstWhere((k) => k.id == id);
    } catch (_) {
      return null;
    }
  }

  static Future<void> addKriteria(Kriteria kriteria) async {
    final list = await getKriteria();
    final maxId = list.isEmpty ? 0 : list.map((k) => k.id ?? 0).reduce((a, b) => a > b ? a : b);
    final newKriteria = Kriteria(
      id: maxId + 1,
      namaKriteria: kriteria.namaKriteria,
      deskripsi: kriteria.deskripsi,
      tipe: kriteria.tipe,
      bobotDefault: kriteria.bobotDefault,
    );
    list.add(newKriteria);
    await _prefs!.setString('kriteria_list', jsonEncode(list.map((k) => k.toJson()).toList()));
  }

  static Future<void> updateKriteria(Kriteria kriteria) async {
    final list = await getKriteria();
    for (var i = 0; i < list.length; i++) {
      if (list[i].id == kriteria.id) {
        list[i] = kriteria;
        break;
      }
    }
    await _prefs!.setString('kriteria_list', jsonEncode(list.map((k) => k.toJson()).toList()));
  }

  static Future<void> deleteKriteria(int id) async {
    final list = await getKriteria();
    list.removeWhere((k) => k.id == id);
    await _prefs!.setString('kriteria_list', jsonEncode(list.map((k) => k.toJson()).toList()));
    // Reset semua penilaian karena kriteria berubah
    await resetPenilaian();
  }

  // ==================== JASA CRUD ====================
  static Future<List<Jasa>> getJasa() async {
    final data = _prefs!.getString('jasa_list') ?? '[]';
    final List list = jsonDecode(data);
    return list.map((e) => Jasa.fromJson(e)).toList();
  }

  static Future<Jasa?> getJasaById(int id) async {
    final list = await getJasa();
    try {
      return list.firstWhere((j) => j.id == id);
    } catch (_) {
      return null;
    }
  }

  static Future<void> addJasa(Jasa jasa) async {
    final list = await getJasa();
    final maxId = list.isEmpty ? 0 : list.map((j) => j.id ?? 0).reduce((a, b) => a > b ? a : b);
    final newJasa = Jasa(
      id: maxId + 1,
      namaJasa: jasa.namaJasa,
      deskripsi: jasa.deskripsi,
      fotoCover: jasa.fotoCover,
      alamat: jasa.alamat,
      latitude: jasa.latitude,
      longitude: jasa.longitude,
      noHp: jasa.noHp,
      email: jasa.email,
      website: jasa.website,
      jamOperasional: jasa.jamOperasional,
      avgRating: jasa.avgRating ?? 0.0,
      totalReview: jasa.totalReview ?? 0,
      distance: jasa.distance ?? 0.0,
    );
    list.add(newJasa);
    await _prefs!.setString('jasa_list', jsonEncode(list.map((j) => j.toJson()).toList()));
  }

  static Future<void> updateJasa(Jasa jasa) async {
    final list = await getJasa();
    for (var i = 0; i < list.length; i++) {
      if (list[i].id == jasa.id) {
        list[i] = jasa;
        break;
      }
    }
    await _prefs!.setString('jasa_list', jsonEncode(list.map((j) => j.toJson()).toList()));
  }

  static Future<void> deleteJasa(int id) async {
    final list = await getJasa();
    list.removeWhere((j) => j.id == id);
    await _prefs!.setString('jasa_list', jsonEncode(list.map((j) => j.toJson()).toList()));
    // Hapus penilaian terkait jasa ini
    await _hapusPenilaianByJasaId(id);
  }

  static Future<void> _hapusPenilaianByJasaId(int jasaId) async {
    final data = _prefs!.getString('penilaian_data');
    if (data == null) return;
    final Map<String, dynamic> map = jsonDecode(data);
    map.remove(jasaId.toString());
    await _prefs!.setString('penilaian_data', jsonEncode(map));
  }

  // ==================== PENILAIAN CRUD ====================
  static Future<void> resetPenilaian() async {
    await _prefs!.remove('penilaian_data');
  }

  static Future<Map<int, List<Penilaian>>> getPenilaianPerJasa() async {
    final data = _prefs!.getString('penilaian_data');
    if (data == null) return {};
    final Map<String, dynamic> map = jsonDecode(data);
    final result = <int, List<Penilaian>>{};
    for (var entry in map.entries) {
      final jasaId = int.parse(entry.key);
      final list = (entry.value as List).map((e) => Penilaian.fromJson(e)).toList();
      result[jasaId] = list;
    }
    return result;
  }

  static Future<void> addPenilaian(List<Penilaian> penilaianList) async {
    if (penilaianList.isEmpty) return;
    final jasaId = penilaianList.first.jasaId;
    final data = _prefs!.getString('penilaian_data');
    final Map<String, dynamic> map = data != null ? jsonDecode(data) : {};
    map[jasaId.toString()] = penilaianList.map((p) => p.toJson()).toList();
    await _prefs!.setString('penilaian_data', jsonEncode(map));
  }
}

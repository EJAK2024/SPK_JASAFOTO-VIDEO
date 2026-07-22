import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalDatabase {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    await _seedDefaultData();
  }

  static SharedPreferences get prefs => _prefs!;

  // ==================== EMAIL DATABASE ====================
  static Future<void> _seedDefaultData() async {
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
  }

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
    // Update in registered_emails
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

    // Update current session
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
}

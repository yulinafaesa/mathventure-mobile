// Letakkan di lib/api_service.dart
// Tambahkan paket:  flutter pub add http
import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

import 'audio_service.dart';

/// Penghubung aplikasi ke backend Mathventure (Express + MySQL + JWT).
/// Semua fungsi mengembalikan Map hasil JSON dari backend:
/// { status: 'success' | 'error', message: ..., ...data }
/// Kalau server tidak bisa dihubungi, status-nya 'error' dengan pesan yang
/// bisa langsung ditampilkan ke pengguna.
class ApiService {
  // Chrome -> localhost, emulator Android -> 10.0.2.2, HP fisik -> IP komputer
  static final String baseUrl =
      kIsWeb ? 'http://localhost:3000' : 'http://10.0.2.2:3000';

  /// Token login. Tersimpan di memori saja, jadi hilang kalau aplikasi
  /// dijalankan ulang (hot restart atau flutter run lagi).
  static String? token;

  static bool get sudahLogin => token != null;

  static void keluar() => token = null;

  static Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  static const _pesanGagalTerhubung =
      'Tidak bisa terhubung ke server. Pastikan backend sudah menyala.';

  /// Menjalankan permintaan ke server dan mengubah balasannya jadi Map.
  /// Kesalahan jaringan tidak melempar error, tapi jadi {status: 'error'}.
  static Future<Map<String, dynamic>> _kirim(
      Future<http.Response> Function() panggil) async {
    try {
      final res = await panggil().timeout(const Duration(seconds: 10));
      final data = jsonDecode(res.body);
      if (data is Map<String, dynamic>) return data;
      return {'status': 'error', 'message': 'Balasan server tidak dikenal'};
    } catch (_) {
      return {'status': 'error', 'message': _pesanGagalTerhubung};
    }
  }

  // ---------- Auth ----------
  static Future<Map<String, dynamic>> login(
      String email, String password) async {
    final data = await _kirim(() => http.post(
          Uri.parse('$baseUrl/auth/login'),
          headers: _headers,
          body: jsonEncode({'email': email, 'password': password}),
        ));
    if (data['status'] == 'success' && data['token'] != null) {
      token = data['token'] as String;
      // Baca status musik dari backend, lalu putar kalau ON.
      unawaited(AudioService.instance.muatDariServer());
    }
    return data;
  }

  static Future<Map<String, dynamic>> register(
      String nama, String email, String password,
      {int? kelas}) async {
    final data = await _kirim(() => http.post(
          Uri.parse('$baseUrl/auth/register'),
          headers: _headers,
          body: jsonEncode({
            'nama': nama,
            'email': email,
            'password': password,
            if (kelas != null) 'kelas': kelas,
          }),
        ));
    if (data['status'] == 'success' && data['token'] != null) {
      token = data['token'] as String;
      // Baca status musik dari backend, lalu putar kalau ON.
      unawaited(AudioService.instance.muatDariServer());
    }
    return data;
  }

  // ---------- Profil (layar Profil + sapaan "Halo, {Nama}") ----------
  // Balasan: { user: {nama, kelas, avatar, ...},
  //            statistik: {level_selesai, total_skor, hari_beruntun} }
  static Future<Map<String, dynamic>> getProfile() => _kirim(
      () => http.get(Uri.parse('$baseUrl/profile'), headers: _headers));

  // Layar Data Anak / Edit Profil -> tombol Simpan
  static Future<Map<String, dynamic>> updateProfile(
          {String? nama, int? kelas}) =>
      _kirim(() => http.put(
            Uri.parse('$baseUrl/profile'),
            headers: _headers,
            body: jsonEncode({
              if (nama != null) 'nama': nama,
              if (kelas != null) 'kelas': kelas,
            }),
          ));

  // Ikon kamera (belum dipasang di layar). Butuh paket image_picker:
  //   final x = await ImagePicker().pickImage(source: ImageSource.gallery);
  //   uploadAvatar(await x!.readAsBytes(), x.name);
  static Future<Map<String, dynamic>> uploadAvatar(
      List<int> bytes, String namaFile) async {
    try {
      final req =
          http.MultipartRequest('POST', Uri.parse('$baseUrl/profile/avatar'))
            ..headers['Authorization'] = 'Bearer $token'
            ..files.add(
                http.MultipartFile.fromBytes('foto', bytes, filename: namaFile));
      final res = await http.Response.fromStream(await req.send());
      return jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      return {'status': 'error', 'message': _pesanGagalTerhubung};
    }
  }

  // avatar dari server berbentuk "/uploads/xxx.png" -> URL lengkap untuk gambar
  static String? fotoUrl(String? avatar) =>
      (avatar == null || avatar.isEmpty) ? null : '$baseUrl$avatar';

  // ---------- Pengaturan ----------
  // Balasan: { pengaturan: {bahasa, suara, musik} }
  static Future<Map<String, dynamic>> getSettings() => _kirim(
      () => http.get(Uri.parse('$baseUrl/settings'), headers: _headers));

  static Future<Map<String, dynamic>> saveSettings(
          {String? bahasa, bool? suara, bool? musik}) =>
      _kirim(() => http.put(
            Uri.parse('$baseUrl/settings'),
            headers: _headers,
            body: jsonEncode({
              if (bahasa != null) 'bahasa': bahasa, // 'id' / 'en'
              if (suara != null) 'suara': suara,
              if (musik != null) 'musik': musik,
            }),
          ));

  // ---------- Tentang ----------
  // Balasan: { versi, deskripsi }
  static Future<Map<String, dynamic>> getAbout() =>
      _kirim(() => http.get(Uri.parse('$baseUrl/about')));
}

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class MateriModel {
  final int id;
  final String judul;
  final String deskripsi;

  const MateriModel({
    required this.id,
    required this.judul,
    required this.deskripsi,
  });

  factory MateriModel.fromJson(Map<String, dynamic> json) {
    return MateriModel(
      id: (json['id'] as num).toInt(),
      judul: (json['judul'] ?? '').toString(),
      deskripsi: (json['deskripsi'] ?? '').toString(),
    );
  }
}

class SoalModel {
  final int id;
  final int materiId;
  final String pertanyaan;
  final String jawaban;
  final String? materiJudul;

  const SoalModel({
    required this.id,
    required this.materiId,
    required this.pertanyaan,
    required this.jawaban,
    this.materiJudul,
  });

  factory SoalModel.fromJson(Map<String, dynamic> json) {
    return SoalModel(
      id: (json['id'] as num).toInt(),
      materiId: ((json['materiId'] ?? json['materi_id'] ?? 0) as num).toInt(),
      pertanyaan: (json['pertanyaan'] ?? '').toString(),
      jawaban: (json['jawaban'] ?? '').toString(),
      materiJudul: json['materiJudul']?.toString(),
    );
  }
}

class UserModel {
  final int id;
  final String nama;
  final String kelas;
  final String sekolah;
  final String? token;

  const UserModel({
    required this.id,
    required this.nama,
    required this.kelas,
    required this.sekolah,
    this.token,
  });

  factory UserModel.fromJson(Map<String, dynamic> json, {String? token}) {
    return UserModel(
      id: ((json['id'] ?? 0) as num).toInt(),
      nama: (json['nama'] ?? '').toString(),
      kelas: (json['inputKelas'] ?? json['kelas'] ?? '').toString(),
      sekolah: (json['inputSekolah'] ?? json['sekolah'] ?? '').toString(),
      token: token,
    );
  }
}

class ApiService {
  static const String _envApiUrl = String.fromEnvironment('API_URL');
  static String? _customBaseUrl;

  /// Sesuai panduan Bagian 8:
  /// - Android Emulator: http://10.0.2.2:4000
  /// - Browser / Windows Desktop: http://localhost:4000
  /// - HP Fisik: http://IP-KOMPUTER:4000 (bisa diubah via setCustomBaseUrl / --dart-define=API_URL=...)
  static String get baseUrl {
    if (_customBaseUrl != null && _customBaseUrl!.trim().isNotEmpty) {
      return _customBaseUrl!.trim().replaceAll(RegExp(r'/$'), '');
    }
    if (_envApiUrl.isNotEmpty) {
      return _envApiUrl.replaceAll(RegExp(r'/$'), '');
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:4000';
    }
    return 'http://localhost:4000';
  }

  static void setCustomBaseUrl(String? url) {
    _customBaseUrl = url;
  }

  /// Cek status server backend (GET /)
  static Future<Map<String, dynamic>> checkServer() async {
    final response = await http
        .get(Uri.parse('$baseUrl/'))
        .timeout(const Duration(seconds: 6));
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw Exception('Server mengalami kesalahan (${response.statusCode})');
  }

  /// Login siswa ke MySQL via Backend (POST /api/auth/student-login)
  static Future<UserModel> loginStudent({
    required String nama,
    required String kelas,
    required String sekolah,
  }) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/api/auth/student-login'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'nama': nama.trim(),
            'kelas': kelas.trim(),
            'sekolah': sekolah.trim(),
          }),
        )
        .timeout(const Duration(seconds: 8));

    final Map<String, dynamic> body = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 200 && body['ok'] == true && body['user'] != null) {
      return UserModel.fromJson(
        body['user'] as Map<String, dynamic>,
        token: body['token']?.toString(),
      );
    }

    throw ApiAuthException(
      body['message']?.toString() ?? 'Mohon maaf nama tidak terdaftar segera hubungi admin',
      statusCode: response.statusCode,
    );
  }

  /// Ambil daftar materi dari MySQL via Backend (GET /api/materi)
  static Future<List<MateriModel>> fetchMateri() async {
    final response = await http
        .get(Uri.parse('$baseUrl/api/materi'))
        .timeout(const Duration(seconds: 8));

    if (response.statusCode == 200) {
      final List<dynamic> list = jsonDecode(response.body) as List<dynamic>;
      // Urutkan ID ascending agar urutan materi konsisten
      final items = list
          .map((item) => MateriModel.fromJson(item as Map<String, dynamic>))
          .toList();
      items.sort((a, b) => a.id.compareTo(b.id));
      return items;
    }
    throw Exception('Gagal mengambil data materi (${response.statusCode})');
  }

  /// Ambil daftar soal dari MySQL via Backend (GET /api/soal)
  static Future<List<SoalModel>> fetchSoal({int? materiId}) async {
    final uri = materiId != null
        ? Uri.parse('$baseUrl/api/soal?materiId=$materiId')
        : Uri.parse('$baseUrl/api/soal');

    final response = await http.get(uri).timeout(const Duration(seconds: 8));

    if (response.statusCode == 200) {
      final List<dynamic> list = jsonDecode(response.body) as List<dynamic>;
      final items = list
          .map((item) => SoalModel.fromJson(item as Map<String, dynamic>))
          .toList();
      items.sort((a, b) => a.id.compareTo(b.id));
      return items;
    }
    throw Exception('Gagal mengambil data soal (${response.statusCode})');
  }
}

class ApiAuthException implements Exception {
  final String message;
  final int statusCode;

  ApiAuthException(this.message, {this.statusCode = 404});

  @override
  String toString() => message;
}

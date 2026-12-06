// Letakkan di lib/api_service.dart
// Tambahkan paket:  flutter pub add http image_picker
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

class ApiService {
  // Chrome -> localhost, emulator Android -> 10.0.2.2, HP fisik -> IP komputer
  static final String baseUrl =
      kIsWeb ? 'http://localhost:3000' : 'http://10.0.2.2:3000';

  static String? token;

  static Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  // ---------- Auth ----------
  static Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await http.post(Uri.parse('$baseUrl/auth/login'),
        headers: _headers, body: jsonEncode({'email': email, 'password': password}));
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode == 200) token = data['token'];
    return data;
  }

  static Future<Map<String, dynamic>> register(
      String nama, String email, String password, {int? kelas}) async {
    final res = await http.post(Uri.parse('$baseUrl/auth/register'),
        headers: _headers,
        body: jsonEncode({'nama': nama, 'email': email, 'password': password, if (kelas != null) 'kelas': kelas}));
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode == 201) token = data['token'];
    return data;
  }

  // ---------- Profil (layar Profil + sapaan "Halo, {Nama}") ----------
  // Respons: { user: {nama, kelas, avatar,...}, statistik: {level_selesai, total_skor, hari_beruntun} }
  static Future<Map<String, dynamic>> getProfile() async {
    final res = await http.get(Uri.parse('$baseUrl/profile'), headers: _headers);
    return jsonDecode(res.body);
  }

  // Layar Edit Profil -> tombol Simpan
  static Future<Map<String, dynamic>> updateProfile({String? nama, int? kelas}) async {
    final res = await http.put(Uri.parse('$baseUrl/profile'),
        headers: _headers,
        body: jsonEncode({if (nama != null) 'nama': nama, if (kelas != null) 'kelas': kelas}));
    return jsonDecode(res.body);
  }

  // Ikon kamera. Dari image_picker:  final x = await ImagePicker().pickImage(source: ImageSource.gallery);
  //   uploadAvatar(await x!.readAsBytes(), x.name);
  static Future<Map<String, dynamic>> uploadAvatar(List<int> bytes, String namaFile) async {
    final req = http.MultipartRequest('POST', Uri.parse('$baseUrl/profile/avatar'))
      ..headers['Authorization'] = 'Bearer $token'
      ..files.add(http.MultipartFile.fromBytes('foto', bytes, filename: namaFile));
    final res = await http.Response.fromStream(await req.send());
    return jsonDecode(res.body);
  }

  // avatar dari server berbentuk "/uploads/xxx.png" -> jadikan URL lengkap untuk NetworkImage
  static String? fotoUrl(String? avatar) => avatar == null ? null : '$baseUrl$avatar';

  // ---------- Pengaturan ----------
  static Future<Map<String, dynamic>> getSettings() async {
    final res = await http.get(Uri.parse('$baseUrl/settings'), headers: _headers);
    return jsonDecode(res.body); // { pengaturan: {bahasa, suara, musik} }
  }

  static Future<Map<String, dynamic>> saveSettings({String? bahasa, bool? suara, bool? musik}) async {
    final res = await http.put(Uri.parse('$baseUrl/settings'),
        headers: _headers,
        body: jsonEncode({
          if (bahasa != null) 'bahasa': bahasa, // 'id' / 'en'
          if (suara != null) 'suara': suara,
          if (musik != null) 'musik': musik,
        }));
    return jsonDecode(res.body);
  }

  // ---------- Tentang ----------
  static Future<Map<String, dynamic>> getAbout() async {
    final res = await http.get(Uri.parse('$baseUrl/about'));
    return jsonDecode(res.body); // { versi, deskripsi }
  }
}

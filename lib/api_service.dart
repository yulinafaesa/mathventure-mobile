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

  /// Tanya AI (POST /api/ai/chat) dengan fallback Smart Math lokal bila backend offline
  static Future<AiChatReply> askAi({
    required String message,
    required String userName,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/api/ai/chat'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'message': message.trim(),
              'userName': userName.trim(),
            }),
          )
          .timeout(const Duration(seconds: 9));

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body) as Map<String, dynamic>;
        return AiChatReply.fromJson(body);
      }
    } catch (_) {
      // Gunakan fallback Smart Math lokal jika server sedang offline
    }
    return AiChatReply.localFallback(message: message, userName: userName);
  }
}

class AiChatReply {
  final String reply;
  final List<String> steps;
  final String gamePrompt;
  final List<String> recommendedGames;

  const AiChatReply({
    required this.reply,
    required this.steps,
    required this.gamePrompt,
    required this.recommendedGames,
  });

  factory AiChatReply.fromJson(Map<String, dynamic> json) {
    final rawSteps = (json['steps'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();
    final rawGames = (json['recommendedGames'] as List<dynamic>? ?? ['spin', 'flashcard', 'matching'])
        .map((e) => e.toString())
        .toList();
    return AiChatReply(
      reply: (json['reply'] ?? '').toString(),
      steps: rawSteps,
      gamePrompt: (json['gamePrompt'] ?? 'Yuk uji kemampuanmu dengan mencoba game seru di bawah ini!').toString(),
      recommendedGames: rawGames.isEmpty ? ['spin', 'flashcard', 'matching'] : rawGames,
    );
  }

  factory AiChatReply.localFallback({required String message, required String userName}) {
    final rawLower = message.trim().toLowerCase();
    if (RegExp(r'^(mau\s+tanya|boleh\s+tanya|kak\s+mau\s+tanya|aku\s+mau\s+tanya|tanya\s+dong|kak\s+tanya|bisa\s+bantu|bantuin\s+dong|tolong\s+bantu|kak\s+bintang|kak)[?!.\s]*$').hasMatch(rawLower)) {
      return AiChatReply(
        reply: 'Boleh banget, $userName! 😊 Kamu mau tanya soal matematika atau materi apa hari ini?\n\nLangsung ketik saja soalnya di sini ya (misalnya: "235 + 148", "Angka 7 pada 372", atau "Apa itu bilangan ganjil?"), nanti Kak Bintang bantu jelaskan langkah-langkahnya!',
        steps: const [],
        gamePrompt: '',
        recommendedGames: const [],
      );
    }
    if (RegExp(r'^(halo|hai|hi|hello|selamat\s+(pagi|siang|sore|malam)|assalamualaikum|p)[?!.\s]*$').hasMatch(rawLower)) {
      return AiChatReply(
        reply: 'Halo juga, $userName! 👋 Semangat belajarnya hari ini! Ada soal matematika yang lagi kamu kerjakan atau materi yang ingin kamu tanyakan ke Kak Bintang?',
        steps: const [],
        gamePrompt: '',
        recommendedGames: const [],
      );
    }
    if (RegExp(r'^(makasih|terima\s*kasih|thanks|oke|ok|okey|siap|paham|udah\s+paham|aku\s+paham|ngerti|mengerti|mantap|keren)[?!.\s]*$').hasMatch(rawLower)) {
      return AiChatReply(
        reply: 'Sama-sama, $userName! Senang banget bisa bantu kamu belajar matematika! 🌟\n\nKarena kamu sudah makin paham, sekarang waktunya uji kemampuanmu lewat permainan seru di bawah ini yuk!',
        steps: const [],
        gamePrompt: 'Ayo pilih salah satu game di bawah ini dan raih skor 100, $userName!',
        recommendedGames: const ['spin', 'flashcard', 'matching'],
      );
    }
    if (rawLower.contains('ganjil') || rawLower.contains('genap')) {
      return const AiChatReply(
        reply: '🔢 Bilangan Ganjil & Genap:\n• Bilangan Ganjil adalah bilangan yang tidak habis dibagi 2 (angka satuannya 1, 3, 5, 7, 9). Contoh: 1, 3, 5, 17, 29.\n• Bilangan Genap adalah bilangan yang habis dibagi 2 (angka satuannya 0, 2, 4, 6, 8). Contoh: 2, 4, 6, 18, 30.',
        steps: ['Untuk tahu suatu angka ganjil atau genap, cukup lihat angka paling belakang (satuan)-nya saja!'],
        gamePrompt: 'Yuk uji kecepatanmu menebak angka di Spin Game atau Flash Card!',
        recommendedGames: ['spin', 'flashcard', 'matching'],
      );
    }
    final lower = rawLower
        .replaceAll('ditambah', '+')
        .replaceAll('tambah', '+')
        .replaceAll('dikurang', '-')
        .replaceAll('kurang', '-')
        .replaceAll('dikali', '*')
        .replaceAll('kali', '*')
        .replaceAll('×', '*')
        .replaceAll('dibagi', '/')
        .replaceAll('bagi', '/')
        .replaceAll(':', '/')
        .replaceAll('÷', '/');

    final exprMatch = RegExp(r'(\d+)\s*([+\-*/x])\s*(\d+)').firstMatch(lower);
    if (exprMatch != null) {
      final a = int.parse(exprMatch.group(1)!);
      final op = exprMatch.group(2) == 'x' ? '*' : exprMatch.group(2)!;
      final b = int.parse(exprMatch.group(3)!);
      num res = 0;
      String sym = op;
      List<String> steps = [];
      if (op == '+') {
        res = a + b;
        steps = [
          'Jumlahkan dari angka satuan (paling kanan): ${a % 10} + ${b % 10} = ${(a % 10) + (b % 10)}',
          'Jumlahkan puluhan dan ratusannya secara bersusun.',
          'Hasil akhirnya: $a + $b = $res',
        ];
      } else if (op == '-') {
        res = a - b;
        steps = [
          'Kurangkan dari angka satuan (paling kanan): ${a % 10} dikurangi ${b % 10}',
          'Lanjutkan kurangkan puluhan dan ratusannya.',
          'Hasil akhirnya: $a - $b = $res',
        ];
      } else if (op == '*') {
        res = a * b;
        sym = '×';
        steps = [
          '$a × $b artinya menjumlahkan angka $b sebanyak $a kali.',
          'Hasil akhirnya: $a × $b = $res',
        ];
      } else if (op == '/') {
        sym = '÷';
        res = b == 0 ? 0 : num.parse((a / b).toStringAsFixed(2));
        steps = [
          b == 0 ? 'Bilangan tidak bisa dibagi 0.' : 'Karena $res × $b = $a, maka $a ÷ $b = $res.',
        ];
      }
      return AiChatReply(
        reply: 'Hasil dari $a $sym $b adalah $res! 🎉',
        steps: steps,
        gamePrompt: 'Hebat $userName! Sekarang yuk coba uji kemampuan berhitungmu di game kita!',
        recommendedGames: const ['spin', 'flashcard', 'matching'],
      );
    }

    final nums = RegExp(r'\d+').allMatches(message).map((m) => int.parse(m.group(0)!)).toList();
    if (nums.length == 1) {
      final n = nums.first;
      final ratusan = (n ~/ 100) % 10;
      final puluhan = (n ~/ 10) % 10;
      final satuan = n % 10;
      return AiChatReply(
        reply: 'Mari kita uraikan nilai tempat dari bilangan $n!',
        steps: [
          if (n >= 100) '$ratusan ratusan = ${ratusan * 100}',
          if (n >= 10) '$puluhan puluhan = ${puluhan * 10}',
          '$satuan satuan = $satuan',
        ],
        gamePrompt: 'Seru kan $userName? Yuk langsung coba main Flash Card atau Spin Game!',
        recommendedGames: const ['flashcard', 'spin', 'matching'],
      );
    }

    if (nums.length >= 2) {
      final sorted = [...nums]..sort();
      return AiChatReply(
        reply: 'Urutan bilangan dari yang terkecil hingga terbesar adalah: ${sorted.join(", ")} ✨',
        steps: const [
          'Bandingkan angka ratusan terlebih dahulu.',
          'Jika ratusannya sama, bandingkan angka puluhan lalu satuannya.',
        ],
        gamePrompt: 'Yuk latih ketelitianmu memasangkan angka di game Menjodohkan!',
        recommendedGames: const ['matching', 'spin', 'flashcard'],
      );
    }

    return AiChatReply(
      reply:
          'Kak Bintang siap membantu kamu, $userName! 😊\nSupaya Kak Bintang bisa menghitung atau menjelaskannya dengan tepat, coba tulis angkanya atau topik matematikanya ya! (Contoh: "245 + 138", "Uraikan 472", atau "Apa itu bilangan ganjil?")',
      steps: const [
        'Ketik soal matematika di kolom bawah atau pilih tombol contoh soal di atas.',
      ],
      gamePrompt: 'Jangan lupa coba juga 3 permainan seru kita di bawah ini ya!',
      recommendedGames: const ['spin', 'flashcard', 'matching'],
    );
  }
}

class ApiAuthException implements Exception {
  final String message;
  final int statusCode;

  ApiAuthException(this.message, {this.statusCode = 404});

  @override
  String toString() => message;
}

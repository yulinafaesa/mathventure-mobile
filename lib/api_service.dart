import 'dart:convert';
import 'dart:math' as math;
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

class AiPendingQuestion {
  final String question;
  final String expectedAnswer;
  final List<String> acceptedAnswers;
  final String hint;
  final String visual;
  final String fullSolution;
  final String topic;

  const AiPendingQuestion({
    required this.question,
    required this.expectedAnswer,
    this.acceptedAnswers = const [],
    required this.hint,
    this.visual = '',
    this.fullSolution = '',
    this.topic = 'perkalian',
  });

  Map<String, dynamic> toJson() => {
        'question': question,
        'expectedAnswer': expectedAnswer,
        'acceptedAnswers': acceptedAnswers.isEmpty ? [expectedAnswer] : acceptedAnswers,
        'hint': hint,
        'visual': visual,
        'fullSolution': fullSolution,
        'topic': topic,
      };

  factory AiPendingQuestion.fromJson(Map<String, dynamic> json) {
    final exp = (json['expectedAnswer'] ?? '').toString();
    final acc = (json['acceptedAnswers'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();
    return AiPendingQuestion(
      question: (json['question'] ?? '').toString(),
      expectedAnswer: exp,
      acceptedAnswers: acc.isEmpty ? [exp] : acc,
      hint: (json['hint'] ?? '').toString(),
      visual: (json['visual'] ?? '').toString(),
      fullSolution: (json['fullSolution'] ?? '').toString(),
      topic: (json['topic'] ?? 'perkalian').toString(),
    );
  }
}

class AiInteractiveQuiz {
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String visual;

  const AiInteractiveQuiz({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    this.visual = '',
  });

  factory AiInteractiveQuiz.fromJson(Map<String, dynamic> json) {
    final opts = (json['options'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();
    return AiInteractiveQuiz(
      question: (json['question'] ?? '').toString(),
      options: opts,
      correctIndex: ((json['correctIndex'] ?? 0) as num).toInt(),
      explanation: (json['explanation'] ?? '').toString(),
      visual: (json['visual'] ?? '').toString(),
    );
  }
}

class ApiService {
  static const String _envApiUrl = String.fromEnvironment('API_URL');
  static String? _customBaseUrl;

  static String get baseUrl {
    if (_customBaseUrl != null && _customBaseUrl!.trim().isNotEmpty) {
      return _customBaseUrl!.trim().replaceAll(RegExp(r'/+$'), '');
    }
    if (_envApiUrl.isNotEmpty) {
      return _envApiUrl.replaceAll(RegExp(r'/+$'), '');
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:4000';
    }
    return 'http://localhost:4000';
  }

  static void setCustomBaseUrl(String? url) {
    _customBaseUrl = url;
  }

  static Future<Map<String, dynamic>> checkServer() async {
    final response = await http
        .get(Uri.parse('$baseUrl/'))
        .timeout(const Duration(seconds: 6));
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw Exception('Server mengalami kesalahan (${response.statusCode})');
  }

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

  /// Memperbarui data siswa di backend (PUT /api/users/:id).
  static Future<UserModel> updateUser({
    required int id,
    required String nama,
    required String kelas,
    required String sekolah,
    String? token,
  }) async {
    final response = await http
        .put(
          Uri.parse('$baseUrl/api/users/$id'),
          headers: {
            'Content-Type': 'application/json',
            if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'nama': nama.trim(),
            'kelas': kelas.trim(),
            'sekolah': sekolah.trim(),
          }),
        )
        .timeout(const Duration(seconds: 8));

    final dynamic decoded = jsonDecode(response.body);
    if (response.statusCode == 200 && decoded is Map<String, dynamic>) {
      return UserModel.fromJson(decoded, token: token);
    }
    final message = decoded is Map<String, dynamic>
        ? (decoded['message']?.toString() ?? 'Gagal memperbarui profil')
        : 'Gagal memperbarui profil';
    throw ApiAuthException(message, statusCode: response.statusCode);
  }

  static Future<List<MateriModel>> fetchMateri() async {
    final response = await http
        .get(Uri.parse('$baseUrl/api/materi'))
        .timeout(const Duration(seconds: 8));

    if (response.statusCode == 200) {
      final List<dynamic> list = jsonDecode(response.body) as List<dynamic>;
      final items = list
          .map((item) => MateriModel.fromJson(item as Map<String, dynamic>))
          .toList();
      items.sort((a, b) => a.id.compareTo(b.id));
      return items;
    }
    throw Exception('Gagal mengambil data materi (${response.statusCode})');
  }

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

  static Future<AiChatReply> askAi({
    required String message,
    required String userName,
    String topic = '',
    String mode = '',
    AiPendingQuestion? pendingQuestion,
    List<Map<String, String>> history = const [],
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/api/ai/chat'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'message': message.trim(),
              'userName': userName.trim(),
              'topic': topic,
              'mode': mode,
              'pendingQuestion': pendingQuestion?.toJson(),
              'history': history,
            }),
          )
          .timeout(const Duration(seconds: 7));

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body) as Map<String, dynamic>;
        // Jika backend sudah mendukung format interaktif baru, gunakan hasilnya
        if (body.containsKey('visualExample') || body.containsKey('quiz') || body.containsKey('pendingQuestion')) {
          return AiChatReply.fromJson(body);
        }
      }
    } catch (_) {
      // Gunakan Smart Math Tutor lokal jika server sedang offline
    }
    return AiChatReply.localFallback(
      message: message,
      userName: userName,
      topic: topic,
      mode: mode,
      pendingQuestion: pendingQuestion,
    );
  }
}

class AiChatReply {
  final String reply;
  final String visualExample;
  final List<String> steps;
  final String hint;
  final String topic;
  final AiPendingQuestion? pendingQuestion;
  final AiInteractiveQuiz? quiz;
  final String gamePrompt;
  final List<String> recommendedGames;

  const AiChatReply({
    required this.reply,
    this.visualExample = '',
    this.steps = const [],
    this.hint = '',
    this.topic = 'perkalian',
    this.pendingQuestion,
    this.quiz,
    this.gamePrompt = '',
    this.recommendedGames = const [],
  });

  factory AiChatReply.fromJson(Map<String, dynamic> json) {
    final rawSteps = (json['steps'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();
    final rawGames = (json['recommendedGames'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();
    return AiChatReply(
      reply: (json['reply'] ?? '').toString(),
      visualExample: (json['visualExample'] ?? '').toString(),
      steps: rawSteps,
      hint: (json['hint'] ?? '').toString(),
      topic: (json['topic'] ?? 'perkalian').toString(),
      pendingQuestion: json['pendingQuestion'] != null
          ? AiPendingQuestion.fromJson(json['pendingQuestion'] as Map<String, dynamic>)
          : null,
      quiz: json['quiz'] != null
          ? AiInteractiveQuiz.fromJson(json['quiz'] as Map<String, dynamic>)
          : null,
      gamePrompt: (json['gamePrompt'] ?? '').toString(),
      recommendedGames: rawGames,
    );
  }

  static final math.Random _rng = math.Random();

  static String _detectTopic(String text, String currentTopic) {
    final lower = text.toLowerCase();
    if (lower.contains('kali') || lower.contains('×') || RegExp(r'\d+\s*[*x]\s*\d+').hasMatch(lower)) {
      return 'perkalian';
    }
    if (lower.contains('bagi') || lower.contains('÷') || RegExp(r'\d+\s*[:/]\s*\d+').hasMatch(lower)) {
      return 'pembagian';
    }
    if (lower.contains('pecahan') || lower.contains('setengah') || lower.contains('seper') || RegExp(r'\d+/\d+').hasMatch(lower)) {
      return 'pecahan';
    }
    if (lower.contains('ukur') ||
        lower.contains('meter') ||
        lower.contains('cm') ||
        lower.contains('kilogram') ||
        lower.contains('gram') ||
        lower.contains('jam') ||
        lower.contains('menit') ||
        lower.contains('panjang') ||
        lower.contains('berat')) {
      return 'pengukuran';
    }
    if (lower.contains('nilai tempat') || lower.contains('ratusan') || lower.contains('puluhan') || lower.contains('uraikan')) {
      return 'nilai_tempat';
    }
    if (lower.contains('kurang') || RegExp(r'\d+\s*-\s*\d+').hasMatch(lower)) {
      return 'pengurangan';
    }
    if (lower.contains('tambah') || lower.contains('jumlah') || RegExp(r'\d+\s*\+\s*\d+').hasMatch(lower)) {
      return 'penjumlahan';
    }
    return currentTopic.isNotEmpty ? currentTopic : 'perkalian';
  }

  static Map<String, dynamic> _getTopicModule(String key) {
    final modules = <String, Map<String, dynamic>>{
      'perkalian': {
        'label': 'Perkalian',
        'emoji': '✖️',
        'visual':
            '🍎🍎🍎   🍎🍎🍎   🍎🍎🍎   🍎🍎🍎\nBayangkan ada 4 piring, dan di setiap piring ada 3 buah apel.\nJumlah semuanya = 3 + 3 + 3 + 3 = 12 apel (4 × 3 = 12).',
        'intro':
            'Perkalian itu adalah penjumlahan berulang yang seru! Misalnya 4 × 3 artinya kita menjumlahkan angka 3 sebanyak 4 kali.',
        'steps': <String>[
          'Langkah 1: Lihat angka pertama sebagai jumlah piring atau wadah.',
          'Langkah 2: Lihat angka kedua sebagai jumlah benda di setiap piring.',
          'Langkah 3: Jumlahkan isi benda tersebut berulang-ulang!',
        ],
        'practice': <AiPendingQuestion>[
          const AiPendingQuestion(
            question: 'Ibu membeli 4 kantong permen 🍬. Setiap kantong berisi 6 permen. Berapa jumlah seluruh permen Ibu?',
            expectedAnswer: '24',
            acceptedAnswers: ['24', '24 permen'],
            hint: 'Coba jumlahkan angka 6 sebanyak 4 kali: 6 + 6 + 6 + 6. Kalau 6 + 6 = 12, berarti 12 + 12 berapa ya?',
            visual: '🍬🍬🍬🍬🍬🍬 × 4 kantong',
            fullSolution: '4 × 6 = 6 + 6 + 6 + 6 = 24 permen.',
            topic: 'perkalian',
          ),
          const AiPendingQuestion(
            question: 'Di meja ada 5 kotak kue 🧁. Masing-masing kotak berisi 4 kue. Berapa total kue semuanya?',
            expectedAnswer: '20',
            acceptedAnswers: ['20', '20 kue'],
            hint: 'Hitung loncat 4 sebanyak 5 kali yuk: 4, 8, 12, 16... Setelah 16 ditambah 4 jadi berapa?',
            visual: '🧁🧁🧁🧁 × 5 kotak',
            fullSolution: '5 × 4 = 4 + 4 + 4 + 4 + 4 = 20 kue.',
            topic: 'perkalian',
          ),
        ],
        'quiz': <AiInteractiveQuiz>[
          const AiInteractiveQuiz(
            question: 'Budi punya 3 kotak pensil ✏️. Setiap kotak berisi 8 pensil. Kalimat perkalian dan hasil yang tepat adalah...',
            options: ['A. 3 × 8 = 21', 'B. 3 × 8 = 24', 'C. 3 × 8 = 16', 'D. 3 × 8 = 28'],
            correctIndex: 1,
            explanation: '3 kotak berisi masing-masing 8 pensil = 8 + 8 + 8 = 24 pensil! Jadi jawabannya B.',
            visual: '✏️×8 + ✏️×8 + ✏️×8 = 24 pensil',
          ),
          const AiInteractiveQuiz(
            question: 'Manakah yang hasilnya sama dengan 6 × 5 permen 🍬?',
            options: ['A. 25 permen', 'B. 30 permen', 'C. 35 permen', 'D. 20 permen'],
            correctIndex: 1,
            explanation: 'Hitung loncat 5 sebanyak 6 kali: 5, 10, 15, 20, 25, 30! Jadi 6 × 5 = 30 permen.',
            visual: '🍬×5 sebanyak 6 kantong = 30 permen',
          ),
        ],
      },
      'pembagian': {
        'label': 'Pembagian',
        'emoji': '➗',
        'visual':
            '🍬🍬🍬🍬🍬🍬🍬🍬🍬🍬🍬🍬 (12 Permen)\nDibagikan sama rata kepada 3 teman:\n👦 (4 permen)   👧 (4 permen)   👦 (4 permen)',
        'intro':
            'Pembagian adalah membagi benda sama rata kepada teman-teman, atau pengurangan berulang sampai habis!',
        'steps': <String>[
          'Langkah 1: Siapkan jumlah seluruh benda yang mau dibagikan.',
          'Langkah 2: Bagikan sama rata ke setiap kelompok.',
          'Langkah 3: Atau pikirkan: angka pembagi dikali berapa supaya hasilnya sama dengan angka yang dibagi?',
        ],
        'practice': <AiPendingQuestion>[
          const AiPendingQuestion(
            question: 'Kakak punya 20 buah apel 🍎 yang akan dimasukkan sama banyak ke dalam 4 keranjang. Berapa apel di setiap keranjang?',
            expectedAnswer: '5',
            acceptedAnswers: ['5', '5 apel'],
            hint: 'Pikirkan perkalian 4: 4 dikali berapa ya yang hasilnya 20? Coba hitung kelipatan 4: 4, 8, 12, 16, 20!',
            visual: '20 🍎 ÷ 4 keranjang = ... apel',
            fullSolution: 'Karena 4 × 5 = 20, maka 20 ÷ 4 = 5 apel.',
            topic: 'pembagian',
          ),
          const AiPendingQuestion(
            question: 'Ada 18 potong biskuit 🍪 dibagi rata untuk 3 anak. Berapa biskuit yang diterima setiap anak?',
            expectedAnswer: '6',
            acceptedAnswers: ['6', '6 biskuit'],
            hint: 'Ingat perkalian 3: 3 dikali berapa yang hasilnya 18? (3 × 5 = 15, kalau 3 × 6 = ...)',
            visual: '18 🍪 ÷ 3 anak = ... biskuit',
            fullSolution: '18 ÷ 3 = 6 biskuit.',
            topic: 'pembagian',
          ),
        ],
        'quiz': <AiInteractiveQuiz>[
          const AiInteractiveQuiz(
            question: 'Ibu mempunyai 24 jeruk 🍊 dan membagikannya sama rata kepada 6 anak. Setiap anak mendapat...',
            options: ['A. 3 jeruk', 'B. 4 jeruk', 'C. 5 jeruk', 'D. 6 jeruk'],
            correctIndex: 1,
            explanation: 'Karena 6 × 4 = 24, maka 24 ÷ 6 = 4 jeruk untuk setiap anak!',
            visual: '🍊🍊🍊🍊 × 6 anak = 24 jeruk',
          ),
          const AiInteractiveQuiz(
            question: 'Hasil dari 36 ÷ 4 adalah...',
            options: ['A. 7', 'B. 8', 'C. 9', 'D. 6'],
            correctIndex: 2,
            explanation: 'Ingat perkalian 4: 4 × 9 = 36, sehingga 36 ÷ 4 = 9!',
            visual: '36 dibagi 4 kelompok = masing-masing 9',
          ),
        ],
      },
      'pecahan': {
        'label': 'Pecahan',
        'emoji': '🍕',
        'visual':
            '🍕 Satu loyang pizza utuh dipotong menjadi 4 bagian sama besar.\n• Kalau kamu makan 1 potong, nilainya 1/4.\n• Kalau kamu makan 2 potong, nilainya 2/4 atau setengah (1/2)!',
        'intro':
            'Pecahan menunjukkan bagian dari benda yang utuh! Angka di atas disebut Pembilang (bagian yang diambil), dan angka di bawah disebut Penyebut (total semua potongan).',
        'steps': <String>[
          'Langkah 1: Hitung potongan yang diambil -> tulis di ATAS (Pembilang).',
          'Langkah 2: Hitung total seluruh potongan sama besar -> tulis di BAWAH (Penyebut).',
          'Langkah 3: Jika menjumlahkan pecahan berpenyebut sama, cukup jumlahkan angka atasnya saja!',
        ],
        'practice': <AiPendingQuestion>[
          const AiPendingQuestion(
            question: 'Sebuah pizza 🍕 dipotong menjadi 8 bagian sama besar. Lala memakan 3 potong pizza. Berapa nilai pecahan pizza yang dimakan Lala? (Tulis seperti a/b)',
            expectedAnswer: '3/8',
            acceptedAnswers: ['3/8', 'tiga per delapan'],
            hint: 'Potongan yang dimakan Lala ada 3 (tulis di atas), dan jumlah semua potongan pizza ada 8 (tulis di bawah: .../8).',
            visual: '🍕🍕🍕 (3 potong) dari 8 potong pizza',
            fullSolution: 'Pembilangnya 3 dan penyebutnya 8, jadi pecahannya 3/8.',
            topic: 'pecahan',
          ),
          const AiPendingQuestion(
            question: 'Berapakah hasil penjumlahan pecahan 1/5 + 2/5?',
            expectedAnswer: '3/5',
            acceptedAnswers: ['3/5', 'tiga per lima'],
            hint: 'Karena penyebut di bawah sudah sama-sama 5, cukup jumlahkan angka atasnya (1 + 2), lalu per 5!',
            visual: '🍫 (1/5) + 🍫🍫 (2/5) = .../5',
            fullSolution: '1/5 + 2/5 = 3/5.',
            topic: 'pecahan',
          ),
        ],
        'quiz': <AiInteractiveQuiz>[
          const AiInteractiveQuiz(
            question: 'Satu buah apel 🍎 dipotong menjadi 2 bagian sama besar. Satu bagian bernilai pecahan...',
            options: ['A. 1/2', 'B. 1/3', 'C. 2/1', 'D. 1/4'],
            correctIndex: 0,
            explanation: '1 bagian dari 2 potongan sama besar ditulis 1/2 (setengah atau seperdua)!',
            visual: '🍎 -> 1 potong dari 2 bagian = 1/2',
          ),
          const AiInteractiveQuiz(
            question: 'Hasil dari 2/6 + 3/6 adalah...',
            options: ['A. 5/12', 'B. 5/6', 'C. 1/6', 'D. 6/5'],
            correctIndex: 1,
            explanation: 'Penyebutnya tetap 6, lalu pembilangnya dijumlahkan: 2 + 3 = 5. Jadi hasilnya 5/6!',
            visual: '🍕🍕 (2/6) + 🍕🍕🍕 (3/6) = 5/6',
          ),
        ],
      },
      'pengukuran': {
        'label': 'Pengukuran',
        'emoji': '📏',
        'visual':
            '📏 Panjang: 1 meter (m) = 100 sentimeter (cm)\n⚖️ Berat: 1 kilogram (kg) = 1.000 gram (g)\n⏰ Waktu: 1 jam = 60 menit',
        'intro':
            'Pengukuran membantu kita mengukur panjang benda dengan penggaris 📏, menimbang berat buah dengan timbangan ⚖️, dan membaca waktu di jam ⏰!',
        'steps': <String>[
          'Langkah 1: Lihat satuan awalnya (meter, kg, atau jam).',
          'Langkah 2: Ingat kuncinya: 1 m = 100 cm, 1 kg = 1.000 gram, 1 jam = 60 menit.',
          'Langkah 3: Kalikan dengan 100 (untuk m ke cm) atau 1.000 (untuk kg ke gram)!',
        ],
        'practice': <AiPendingQuestion>[
          const AiPendingQuestion(
            question: 'Panjang pita Rina adalah 3 meter 🎀. Berapa sentimeter (cm) panjang pita Rina?',
            expectedAnswer: '300',
            acceptedAnswers: ['300', '300 cm', '300cm'],
            hint: 'Ingat ya: 1 meter = 100 cm. Kalau 3 meter berarti 100 + 100 + 100 cm. Berapa hasilnya?',
            visual: '📏 1 m (100 cm) × 3',
            fullSolution: '3 meter = 3 × 100 cm = 300 cm.',
            topic: 'pengukuran',
          ),
          const AiPendingQuestion(
            question: 'Ibu membeli 2 kilogram (kg) apel 🍎. Berapa gram berat apel Ibu?',
            expectedAnswer: '2000',
            acceptedAnswers: ['2000', '2.000', '2000 gram', '2000 g'],
            hint: '1 kg sama dengan 1.000 gram. Kalau 2 kg berarti 1.000 + 1.000 gram!',
            visual: '⚖️ 1 kg (1.000 g) + 1 kg (1.000 g)',
            fullSolution: '2 kg = 2 × 1.000 gram = 2.000 gram.',
            topic: 'pengukuran',
          ),
        ],
        'quiz': <AiInteractiveQuiz>[
          const AiInteractiveQuiz(
            question: 'Panjang meja belajar adalah 2 meter. Jika diubah ke sentimeter (cm) menjadi...',
            options: ['A. 20 cm', 'B. 200 cm', 'C. 2.000 cm', 'D. 120 cm'],
            correctIndex: 1,
            explanation: 'Karena 1 meter = 100 cm, maka 2 meter = 2 × 100 cm = 200 cm!',
            visual: '📏 100 cm + 100 cm = 200 cm',
          ),
          const AiInteractiveQuiz(
            question: 'Lala belajar matematika selama 1 jam 30 menit ⏰. Berapa total menit Lala belajar?',
            options: ['A. 70 menit', 'B. 80 menit', 'C. 90 menit', 'D. 130 menit'],
            correctIndex: 2,
            explanation: '1 jam = 60 menit. Lalu 60 menit + 30 menit = 90 menit!',
            visual: '⏰ 60 menit + 30 menit = 90 menit',
          ),
        ],
      },
      'penjumlahan': {
        'label': 'Penjumlahan',
        'emoji': '➕',
        'visual':
            '🍎🍎🍎🍎🍎 (5 apel) + 🍎🍎🍎 (3 apel) = 8 apel\nUntuk angka ratusan, jumlahkan bersusun dari kanan (Satuan -> Puluhan -> Ratusan)!',
        'intro':
            'Penjumlahan berarti menggabungkan dua kelompok benda menjadi lebih banyak! Untuk bilangan ratusan, hitung bersusun dari satuan paling kanan.',
        'steps': <String>[
          'Langkah 1: Jumlahkan angka SATUAN (paling kanan). Jika lebih dari 9, simpan 1 ke puluhan.',
          'Langkah 2: Jumlahkan angka PULUHAN (tengah) beserta simpanannya.',
          'Langkah 3: Jumlahkan angka RATUSAN (paling kiri).',
        ],
        'practice': <AiPendingQuestion>[
          const AiPendingQuestion(
            question: 'Di kebun ada 125 pohon mangga 🥭 dan 134 pohon jeruk 🍊. Berapa jumlah seluruh pohon di kebun?',
            expectedAnswer: '259',
            acceptedAnswers: ['259', '259 pohon'],
            hint: 'Hitung dari kanan yuk: Satuan (5 + 4 = 9), Puluhan (2 + 3 = 5), Ratusan (1 + 1 = 2). Gabungkan angkanya!',
            visual: '125 🥭 + 134 🍊',
            fullSolution: '125 + 134 = 259 pohon.',
            topic: 'penjumlahan',
          ),
        ],
        'quiz': <AiInteractiveQuiz>[
          const AiInteractiveQuiz(
            question: 'Hasil penjumlahan dari 235 + 148 adalah...',
            options: ['A. 373', 'B. 383', 'C. 393', 'D. 385'],
            correctIndex: 1,
            explanation: 'Satuan: 5 + 8 = 13 (tulis 3 simpan 1). Puluhan: 3 + 4 + 1 = 8. Ratusan: 2 + 1 = 3. Hasilnya 383!',
            visual: '235 + 148 = 383',
          ),
        ],
      },
      'pengurangan': {
        'label': 'Pengurangan',
        'emoji': '➖',
        'visual':
            '🍬🍬🍬🍬🍬🍬🍬 (7 permen) dimakan 2 permen -> sisa 5 permen!\nUntuk bilangan ratusan, kurangkan bersusun dari satuan paling kanan.',
        'intro':
            'Pengurangan membantu kita menghitung sisa benda! Kalau angka atas lebih kecil dari angka bawah, pinjam 1 puluhan dari sebelah kirinya.',
        'steps': <String>[
          'Langkah 1: Kurangkan angka SATUAN (paling kanan).',
          'Langkah 2: Kurangkan angka PULUHAN (tengah).',
          'Langkah 3: Kurangkan angka RATUSAN (paling kiri).',
        ],
        'practice': <AiPendingQuestion>[
          const AiPendingQuestion(
            question: 'Toko roti membuat 345 kue donat 🍩. Sebanyak 123 donat sudah terjual. Berapa sisa donat sekarang?',
            expectedAnswer: '222',
            acceptedAnswers: ['222', '222 donat'],
            hint: 'Kurangkan dari kanan: Satuan (5 - 3 = 2), Puluhan (4 - 2 = 2), Ratusan (3 - 1 = 2).',
            visual: '345 🍩 - 123 🍩',
            fullSolution: '345 - 123 = 222 donat.',
            topic: 'pengurangan',
          ),
        ],
        'quiz': <AiInteractiveQuiz>[
          const AiInteractiveQuiz(
            question: 'Hasil pengurangan dari 450 - 125 adalah...',
            options: ['A. 315', 'B. 325', 'C. 335', 'D. 225'],
            correctIndex: 1,
            explanation: '0 pinjam 1 puluhan jadi 10 - 5 = 5. Puluhan sisa 4 - 2 = 2. Ratusan 4 - 1 = 3. Hasilnya 325!',
            visual: '450 - 125 = 325',
          ),
        ],
      },
      'nilai_tempat': {
        'label': 'Nilai Tempat',
        'emoji': '🔢',
        'visual':
            '📦📦📦 (3 Ratusan = 300) + ✏️✏️✏️✏️ (4 Puluhan = 40) + 🍬🍬 (2 Satuan = 2) = 342',
        'intro':
            'Setiap angka punya rumah nilai tempatnya sendiri! Dari kiri ke kanan pada bilangan 3 angka: Ratusan, Puluhan, dan Satuan.',
        'steps': <String>[
          'Langkah 1: Angka paling kiri menempati nilai tempat RATUSAN.',
          'Langkah 2: Angka di tengah menempati nilai tempat PULUHAN.',
          'Langkah 3: Angka paling kanan menempati nilai tempat SATUAN.',
        ],
        'practice': <AiPendingQuestion>[
          const AiPendingQuestion(
            question: 'Pada bilangan 472, angka 7 menempati nilai tempat apa dan berapa nilainya? (Ketik: 70 atau puluhan)',
            expectedAnswer: '70',
            acceptedAnswers: ['70', 'puluhan', '7 puluhan', 'tujuh puluh'],
            hint: 'Angka 4 di kiri adalah ratusan (400), angka 7 ada di tengah (puluhan), angka 2 di kanan (satuan)!',
            visual: '4 (400) | 7 (?) | 2 (2)',
            fullSolution: 'Angka 7 pada 472 menempati nilai tempat Puluhan dengan nilai 70.',
            topic: 'nilai_tempat',
          ),
        ],
        'quiz': <AiInteractiveQuiz>[
          const AiInteractiveQuiz(
            question: 'Pada bilangan 583, angka 5 bernilai...',
            options: ['A. 5', 'B. 50', 'C. 500', 'D. 5.000'],
            correctIndex: 2,
            explanation: 'Angka 5 berada di posisi paling kiri (ratusan), sehingga nilainya adalah 500!',
            visual: '5 Ratusan (500) + 8 Puluhan (80) + 3 Satuan (3)',
          ),
        ],
      },
    };
    return modules[key] ?? modules['perkalian']!;
  }

  factory AiChatReply.localFallback({
    required String message,
    required String userName,
    String topic = '',
    String mode = '',
    AiPendingQuestion? pendingQuestion,
  }) {
    final raw = message.trim();
    final rawLower = raw.toLowerCase();
    final activeTopic = _detectTopic(raw, topic);
    final mod = _getTopicModule(activeTopic);
    final label = mod['label'] as String;
    final emoji = mod['emoji'] as String;
    final visual = mod['visual'] as String;
    final intro = mod['intro'] as String;
    final modSteps = (mod['steps'] as List<String>);
    final practiceList = (mod['practice'] as List<AiPendingQuestion>);
    final quizList = (mod['quiz'] as List<AiInteractiveQuiz>);

    // 1. Mode Minta Petunjuk (Hint)
    if (mode == 'hint' ||
        RegExp(r'^(minta\s+petunjuk|petunjuk|hint|clue|kasih\s+clue|bingung|aku\s+bingung|susah)[?!.\s]*$')
            .hasMatch(rawLower)) {
      if (pendingQuestion != null && pendingQuestion.hint.isNotEmpty) {
        return AiChatReply(
          reply:
              'Tenang $userName, jangan menyerah ya! Kak Bintang kasih petunjuk (hint) untuk soal "${pendingQuestion.question}": 💡',
          visualExample: pendingQuestion.visual.isNotEmpty ? pendingQuestion.visual : visual,
          steps: [
            'Petunjuk Utama: ${pendingQuestion.hint}',
            'Coba hitung pelan-pelan dari petunjuk di atas, lalu ketik angka jawabanmu di kolom chat ya!',
          ],
          hint: pendingQuestion.hint,
          topic: pendingQuestion.topic,
          pendingQuestion: pendingQuestion,
        );
      }
      return AiChatReply(
        reply: 'Ini petunjuk pintar untuk materi $label $emoji, $userName! 💡',
        visualExample: visual,
        steps: modSteps,
        hint:
            'Ketik soal matematika yang sedang kamu kerjakan, nanti Kak Bintang berikan clue langkah demi langkah tanpa langsung membocorkan jawabannya!',
        topic: activeTopic,
      );
    }

    // 2. Cek apakah anak sedang menjawab soal yang sedang dibimbing (pendingQuestion)
    if (pendingQuestion != null) {
      final cleanAns = rawLower.replaceAll('.', '').trim();
      final accepted = pendingQuestion.acceptedAnswers.map((e) => e.toLowerCase().trim()).toList();
      final numOnly = RegExp(r'\d+/\d+|\d+').firstMatch(cleanAns)?.group(0) ?? cleanAns;
      final isAttempt = RegExp(r'^\d+(/\d+)?(\s*(cm|m|kg|g|gram|menit|jam|apel|permen|kue|pohon|donat|potong))?$')
              .hasMatch(cleanAns) ||
          accepted.contains(cleanAns);

      if (isAttempt && !RegExp(r'[+\-*×÷:]').hasMatch(cleanAns.replaceAll(RegExp(r'\d+/\d+'), ''))) {
        final isCorrect = accepted.contains(cleanAns) ||
            accepted.contains(numOnly) ||
            numOnly == pendingQuestion.expectedAnswer.toLowerCase();
        if (isCorrect) {
          return AiChatReply(
            reply:
                '🎉 Wah, HEBAT SEKALI $userName! Jawabanmu ($raw) BENAR! 🌟\n\nKamu berhasil menemukan jawabannya sendiri! ${pendingQuestion.fullSolution}',
            visualExample: pendingQuestion.visual.isNotEmpty ? pendingQuestion.visual : visual,
            steps: const [
              'Kamu sudah mengikuti langkah-langkah dengan sangat teliti!',
              'Mau coba Latihan Soal lagi atau Kuis Interaktif Pilihan Ganda?',
            ],
            topic: pendingQuestion.topic,
            gamePrompt: 'Karena jawabanmu benar, yuk kumpulkan bintang di game MathVenture!',
            recommendedGames: const ['spin', 'flashcard', 'matching'],
          );
        } else {
          return AiChatReply(
            reply:
                'Semangat $userName, jawaban "$raw" hampir tepat tapi masih belum pas nih! 😊\nYuk kita cek lagi pelan-pelan pakai petunjuk ini:',
            visualExample: pendingQuestion.visual.isNotEmpty ? pendingQuestion.visual : visual,
            steps: [
              'Soal yang sedang kita kerjakan: ${pendingQuestion.question}',
              '💡 Petunjuk (Clue): ${pendingQuestion.hint}',
              'Ayo coba hitung sekali lagi dan ketik jawaban barumu ya!',
            ],
            hint: pendingQuestion.hint,
            topic: pendingQuestion.topic,
            pendingQuestion: pendingQuestion,
          );
        }
      }
    }

    // 3. Mode Kuis Interaktif
    if (mode == 'quiz' || rawLower.contains('kuis interaktif') || rawLower.contains('pilihan ganda') || rawLower.startsWith('kuis')) {
      final pickedQuiz = quizList[_rng.nextInt(quizList.length)];
      return AiChatReply(
        reply:
            '🎯 Kuis Interaktif $label $emoji untuk $userName!\nBaca soalnya baik-baik, lalu klik salah satu pilihan jawaban (A, B, C, atau D) di bawah ini ya!',
        visualExample: pickedQuiz.visual,
        hint: 'Klik salah satu pilihan A, B, C, atau D untuk melihat feedback langsung!',
        topic: activeTopic,
        quiz: pickedQuiz,
      );
    }

    // 4. Mode Latihan Soal
    if (mode == 'practice' ||
        rawLower.contains('latihan soal') ||
        rawLower.contains('buatkan soal') ||
        rawLower.contains('contoh soal')) {
      final picked = practiceList[_rng.nextInt(practiceList.length)];
      return AiChatReply(
        reply:
            '📝 Latihan Soal $label $emoji buat $userName:\n\n"${picked.question}"\n\nKak Bintang tidak langsung kasih tahu jawabannya ya supaya kamu bisa berlatih! Coba ketik jawabanmu di kolom chat, atau klik tombol "Minta Petunjuk (Hint)" kalau butuh bantuan! 😊',
        visualExample: picked.visual,
        steps: modSteps,
        hint: picked.hint,
        topic: activeTopic,
        pendingQuestion: picked,
      );
    }

    // 5. Mode Pilih Materi atau Contoh Visual
    if (mode == 'topic' ||
        mode == 'visual' ||
        rawLower.startsWith('pilih materi') ||
        rawLower.startsWith('belajar materi') ||
        rawLower.contains('contoh visual')) {
      final firstPractice = practiceList.first;
      return AiChatReply(
        reply:
            'Halo $userName! Yuk kita belajar materi $label $emoji dengan contoh benda sehari-hari!\n\n$intro',
        visualExample: visual,
        steps: [
          ...modSteps,
          'Coba tantangan kecil ini yuk: ${firstPractice.question}',
        ],
        hint: firstPractice.hint,
        topic: activeTopic,
        pendingQuestion: firstPractice,
      );
    }

    // 6. Cek soal pecahan a/b + c/b
    final fracMatch = RegExp(r'(\d+)\s*/\s*(\d+)\s*([+\-])\s*(\d+)\s*/\s*(\d+)').firstMatch(rawLower);
    if (fracMatch != null) {
      final n1 = int.parse(fracMatch.group(1)!);
      final d1 = int.parse(fracMatch.group(2)!);
      final op = fracMatch.group(3)!;
      final n2 = int.parse(fracMatch.group(4)!);
      final d2 = int.parse(fracMatch.group(5)!);
      if (d1 == d2 && d1 > 0) {
        final resN = op == '+' ? n1 + n2 : n1 - n2;
        final ans = '$resN/$d1';
        final pq = AiPendingQuestion(
          question: '$n1/$d1 $op $n2/$d2',
          expectedAnswer: ans,
          acceptedAnswers: [ans],
          hint: 'Hitung dulu angka atasnya ($n1 $op $n2), lalu tulis per $d1 (.../$d1)!',
          visual: '🍕 Pizza dipotong $d1 bagian: $n1 potong $op $n2 potong',
          fullSolution: '$n1/$d1 $op $n2/$d2 = $ans.',
          topic: 'pecahan',
        );
        return AiChatReply(
          reply:
              'Wah, soal pecahan yang seru! 🍕 Yuk kita kerjakan $n1/$d1 $op $n2/$d2 langkah demi langkah tanpa langsung bocorin jawabannya ya!',
          visualExample: pq.visual,
          steps: [
            'Langkah 1: Lihat angka penyebut di bawah. Keduanya sudah sama-sama angka $d1.',
            'Langkah 2: Kita cukup menghitung angka pembilang di atasnya saja: $n1 $op $n2.',
            'Langkah 3: Coba ketik berapa pecahan hasil akhirnya (misal a/$d1)!',
          ],
          hint: pq.hint,
          topic: 'pecahan',
          pendingQuestion: pq,
        );
      }
    }

    // 7. Cek operasi hitung a (+|-|*|/) b -> Bimbing tanpa langsung memberi jawaban akhir!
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

      if (op == '*') {
        final ans = (a * b).toString();
        final prev = a > 1 ? (a - 1) * b : 0;
        final pq = AiPendingQuestion(
          question: '$a × $b',
          expectedAnswer: ans,
          acceptedAnswers: [ans],
          hint: 'Coba hitung $prev ditambah $b! Ketik angka jawabanmu di kolom chat ya!',
          visual: '🍎 Bayangkan ada $a piring, dan setiap piring berisi $b buah apel.',
          fullSolution: '$a × $b = $ans.',
          topic: 'perkalian',
        );
        return AiChatReply(
          reply:
              'Yuk kita pecahkan soal perkalian $a × $b sama-sama! Kak Bintang bimbing caranya ya, nanti kamu yang tebak hasil akhirnya! 😊',
          visualExample: pq.visual,
          steps: [
            'Langkah 1: $a × $b artinya menjumlahkan angka $b sebanyak $a kali.',
            if (a > 1)
              'Langkah 2: Kalau ${a - 1} × $b saja sudah $prev, sekarang tinggal tambahkan $b satu kali lagi ($prev + $b).',
            'Langkah 3: Yuk coba kamu hitung berapa hasil akhirnya dan ketik di bawah ya!',
          ],
          hint: pq.hint,
          topic: 'perkalian',
          pendingQuestion: pq,
        );
      } else if (op == '/') {
        if (b == 0) {
          return const AiChatReply(
            reply: 'Wah, dalam matematika suatu bilangan tidak bisa dibagi 0 ya! Coba bagi dengan angka selain 0 yuk 😊',
            visualExample: '🍬 Permen tidak bisa dibagikan ke 0 wadah.',
            topic: 'pembagian',
          );
        }
        final resNum = a / b;
        final ans = (a % b == 0) ? (a ~/ b).toString() : resNum.toStringAsFixed(2);
        final pq = AiPendingQuestion(
          question: '$a ÷ $b',
          expectedAnswer: ans,
          acceptedAnswers: [ans],
          hint: 'Coba hitung loncat kelipatan $b: $b, ${b * 2}, ${b * 3}... Ada di urutan ke berapa angka $a?',
          visual: '🍬 Bayangkan kamu punya $a permen yang dibagikan sama rata kepada $b temanmu.',
          fullSolution: 'Karena $b × $ans = $a, maka $a ÷ $b = $ans.',
          topic: 'pembagian',
        );
        return AiChatReply(
          reply:
              'Ayo kita cari hasil dari $a ÷ $b bersama-sama! Ikuti panduan mudah ini dulu yuk! 🌟',
          visualExample: pq.visual,
          steps: [
            'Langkah 1: Pembagian adalah kebalikan dari perkalian.',
            'Langkah 2: Pikirkan: $b dikali berapa ya yang hasilnya $a? ($b × ... = $a)',
            'Langkah 3: Hitung kelipatan $b sampai bertemu angka $a, lalu ketik jawabanmu di chat!',
          ],
          hint: pq.hint,
          topic: 'pembagian',
          pendingQuestion: pq,
        );
      } else if (op == '+') {
        final ans = (a + b).toString();
        final sA = a % 10;
        final sB = b % 10;
        final pq = AiPendingQuestion(
          question: '$a + $b',
          expectedAnswer: ans,
          acceptedAnswers: [ans],
          hint: 'Angka satuannya (paling belakang) adalah ${(sA + sB) % 10}. Coba gabungkan dengan hasil puluhan/ratusannya!',
          visual: '🍎 Kelompok pertama ada $a apel, lalu digabung lagi dengan $b apel.',
          fullSolution: '$a + $b = $ans.',
          topic: 'penjumlahan',
        );
        return AiChatReply(
          reply: 'Siap! Yuk kita hitung $a + $b langkah demi langkah. Kamu yang tentukan hasil akhirnya ya! 🙌',
          visualExample: pq.visual,
          steps: [
            'Langkah 1: Jumlahkan angka SATUAN (paling kanan): $sA + $sB = ${sA + sB}.',
            'Langkah 2: Lanjutkan jumlahkan angka puluhan dan ratusannya beserta simpanannya.',
            'Langkah 3: Menurutmu berapa hasil akhir dari $a + $b? Ketik jawabanmu yuk!',
          ],
          hint: pq.hint,
          topic: 'penjumlahan',
          pendingQuestion: pq,
        );
      } else if (op == '-') {
        final ans = (a - b).toString();
        final sA = a % 10;
        final sB = b % 10;
        final pq = AiPendingQuestion(
          question: '$a - $b',
          expectedAnswer: ans,
          acceptedAnswers: [ans],
          hint: 'Angka paling belakang (satuan) dari jawabannya adalah ${(a - b).abs() % 10}. Yuk ketik hasil lengkapnya!',
          visual: '🧁 Mula-mula ada $a kue, lalu dimakan sebanyak $b kue.',
          fullSolution: '$a - $b = $ans.',
          topic: 'pengurangan',
        );
        return AiChatReply(
          reply: 'Yuk kita selesaikan pengurangan $a - $b pelan-pelan! Kak Bintang kasih panduannya ya 😊',
          visualExample: pq.visual,
          steps: [
            sA >= sB
                ? 'Langkah 1: Kurangkan angka SATUAN (paling kanan): $sA - $sB = ${sA - sB}.'
                : 'Langkah 1: Karena satuan $sA lebih kecil dari $sB, pinjam 1 puluhan menjadi ${sA + 10} - $sB = ${sA + 10 - sB}.',
            'Langkah 2: Lanjutkan kurangkan bagian puluhan dan ratusannya.',
            'Langkah 3: Coba ketik berapa sisa akhirnya menurut hitunganmu!',
          ],
          hint: pq.hint,
          topic: 'pengurangan',
          pendingQuestion: pq,
        );
      }
    }

    return AiChatReply(
      reply:
          'Halo $userName! 👋 Aku Kak Bintang, AI Tutor Matematikamu di MathVenture!\n\nYuk pilih kegiatan belajar yang kamu suka hari ini:\n1️⃣ Pilih Materi di atas (Perkalian ✖️, Pembagian ➗, Pecahan 🍕, Pengukuran 📏)\n2️⃣ Ketik soal matematikamu, nanti Kak Bintang bimbing langkah demi langkah!\n3️⃣ Klik "Latihan Soal" atau "Kuis Interaktif" di bawah!',
      visualExample: visual,
      steps: const [
        'Kak Bintang membimbingmu dengan contoh benda sehari-hari seperti apel 🍎, permen 🍬, dan pizza 🍕.',
        'Kalau ada soal yang sulit, klik tombol "Minta Petunjuk (Hint)" kapan saja!',
      ],
      hint: 'Klik salah satu topik materi di atas untuk mulai belajar yuk!',
      topic: activeTopic,
      gamePrompt: 'Atau mainkan game matematika seru di bawah ini:',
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

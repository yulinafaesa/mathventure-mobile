import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Progress satu materi.
/// Persen: dipelajari = 50%, quiz dikerjakan = +50%. Tuntas bila keduanya.
class MateriProgres {
  bool dipelajari = false;
  bool kuis = false;
  int skor = 0;
  DateTime? tanggal;

  int get persen => (dipelajari ? 50 : 0) + (kuis ? 50 : 0);
  bool get tuntas => dipelajari && kuis;
}

/// Progress belajar siswa.
///
/// Disimpan lokal di perangkat (per nama siswa) memakai shared_preferences.
/// Berisi total benar/salah, skor, hari berturut-turut (streak api), dan
/// progress tiap materi untuk layar Materi, Progress, dan Riwayat.
class ProgressStore extends ChangeNotifier {
  ProgressStore._();
  static final ProgressStore instance = ProgressStore._();

  static const List<String> daftarBawaan = [
    'Mengenal Bilangan',
    'Penjumlahan & Pengurangan',
    'Bentuk Geometri',
    'Perbandingan Ukuran',
  ];

  String _keyPrefix = 'progress_guest';

  int totalBenar = 0;
  int totalSalah = 0;

  /// Jumlah ronde kuis yang sudah diselesaikan.
  int rounds = 0;

  /// Jumlah skor (0-100) dari semua ronde kuis.
  int totalScore = 0;

  /// Jumlah hari berturut-turut siswa belajar (membuka materi atau kuis).
  int streak = 0;

  String _lastDay = '';

  /// Daftar judul materi (dari server, atau bawaan bila server mati).
  List<String> daftar = List<String>.of(daftarBawaan);

  /// Materi yang terakhir dipelajari. Hasil kuis dicatat ke materi ini.
  String? materiAktif;

  final Map<String, MateriProgres> _materi = {};

  static String _kunci(String judul) => judul.trim().toLowerCase();
  static String _dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

  MateriProgres dataMateri(String judul) =>
      _materi[_kunci(judul)] ?? MateriProgres();

  int persen(String judul) => dataMateri(judul).persen;

  int get jumlahTuntas => daftar.where((j) => dataMateri(j).tuntas).length;

  /// Rata-rata persen semua materi, 0.0 sampai 1.0.
  double get rataPersen {
    if (daftar.isEmpty) return 0;
    final jumlah = daftar.fold<int>(0, (a, j) => a + persen(j));
    return jumlah / (daftar.length * 100);
  }

  Future<void> loadFor(String nama) async {
    final clean = nama.trim().toLowerCase();
    _keyPrefix = 'progress_${clean.isEmpty ? 'guest' : clean}';
    totalBenar = 0;
    totalSalah = 0;
    rounds = 0;
    totalScore = 0;
    streak = 0;
    _lastDay = '';
    materiAktif = null;
    _materi.clear();
    try {
      final prefs = await SharedPreferences.getInstance();
      totalBenar = prefs.getInt('${_keyPrefix}_benar') ?? 0;
      totalSalah = prefs.getInt('${_keyPrefix}_salah') ?? 0;
      rounds = prefs.getInt('${_keyPrefix}_rounds') ?? 0;
      totalScore = prefs.getInt('${_keyPrefix}_score') ?? 0;
      streak = prefs.getInt('${_keyPrefix}_streak') ?? 0;
      _lastDay = prefs.getString('${_keyPrefix}_lastday') ?? '';
      final awal = '${_keyPrefix}_m_';
      for (final k in prefs.getKeys()) {
        if (!k.startsWith(awal)) continue;
        final isi = (prefs.getString(k) ?? '').split('|');
        if (isi.length < 4) continue;
        final m = MateriProgres()
          ..dipelajari = isi[0] == '1'
          ..kuis = isi[1] == '1'
          ..skor = int.tryParse(isi[2]) ?? 0;
        final ms = int.tryParse(isi[3]);
        if (ms != null && ms > 0) {
          m.tanggal = DateTime.fromMillisecondsSinceEpoch(ms);
        }
        _materi[k.substring(awal.length)] = m;
      }
      final d = prefs.getStringList('progress_daftar');
      if (d != null && d.isNotEmpty) daftar = d;
    } catch (_) {
      // Penyimpanan tidak tersedia: lanjut dengan nilai nol.
    }
    notifyListeners();
  }

  /// Daftarkan judul materi yang dipakai layar Materi.
  Future<void> setDaftar(List<String> judul) async {
    if (judul.isEmpty || listEquals(judul, daftar)) return;
    daftar = List<String>.of(judul);
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('progress_daftar', daftar);
    } catch (_) {}
  }

  void _perbaruiStreak() {
    final now = DateTime.now();
    final today = _dayKey(now);
    final yesterday = _dayKey(now.subtract(const Duration(days: 1)));
    if (_lastDay != today) {
      streak = (_lastDay == yesterday) ? streak + 1 : 1;
      _lastDay = today;
    }
  }

  /// Materi sudah dipelajari (membuka/membaca materi sampai selesai).
  Future<void> markDipelajari(String judul) async {
    materiAktif = judul;
    final m = _materi.putIfAbsent(_kunci(judul), () => MateriProgres());
    m.dipelajari = true;
    _perbaruiStreak();
    notifyListeners();
    await _simpan(judul);
  }

  Future<void> recordRound({required int benar, required int salah}) async {
    final total = benar + salah;
    if (total <= 0) return;
    final skor = ((benar / total) * 100).round();
    totalBenar += benar;
    totalSalah += salah;
    rounds += 1;
    totalScore += skor;
    _perbaruiStreak();

    // Hasil kuis dicatat ke materi yang terakhir dipelajari.
    final aktif = materiAktif;
    MateriProgres? m;
    if (aktif != null) {
      m = _materi[_kunci(aktif)];
      if (m != null && m.dipelajari) {
        m.kuis = true;
        m.skor = skor;
        m.tanggal = DateTime.now();
      }
    }
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('${_keyPrefix}_benar', totalBenar);
      await prefs.setInt('${_keyPrefix}_salah', totalSalah);
      await prefs.setInt('${_keyPrefix}_rounds', rounds);
      await prefs.setInt('${_keyPrefix}_score', totalScore);
      await prefs.setInt('${_keyPrefix}_streak', streak);
      await prefs.setString('${_keyPrefix}_lastday', _lastDay);
    } catch (_) {
      // Abaikan: progress tetap tersimpan di memori untuk sesi ini.
    }
    if (aktif != null) await _simpan(aktif);
  }

  Future<void> _simpan(String judul) async {
    final m = _materi[_kunci(judul)];
    if (m == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        '${_keyPrefix}_m_${_kunci(judul)}',
        '${m.dipelajari ? 1 : 0}|${m.kuis ? 1 : 0}|${m.skor}|${m.tanggal?.millisecondsSinceEpoch ?? 0}',
      );
      await prefs.setInt('${_keyPrefix}_streak', streak);
      await prefs.setString('${_keyPrefix}_lastday', _lastDay);
    } catch (_) {}
  }
}

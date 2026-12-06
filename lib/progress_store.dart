import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Progress belajar siswa.
///
/// Backend MathVenture saat ini belum punya endpoint progress, jadi data
/// disimpan lokal di perangkat (per nama siswa) memakai shared_preferences.
class ProgressStore extends ChangeNotifier {
  ProgressStore._();
  static final ProgressStore instance = ProgressStore._();

  String _keyPrefix = 'progress_guest';

  int totalBenar = 0;
  int totalSalah = 0;

  /// Jumlah ronde kuis yang sudah diselesaikan (ditampilkan sebagai "level selesai").
  int rounds = 0;

  /// Jumlah skor (0-100) dari semua ronde kuis.
  int totalScore = 0;

  /// Jumlah hari berturut-turut siswa menyelesaikan kuis.
  int streak = 0;

  String _lastDay = '';

  static String _dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

  Future<void> loadFor(String nama) async {
    final clean = nama.trim().toLowerCase();
    _keyPrefix = 'progress_${clean.isEmpty ? 'guest' : clean}';
    totalBenar = 0;
    totalSalah = 0;
    rounds = 0;
    totalScore = 0;
    streak = 0;
    _lastDay = '';
    try {
      final prefs = await SharedPreferences.getInstance();
      totalBenar = prefs.getInt('${_keyPrefix}_benar') ?? 0;
      totalSalah = prefs.getInt('${_keyPrefix}_salah') ?? 0;
      rounds = prefs.getInt('${_keyPrefix}_rounds') ?? 0;
      totalScore = prefs.getInt('${_keyPrefix}_score') ?? 0;
      streak = prefs.getInt('${_keyPrefix}_streak') ?? 0;
      _lastDay = prefs.getString('${_keyPrefix}_lastday') ?? '';
    } catch (_) {
      // Penyimpanan tidak tersedia: lanjut dengan nilai nol.
    }
    notifyListeners();
  }

  Future<void> recordRound({required int benar, required int salah}) async {
    final total = benar + salah;
    if (total <= 0) return;
    totalBenar += benar;
    totalSalah += salah;
    rounds += 1;
    totalScore += ((benar / total) * 100).round();

    final now = DateTime.now();
    final today = _dayKey(now);
    final yesterday = _dayKey(now.subtract(const Duration(days: 1)));
    if (_lastDay != today) {
      streak = (_lastDay == yesterday) ? streak + 1 : 1;
      _lastDay = today;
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
  }
}

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pengaturan aplikasi: bahasa (Indonesia / Inggris) dan musik latar.
/// Nilainya disimpan di perangkat dengan shared_preferences.
class AppSettings extends ChangeNotifier {
  AppSettings._();
  static final AppSettings instance = AppSettings._();

  static const String _kLanguage = 'settings_language';
  static const String _kMusic = 'settings_music_on';

  String _language = 'id';
  bool _musicOn = true;

  /// Kode bahasa aktif: `id` atau `en`.
  String get language => _language;
  bool get musicOn => _musicOn;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lang = prefs.getString(_kLanguage) ?? 'id';
      if (lang == 'id' || lang == 'en') _language = lang;
      _musicOn = prefs.getBool(_kMusic) ?? true;
    } catch (_) {
      // Pakai nilai bawaan bila penyimpanan tidak tersedia.
    }
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    if (code != 'id' && code != 'en') return;
    _language = code;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kLanguage, code);
    } catch (_) {}
  }

  Future<void> setMusicOn(bool value) async {
    _musicOn = value;
    notifyListeners();
    if (value) {
      await MusicService.instance.play();
    } else {
      await MusicService.instance.pause();
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kMusic, value);
    } catch (_) {}
  }
}

/// Pemutar backsound. Semua panggilan dibungkus try/catch supaya masalah audio
/// (misalnya browser memblokir autoplay) tidak pernah membuat aplikasi error.
class MusicService {
  MusicService._();
  static final MusicService instance = MusicService._();

  static const String _asset = 'audio/backsound.wav';

  AudioPlayer? _player;
  bool _playing = false;
  bool _busy = false;
  bool _suspendedByLifecycle = false;

  /// Memulai musik (bila pengaturan musik ON). Aman dipanggil berulang kali.
  Future<void> play() async {
    if (!AppSettings.instance.musicOn || _busy) return;
    _busy = true;
    try {
      final player = _player ??= AudioPlayer();
      await player.setReleaseMode(ReleaseMode.loop);
      await player.setVolume(0.35);
      if (player.state == PlayerState.paused) {
        await player.resume();
      } else if (player.state != PlayerState.playing) {
        await player.play(AssetSource(_asset));
      }
      _playing = true;
    } catch (e) {
      // Biasanya browser menolak autoplay sebelum ada sentuhan pertama.
      _playing = false;
      debugPrint('MusicService.play gagal: $e');
    } finally {
      _busy = false;
    }
  }

  /// Dipanggil saat pengguna menyentuh layar: memulai musik jika belum jalan.
  Future<void> ensureStarted() async {
    if (_playing || _suspendedByLifecycle) return;
    await play();
  }

  Future<void> pause() async {
    try {
      await _player?.pause();
    } catch (e) {
      debugPrint('MusicService.pause gagal: $e');
    }
    _playing = false;
  }

  /// Aplikasi masuk ke latar belakang: hentikan sementara tanpa mengubah pengaturan.
  Future<void> onAppBackground() async {
    _suspendedByLifecycle = true;
    try {
      await _player?.pause();
    } catch (_) {}
  }

  /// Aplikasi kembali ke depan: lanjutkan bila musik ON dan sebelumnya sudah berjalan.
  Future<void> onAppForeground() async {
    _suspendedByLifecycle = false;
    if (_playing && AppSettings.instance.musicOn) {
      try {
        await _player?.resume();
      } catch (_) {}
    }
  }
}

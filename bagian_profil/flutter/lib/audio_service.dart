
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'api_service.dart';

class AudioService with WidgetsBindingObserver {
  AudioService._();

  static final AudioService instance = AudioService._();

  static const String _berkas = 'audio/backsound.mp3';
  static const double _volume = 0.4;

  final AudioPlayer _player = AudioPlayer();

  Future<void>? _initFuture;

  bool _aktif = true;
  bool _dijeda = false;
  bool _sedangMemutar = false;
  bool _sudahInit = false;

  bool get aktif => _aktif;

  Future<void> init() {
    return _initFuture ??= _mulai();
  }

  Future<void> _mulai() async {
    WidgetsBinding.instance.addObserver(this);

    try {
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.setVolume(_volume);
      _sudahInit = true;
      debugPrint('AudioService: siap');
    } catch (e) {
      debugPrint('AudioService init error: $e');
    }
  }

  Future<void> muatDariServer() async {
    await init();

    try {
      final data = await ApiService.getSettings();

      if (data['status'] == 'success') {
        final p = data['pengaturan'] ?? {};
        final nilai = p['musik'];

        _aktif = nilai == true ||
            nilai == 1 ||
            nilai == '1';
      }

      debugPrint('Musik dari server: $_aktif');

      if (!kIsWeb) {
        await _terapkan();
      }
    } catch (e) {
      debugPrint('Gagal memuat pengaturan musik: $e');
    }
  }

  Future<bool> setMusik(bool aktif) async {
    await init();

    final sebelumnya = _aktif;
    _aktif = aktif;

    if (!aktif) {
      await _hentikan();
    } else if (!kIsWeb) {
      await _terapkan();
    }

    try {
      final data = await ApiService.saveSettings(musik: aktif);

      if (data['status'] == 'success') {
        return true;
      }

      _aktif = sebelumnya;
      if (!kIsWeb) await _terapkan();
      return false;
    } catch (e) {
      debugPrint('Gagal menyimpan musik: $e');
      _aktif = sebelumnya;
      if (!kIsWeb) await _terapkan();
      return false;
    }
  }

  /// Dipanggil saat pengguna menyentuh layar.
  /// Ini membantu memenuhi aturan autoplay browser.
  Future<void> sentuhan() async {
    if (!_aktif || _dijeda || _sedangMemutar) return;

    await init();

    if (!_sudahInit) return;

    if (_player.state == PlayerState.playing) return;

    _sedangMemutar = true;

    try {
      debugPrint('AudioService: mulai memutar musik');

      // Jangan stop terlebih dahulu pada sentuhan pengguna.
      // Langsung mulai agar izin autoplay browser tidak hilang.
      await _player.play(AssetSource(_berkas));

      debugPrint('AudioService: perintah play berhasil');
    } catch (e) {
      debugPrint('AudioService play error: $e');
    } finally {
      _sedangMemutar = false;
    }
  }

  Future<void> _terapkan() async {
    if (!_sudahInit || _sedangMemutar) return;

    if (_aktif && !_dijeda) {
      if (_player.state == PlayerState.playing) return;

      _sedangMemutar = true;

      try {
        if (_player.state == PlayerState.paused) {
          await _player.resume();
        } else {
          await _player.play(AssetSource(_berkas));
        }
      } catch (e) {
        debugPrint('AudioService play error: $e');
      } finally {
        _sedangMemutar = false;
      }
    } else {
      await _hentikan();
    }
  }

  Future<void> _hentikan() async {
    try {
      await _player.pause();
    } catch (e) {
      debugPrint('AudioService pause error: $e');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (kIsWeb) return;

    _dijeda = state != AppLifecycleState.resumed;

    if (_dijeda) {
      _hentikan();
    } else {
      _terapkan();
    }
  }
}

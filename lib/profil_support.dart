import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'api_service.dart' as tim;
import 'app_routes.dart';
import 'app_session.dart';
import 'app_settings.dart';
import 'progress_store.dart';

// ===========================================================================
// Jembatan antara layar Profil/Pengaturan buatan Tania dan aplikasi gabungan.
// Layar-layar itu tetap memanggil AppLanguage, ProfilApi, dan AudioService,
// tetapi isinya sekarang memakai data aplikasi gabungan (AppSession,
// AppSettings, ProgressStore) dan backend temanmu.
// ===========================================================================

/// Bahasa aktif aplikasi (ikut pengaturan bahasa aplikasi gabungan).
class AppLanguage {
  static bool get english => AppSettings.instance.language == 'en';

  static String teks(String indonesia, String inggris) =>
      english ? inggris : indonesia;

  static void ubah(String bahasa) {
    AppSettings.instance.setLanguage(bahasa == 'en' ? 'en' : 'id');
  }
}

/// Musik: memakai pemutar musik aplikasi gabungan (AppSettings/MusicService).
class AudioService {
  AudioService._();
  static final AudioService instance = AudioService._();

  bool get aktif => AppSettings.instance.musicOn;

  Future<bool> setMusik(bool aktif) async {
    await AppSettings.instance.setMusicOn(aktif);
    return true;
  }
}

/// Data untuk layar Profil, Data Anak, Pengaturan, dan Tentang.
/// Semua fungsi mengembalikan Map {status: 'success' | 'error', ...}.
class ProfilApi {
  static bool _suara = true;

  static String? fotoUrl(String? avatar) => null;

  /// Kelas di aplikasi gabungan berbentuk teks "3 SD"; layar Profil memakai angka.
  static int? _kelasAngka(String kelas) {
    final cocok = RegExp(r'\d+').firstMatch(kelas);
    return cocok == null ? null : int.tryParse(cocok.group(0)!);
  }

  static Future<Map<String, dynamic>> getProfile() async {
    final p = ProgressStore.instance;
    return {
      'status': 'success',
      'user': {
        'nama': AppSession.nama,
        'kelas': _kelasAngka(AppSession.kelas),
        'avatar': null,
      },
      'statistik': {
        'level_selesai': p.jumlahTuntas,
        'total_skor': p.totalScore,
        'hari_beruntun': p.streak,
      },
    };
  }

  static Future<Map<String, dynamic>> updateProfile(
      {String? nama, int? kelas}) async {
    final user = AppSession.user;
    if (user == null) {
      return {'status': 'error', 'message': 'Belum masuk. Silakan login dulu.'};
    }
    try {
      final baru = await tim.ApiService.updateUser(
        id: user.id,
        nama: nama ?? user.nama,
        kelas: kelas != null ? '$kelas SD' : user.kelas,
        sekolah: user.sekolah,
        token: user.token,
      );
      AppSession.start(baru);
      return {'status': 'success'};
    } on tim.ApiAuthException catch (e) {
      return {'status': 'error', 'message': e.message};
    } catch (_) {
      return {
        'status': 'error',
        'message': 'Tidak bisa terhubung ke server. Pastikan backend menyala.'
      };
    }
  }

  static Future<Map<String, dynamic>> getSettings() async => {
        'status': 'success',
        'pengaturan': {
          'bahasa': AppSettings.instance.language,
          'suara': _suara,
          'musik': AppSettings.instance.musicOn,
        },
      };

  static Future<Map<String, dynamic>> saveSettings(
      {String? bahasa, bool? suara, bool? musik}) async {
    if (bahasa != null) await AppSettings.instance.setLanguage(bahasa);
    if (suara != null) _suara = suara;
    if (musik != null) await AppSettings.instance.setMusicOn(musik);
    return {'status': 'success'};
  }

  static Future<Map<String, dynamic>> getAbout() async => {
        'status': 'success',
        'versi': '1.0.0',
        'deskripsi':
            'Mathventure adalah aplikasi belajar matematika yang seru untuk siswa SD, dengan materi, kuis, dan permainan yang bikin anak semangat belajar.',
      };
}

// ---------------------------------------------------------------------------
// Warna & font
// ---------------------------------------------------------------------------
class AppColors {
  static const background = Color(0xFFFEF9EC);
  static const heroBlue = Color(0xFF9ACBEE);
  static const bubble = Color(0xFFFFF3C9);
  static const ink = Color(0xFF2B2B2B);
  static const grey = Color(0xFF555555);
  static const purple = Color(0xFF7B5CE5);
  static const pinkCard = Color(0xFFFBE4EC);
  static const blueCard = Color(0xFFD5E9F9);
  static const yellowCard = Color(0xFFFFF0B8);
  static const lavenderCard = Color(0xFFE3D8F7);
  static const badgeBlue = Color(0xFF3B9AE1);
  static const startPink = Color(0xFFEE97B5);
  static const successBg = Color(0xFFD9F4E3);
  static const success = Color(0xFF3DA66A);
}

/// Font judul (rounded, mirip desain)
TextStyle judulFont(double size,
        {Color color = AppColors.ink, FontWeight w = FontWeight.w600}) =>
    GoogleFonts.fredoka(fontSize: size, fontWeight: w, color: color);

/// Font teks biasa
TextStyle bodyFont(double size,
        {Color color = AppColors.grey, FontWeight w = FontWeight.w400}) =>
    GoogleFonts.poppins(fontSize: size, fontWeight: w, color: color);

// ---------------------------------------------------------------------------
// Data
// ---------------------------------------------------------------------------
class Materi {
  final String judul;
  final Color warna;
  final Color warnaSkor;
  final Widget ikon;
  final String? tanggal;
  final int? skor;
  final int persen;

  const Materi({
    required this.judul,
    required this.warna,
    required this.warnaSkor,
    required this.ikon,
    this.tanggal,
    this.skor,
    this.persen = 0,
  });

  bool get tuntas => skor != null;
}

const List<String> _namaBulan = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

String _formatTanggal(DateTime d) {
  String dua(int n) => n.toString().padLeft(2, '0');
  return '${d.day} ${_namaBulan[d.month - 1]} ${d.year} . ${dua(d.hour)}:${dua(d.minute)}';
}

/// Daftar materi untuk layar Progress dan Riwayat, diambil dari data nyata
/// (ProgressStore): materi yang dipelajari dan quiz yang sudah dikerjakan.
List<Materi> daftarMateriSekarang() {
  final store = ProgressStore.instance;
  const warna = [
    AppColors.pinkCard,
    AppColors.blueCard,
    AppColors.yellowCard,
    AppColors.lavenderCard,
  ];
  const warnaSkor = [
    Color(0xFFE0457B),
    Color(0xFF2F8FE0),
    Color(0xFFE0A100),
    AppColors.purple,
  ];
  final hasil = <Materi>[];
  for (var i = 0; i < store.daftar.length; i++) {
    final judul = store.daftar[i];
    final data = store.dataMateri(judul);
    final Widget ikon;
    switch (i % 4) {
      case 0:
        ikon = Text('123',
            style: judulFont(17,
                color: const Color(0xFFD63A6B), w: FontWeight.w700));
      case 1:
        ikon = Text('+ -',
            style: judulFont(17, color: AppColors.badgeBlue, w: FontWeight.w700));
      case 2:
        ikon = const _GeometriIcon();
      default:
        ikon = const _UkuranIcon();
    }
    hasil.add(Materi(
      judul: judul,
      warna: warna[i % 4],
      warnaSkor: warnaSkor[i % 4],
      ikon: ikon,
      tanggal: data.tuntas && data.tanggal != null
          ? _formatTanggal(data.tanggal!)
          : null,
      skor: data.tuntas ? data.skor : null,
      persen: data.persen,
    ));
  }
  return hasil;
}

// ---------------------------------------------------------------------------
// Layar 1: Progress
// ---------------------------------------------------------------------------
class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: ProgressStore.instance,
        builder: (context, _) => _isi(context),
      );

  Widget _isi(BuildContext context) {
    final daftar = daftarMateriSekarang();
    final selesai = daftar.where((m) => m.tuntas).length;
    final total = daftar.length;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 28),
          children: [
            const AppHeader(judul: 'Progress'),
            const SizedBox(height: 18),
            HeroCard(
              bubble: const _Bubble(
                judul: 'Hallo teman hebat!',
                isi: 'Pilih riwayat yang mau kamu lihat ya...',
              ),
              bawah: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('$selesai dari $total materi tuntas',
                      style: judulFont(11.5, w: FontWeight.w600)),
                  const SizedBox(height: 5),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: ProgressStore.instance.rataPersen,
                      minHeight: 9,
                      backgroundColor: Colors.white,
                      color: const Color(0xFFF4A9C2),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            MenuCard(
              warna: AppColors.blueCard,
              ikon: const _Gambar(
                  path: 'assets/star.png',
                  ikon: Icons.star_rounded,
                  warna: Color(0xFFFFD21F),
                  ukuran: 42),
              judul: 'Riwayat Skor',
              deskripsi:
                  'Lihat nilai dari setiap materi yang sudah kamu kerjakan.',
              warnaPanah: const Color(0xFF5DADF0),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const RiwayatSkorPage())),
            ),
            const SizedBox(height: 22),
            MenuCard(
              warna: AppColors.lavenderCard,
              ikon: const _Gambar(
                  path: 'assets/check.png',
                  ikon: Icons.check_circle_rounded,
                  warna: Color(0xFF2FA862),
                  ukuran: 44),
              judul: 'Riwayat Materi Selesai',
              deskripsi:
                  'Cek materi mana saja yang sudah tuntas kamu pelajari.',
              warnaPanah: const Color(0xFF8B63E6),
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const RiwayatSelesaiPage())),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Layar 2: Riwayat Skor
// ---------------------------------------------------------------------------
class RiwayatSkorPage extends StatelessWidget {
  const RiwayatSkorPage({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: ProgressStore.instance,
        builder: (context, _) => _isi(context),
      );

  Widget _isi(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 28),
          children: [
            const AppHeader(judul: 'Riwayat Skor'),
            const SizedBox(height: 18),
            HeroCard(
              bubble: const _Bubble(
                judul: 'Kamu Hebat!',
                isi: 'Terus Tingkatkan Skor mu yaaa...',
                judulBesar: true,
              ),
              bawah: const _BintangGambar(),
            ),
            const SizedBox(height: 18),
            for (final m in daftarMateriSekarang()) ...[
              MateriCard(materi: m, mode: MateriMode.skor),
              const SizedBox(height: 16),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Layar 3: Riwayat Materi Selesai
// ---------------------------------------------------------------------------
class RiwayatSelesaiPage extends StatelessWidget {
  const RiwayatSelesaiPage({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: ProgressStore.instance,
        builder: (context, _) => _isi(context),
      );

  Widget _isi(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 28),
          children: [
            const AppHeader(judul: 'Riwayat Materi Selesai'),
            const SizedBox(height: 18),
            _BannerKeren(
                fallback: Container(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 14),
              decoration: BoxDecoration(
                color: AppColors.lavenderCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.ink, width: 1.2),
                boxShadow: _shadow,
              ),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFD2F2DE), Color(0xFFEAF8EF)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const _Gambar(
                        path: 'assets/badge.png',
                        ikon: Icons.verified_rounded,
                        warna: AppColors.success,
                        ukuran: 54),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Keren!',
                              style: judulFont(20,
                                  color: const Color(0xFF1F5E3C))),
                          const SizedBox(height: 2),
                          Text(
                            'Kamu sudah menyelesaikan semua materi di bawah ini.',
                            style: bodyFont(11.5,
                                color: const Color(0xFF1F5E3C)),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.auto_awesome,
                        size: 22, color: Color(0xFFFFB800)),
                  ],
                ),
              ),
            )),
            const SizedBox(height: 18),
            for (final m in daftarMateriSekarang()) ...[
              MateriCard(materi: m, mode: MateriMode.selesai),
              const SizedBox(height: 16),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Komponen bersama
// ---------------------------------------------------------------------------
final List<BoxShadow> _shadow = [
  BoxShadow(
    color: Colors.black.withValues(alpha: 0.18),
    blurRadius: 5,
    offset: const Offset(0, 3),
  ),
];

/// Menampilkan gambar dari assets/. Kalau file gambarnya belum ada,
/// otomatis pakai ikon bawaan sebagai pengganti.
class _Gambar extends StatelessWidget {
  final String path;
  final IconData ikon;
  final Color warna;
  final double ukuran;

  const _Gambar({
    required this.path,
    required this.ikon,
    required this.warna,
    required this.ukuran,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      path,
      width: ukuran,
      height: ukuran,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stack) =>
          Icon(ikon, size: ukuran, color: warna),
    );
  }
}

class _StarFace extends StatelessWidget {
  final double size;

  const _StarFace({required this.size});

  @override
  Widget build(BuildContext context) {
    final mata = Container(
      width: size * 0.1,
      height: size * 0.1,
      decoration:
          const BoxDecoration(color: Color(0xFF6B4A12), shape: BoxShape.circle),
    );
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.star_rounded, size: size, color: const Color(0xFFFFC800)),
          Positioned(top: size * 0.42, left: size * 0.33, child: mata),
          Positioned(top: size * 0.42, right: size * 0.33, child: mata),
          Positioned(
            top: size * 0.58,
            child: Container(
              width: size * 0.2,
              height: size * 0.1,
              decoration: BoxDecoration(
                color: const Color(0xFF6B4A12),
                borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(size * 0.2)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Gambar lima bintang berwajah (assets/bintang.png). Bagian atas dan bawah
/// gambar dipotong supaya watermark tidak kelihatan. Kalau file belum ada,
/// otomatis pakai bintang buatan kode.
class _BintangGambar extends StatelessWidget {
  const _BintangGambar();

  @override
  Widget build(BuildContext context) {
    // Yang dipakai hanya deretan bintangnya (watermark di bawah dipotong),
    // lalu diperbesar sedikit supaya selebar kotak teks di atasnya.
    return Transform.scale(
      scale: 1.2,
      child: ClipRect(
        child: Align(
          alignment: const Alignment(0, -0.08),
          heightFactor: 0.24,
          child: Image.asset(
            'assets/bintang.png',
            width: double.infinity,
            fit: BoxFit.fitWidth,
            errorBuilder: (context, error, stack) => Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(5, (_) => const _StarFace(size: 28)),
            ),
          ),
        ),
      ),
    );
  }
}

/// Piala (assets/trophy.png). Gambar aslinya punya ruang kosong di atas dan
/// bawah plus goresan kecil di bagian bawah, jadi dipotong dan diperbesar.
class _Piala extends StatelessWidget {
  const _Piala();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 104,
      child: ClipRect(
        child: Align(
          alignment: const Alignment(0, -0.14),
          heightFactor: 0.615,
          child: Image.asset(
            'assets/trophy.png',
            width: 104,
            fit: BoxFit.fitWidth,
            errorBuilder: (context, error, stack) => const Icon(
                Icons.emoji_events_rounded,
                size: 92,
                color: Color(0xFFF2B01E)),
          ),
        ),
      ),
    );
  }
}

/// Banner "Keren!" dari gambar (assets/banner_keren.png). Kalau file belum
/// ada, otomatis pakai banner buatan kode.
class _BannerKeren extends StatelessWidget {
  final Widget fallback;

  const _BannerKeren({required this.fallback});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/banner_keren.png',
      width: double.infinity,
      fit: BoxFit.fitWidth,
      errorBuilder: (context, error, stack) => fallback,
    );
  }
}

class AppHeader extends StatelessWidget {
  final String judul;

  const AppHeader({super.key, required this.judul});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => Navigator.maybePop(context),
              child: Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                    color: Colors.white, shape: BoxShape.circle),
                child: const Icon(Icons.arrow_back_ios_new_rounded,
                    size: 16, color: AppColors.purple),
              ),
            ),
          ),
          Text(judul, style: judulFont(20, w: FontWeight.w600)),
        ],
      ),
    );
  }
}

class HeroCard extends StatelessWidget {
  final Widget bubble;
  final Widget bawah;

  const HeroCard({super.key, required this.bubble, required this.bawah});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 16, 14, 16),
      decoration: BoxDecoration(
        color: AppColors.heroBlue,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const _Piala(),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                bubble,
                const SizedBox(height: 12),
                bawah,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final String judul;
  final String isi;
  final bool judulBesar;

  const _Bubble(
      {required this.judul, required this.isi, this.judulBesar = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.bubble,
        borderRadius: BorderRadius.circular(16),
        boxShadow: _shadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(judul,
              style: judulFont(judulBesar ? 19 : 16, w: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(isi, style: bodyFont(10.5)),
        ],
      ),
    );
  }
}

class MenuCard extends StatelessWidget {
  final Color warna;
  final Widget ikon;
  final String judul;
  final String deskripsi;
  final Color warnaPanah;
  final VoidCallback onTap;

  const MenuCard({
    super.key,
    required this.warna,
    required this.ikon,
    required this.judul,
    required this.deskripsi,
    required this.warnaPanah,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: warna,
      borderRadius: BorderRadius.circular(22),
      elevation: 3,
      shadowColor: Colors.black45,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14)),
                child: Center(child: ikon),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(judul, style: judulFont(15, w: FontWeight.w600)),
                    const SizedBox(height: 3),
                    Text(deskripsi, style: bodyFont(10.5)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 32,
                height: 32,
                decoration:
                    BoxDecoration(color: warnaPanah, shape: BoxShape.circle),
                child: const Icon(Icons.arrow_forward_rounded,
                    size: 17, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum MateriMode { skor, selesai }

class MateriCard extends StatelessWidget {
  final Materi materi;
  final MateriMode mode;

  const MateriCard({super.key, required this.materi, required this.mode});

  @override
  Widget build(BuildContext context) {
    final m = materi;

    Widget isi;
    if (!m.tuntas) {
      isi = Text('Belum dikerjakan', style: bodyFont(10.5));
    } else if (mode == MateriMode.skor) {
      isi = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(m.tanggal!, style: bodyFont(10)),
          const SizedBox(height: 3),
          Text.rich(TextSpan(
            style: judulFont(14),
            children: [
              const TextSpan(text: 'Skor = '),
              TextSpan(
                  text: '${m.skor}', style: judulFont(14, color: m.warnaSkor)),
            ],
          )),
        ],
      );
    } else {
      isi = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(m.tanggal!, style: bodyFont(10)),
          const SizedBox(height: 5),
          const _Pill(teks: 'Tuntas', warna: AppColors.badgeBlue),
        ],
      );
    }

    Widget? trailing;
    if (!m.tuntas) {
      trailing = const _Pill(teks: 'Mulai >', warna: AppColors.startPink);
    } else if (mode == MateriMode.skor) {
      trailing = const _Pill(teks: 'Tuntas', warna: AppColors.badgeBlue);
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.of(context).pushNamed(AppRoutes.materi),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: m.warna,
        borderRadius: BorderRadius.circular(20),
        boxShadow: _shadow,
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(12)),
            child: Center(child: m.ikon),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m.judul, style: judulFont(15, w: FontWeight.w600)),
                const SizedBox(height: 2),
                isi,
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing,
          ],
        ],
      ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String teks;
  final Color warna;

  const _Pill({required this.teks, required this.warna});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(
        color: warna,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(teks, style: judulFont(12, color: Colors.white)),
    );
  }
}

// Ikon kecil buatan sendiri untuk materi geometri & ukuran
class _GeometriIcon extends StatelessWidget {
  const _GeometriIcon();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 36,
      height: 36,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            child: Container(
                width: 16,
                height: 16,
                decoration: const BoxDecoration(
                    color: Color(0xFFEF5B8B), shape: BoxShape.circle)),
          ),
          Positioned(
            right: 0,
            top: 9,
            child: Container(
                width: 17,
                height: 17,
                decoration: BoxDecoration(
                    color: const Color(0xFF3B9AE1),
                    borderRadius: BorderRadius.circular(4))),
          ),
          const Positioned(
            left: 2,
            bottom: 0,
            child: Icon(Icons.change_history_rounded,
                size: 19, color: Color(0xFFF2B01E)),
          ),
        ],
      ),
    );
  }
}

class _UkuranIcon extends StatelessWidget {
  const _UkuranIcon();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 36,
      height: 36,
      child: Stack(
        children: [
          Positioned(
            right: 2,
            top: 2,
            child: Container(
                width: 23,
                height: 23,
                decoration: const BoxDecoration(
                    color: AppColors.purple, shape: BoxShape.circle)),
          ),
          Positioned(
            left: 2,
            bottom: 2,
            child: Container(
                width: 12,
                height: 12,
                decoration: const BoxDecoration(
                    color: Color(0xFFF2B01E), shape: BoxShape.circle)),
          ),
        ],
      ),
    );
  }
}

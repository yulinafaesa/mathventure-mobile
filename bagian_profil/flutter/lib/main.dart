import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'audio_service.dart';
import 'login_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  AudioService.instance.init();
  runApp(const MyApp());
}

/// Bahasa aktif aplikasi. Halaman lain dapat memakai AppLanguage.teks().
class AppLanguage {
  static final ValueNotifier<bool> english = ValueNotifier<bool>(false);

  static String teks(String indonesia, String inggris) =>
      english.value ? inggris : indonesia;

  static void ubah(String bahasa) {
    english.value = bahasa == 'en';
  }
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

  const Materi({
    required this.judul,
    required this.warna,
    required this.warnaSkor,
    required this.ikon,
    this.tanggal,
    this.skor,
  });

  bool get tuntas => skor != null;
}

final List<Materi> daftarMateri = [
  Materi(
    judul: 'Mengenal Bilangan',
    warna: AppColors.pinkCard,
    warnaSkor: const Color(0xFFE0457B),
    ikon: Text('123',
        style: judulFont(17, color: const Color(0xFFD63A6B), w: FontWeight.w700)),
    tanggal: '21 Sep 2026 . 19:00',
    skor: 100,
  ),
  Materi(
    judul: 'Penjumlahan dan Pengurangan',
    warna: AppColors.blueCard,
    warnaSkor: const Color(0xFF2F8FE0),
    ikon: Text('+ -',
        style: judulFont(17, color: AppColors.badgeBlue, w: FontWeight.w700)),
    tanggal: '23 Sep 2026 . 15:30',
    skor: 90,
  ),
  Materi(
    judul: 'Bentuk Geometri',
    warna: AppColors.yellowCard,
    warnaSkor: const Color(0xFFE0A100),
    ikon: const _GeometriIcon(),
  ),
  Materi(
    judul: 'Perbandingan Ukuran',
    warna: AppColors.lavenderCard,
    warnaSkor: AppColors.purple,
    ikon: const _UkuranIcon(),
  ),
];

// ---------------------------------------------------------------------------
// App
// ---------------------------------------------------------------------------
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AppLanguage.english,
      builder: (context, _, __) => MaterialApp(
        title: 'Progress Belajar',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: AppColors.background,
          colorScheme: ColorScheme.fromSeed(seedColor: AppColors.purple),
        ),
        // Di Chrome/Windows layar dibatasi selebar HP supaya proporsinya
        // sama seperti desain. Di HP asli tidak ada efeknya.
        // Listener: Chrome baru mengizinkan musik setelah layar disentuh.
        builder: (context, child) => Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (_) => AudioService.instance.sentuhan(),
          child: ColoredBox(
            color: const Color(0xFF1B1B1F),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: ClipRect(child: child!),
              ),
            ),
          ),
        ),
        home: const LoginPage(),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Layar 1: Progress
// ---------------------------------------------------------------------------
class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context) {
    final selesai = daftarMateri.where((m) => m.tuntas).length;
    final total = daftarMateri.length;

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
                      value: selesai / total,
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
  Widget build(BuildContext context) {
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
            for (final m in daftarMateri) ...[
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
  Widget build(BuildContext context) {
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
            for (final m in daftarMateri) ...[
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

    return Container(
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

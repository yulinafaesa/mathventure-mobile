import 'package:flutter/material.dart';

import 'app_routes.dart';
import 'profil_support.dart';

// ---------------------------------------------------------------------------
// Warna & bayangan tambahan
// ---------------------------------------------------------------------------
const _kuning = Color(0xFFFFF3C9);
const _lavender = Color(0xFFE8D5FB);
const _ungu = Color(0xFF8B63E6);
const _biru = Color(0xFF3B9AE1);
const _pinkTombol = Color(0xFFF4A9C2);
const _pinkKartu = Color(0xFFF4B8CB);

final List<BoxShadow> _bayangan = [
  BoxShadow(
    color: Colors.black.withValues(alpha: 0.18),
    blurRadius: 5,
    offset: const Offset(0, 3),
  ),
];

/// Ambil URL foto dari balasan GET /profile (null kalau belum punya foto).
String? _fotoDari(Map<String, dynamic> data) =>
    ProfilApi.fotoUrl(data['user']?['avatar'] as String?);

void _buka(BuildContext context, Widget halaman) {
  Navigator.push(context, MaterialPageRoute(builder: (_) => halaman));
}

// ---------------------------------------------------------------------------
// Komponen kecil
// ---------------------------------------------------------------------------

/// Menampilkan gambar dari assets/. Kalau file-nya belum ada, pakai [fallback].
class _GambarIkon extends StatelessWidget {
  final String? path;
  final Widget fallback;
  final double ukuran;

  const _GambarIkon({this.path, required this.fallback, required this.ukuran});

  @override
  Widget build(BuildContext context) {
    if (path == null) return fallback;
    return Image.asset(
      path!,
      width: ukuran,
      height: ukuran,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stack) => fallback,
    );
  }
}

/// Ikon bulat berwarna. Kalau [asset] diisi dan file-nya ada, gambar itu
/// yang dipakai.
class _IkonBulat extends StatelessWidget {
  final IconData ikon;
  final Color warna;
  final Color latar;
  final double ukuran;
  final String? asset;

  const _IkonBulat({
    required this.ikon,
    required this.warna,
    required this.latar,
    this.ukuran = 48,
    this.asset,
  });

  @override
  Widget build(BuildContext context) {
    return _GambarIkon(
      path: asset,
      ukuran: ukuran,
      fallback: Container(
        width: ukuran,
        height: ukuran,
        decoration: BoxDecoration(color: latar, shape: BoxShape.circle),
        child: Icon(ikon, color: warna, size: ukuran * 0.52),
      ),
    );
  }
}

class _IkonInfo extends StatelessWidget {
  final double ukuran;

  const _IkonInfo({this.ukuran = 46});

  @override
  Widget build(BuildContext context) {
    return _GambarIkon(
      path: 'assets/icon_info.png',
      ukuran: ukuran,
      fallback: Container(
        width: ukuran,
        height: ukuran,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFF5A33B),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFE8892B), width: 3),
        ),
        child: Text('i', style: judulFont(ukuran * 0.55, color: Colors.white)),
      ),
    );
  }
}

class _TombolKembali extends StatelessWidget {
  const _TombolKembali();

  @override
  Widget build(BuildContext context) {
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: () => Navigator.maybePop(context),
      child: Container(
        width: 40,
        height: 40,
        decoration:
            const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        child: const Icon(Icons.arrow_back_ios_new_rounded,
            size: 16, color: AppColors.purple),
      ),
    );
  }
}

/// Logo Mathventure (assets/logo.png). Kalau belum ada, pakai logo sederhana.
class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFF3EEF8),
        border: Border.all(color: const Color(0xFFC5B3EA), width: 5),
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/logo.png',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stack) => Center(
            child: Text(
              'MATH\nVENTURE',
              textAlign: TextAlign.center,
              style: judulFont(10,
                  color: const Color(0xFFE85D9A), w: FontWeight.w700),
            ),
          ),
        ),
      ),
    );
  }
}

/// Baris atas: tombol kembali di kiri, logo di kanan.
class _BarAtas extends StatelessWidget {
  const _BarAtas();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [_TombolKembali(), _Logo()],
    );
  }
}

/// Kepala halaman profil: tombol kembali di kiri, [tengah] di tengah,
/// logo di kanan (opsional).
class _Kepala extends StatelessWidget {
  final Widget tengah;
  final bool logo;
  final double tinggi;

  const _Kepala({required this.tengah, this.logo = false, this.tinggi = 126});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: tinggi,
      child: Stack(
        children: [
          const Align(alignment: Alignment.topLeft, child: _TombolKembali()),
          Align(alignment: Alignment.topCenter, child: tengah),
          if (logo) const Align(alignment: Alignment.topRight, child: _Logo()),
        ],
      ),
    );
  }
}

/// Foto siswa. Kalau [fotoUrl] ada, dipakai foto dari server; kalau tidak,
/// dipakai assets/lala.png. [lencana] = ikon kecil ungu di pojok.
class _Avatar extends StatelessWidget {
  final double ukuran;
  final IconData? lencana;
  final String? fotoUrl;

  const _Avatar({this.ukuran = 118, this.lencana, this.fotoUrl});

  @override
  Widget build(BuildContext context) {
    // Gambar siswa.png sudah punya lingkaran pink sendiri.
    final gambarAsset = Image.asset(
      'assets/lala.png',
      width: ukuran,
      height: ukuran,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stack) => Container(
        width: ukuran,
        height: ukuran,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFFF8C7D8),
          border: Border.all(color: const Color(0xFFF08FB0), width: 3),
        ),
        child: Icon(Icons.face_3_rounded,
            size: ukuran * 0.6, color: const Color(0xFF5B3A29)),
      ),
    );

    final Widget gambar = fotoUrl == null
        ? gambarAsset
        : Container(
            width: ukuran,
            height: ukuran,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFF08FB0), width: 3),
            ),
            child: ClipOval(
              child: Image.network(
                fotoUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) => gambarAsset,
              ),
            ),
          );

    return SizedBox(
      width: ukuran,
      height: ukuran,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          gambar,
          if (lencana != null)
            Positioned(
              right: ukuran * 0.06,
              bottom: ukuran * 0.06,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(AppLanguage.teks(
                      'Fitur ganti foto profil segera hadir',
                      'Changing the profile photo is coming soon',
                    )),
                  ),
                ),
                child: Container(
                  width: ukuran * 0.3,
                  height: ukuran * 0.3,
                  decoration: const BoxDecoration(
                      color: _ungu, shape: BoxShape.circle),
                  child:
                      Icon(lencana, color: Colors.white, size: ukuran * 0.17),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PillKelas extends StatelessWidget {
  final String teks;

  const _PillKelas({required this.teks});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE6A8),
        borderRadius: BorderRadius.circular(20),
        boxShadow: _bayangan,
      ),
      child: Text(teks,
          style: judulFont(12, color: const Color(0xFFF59A23))),
    );
  }
}

/// Kartu kuning dengan ikon, judul, dan keterangan.
class _KartuMenu extends StatelessWidget {
  final Widget ikon;
  final String judul;
  final String isi;
  final VoidCallback? onTap;
  final double besarJudul;

  const _KartuMenu({
    required this.ikon,
    required this.judul,
    required this.isi,
    this.onTap,
    this.besarJudul = 15,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _kuning,
      borderRadius: BorderRadius.circular(20),
      elevation: 3,
      shadowColor: Colors.black45,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              ikon,
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(judul, style: judulFont(besarJudul)),
                    const SizedBox(height: 2),
                    Text(isi,
                        style:
                            bodyFont(10.5, color: const Color(0xFF3A3A3A))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TombolPil extends StatelessWidget {
  final String teks;
  final Color warna;
  final VoidCallback onTap;
  final double lebar;

  const _TombolPil({
    required this.teks,
    required this.warna,
    required this.onTap,
    this.lebar = 190,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: warna,
      borderRadius: BorderRadius.circular(30),
      elevation: 3,
      shadowColor: Colors.black45,
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: onTap,
        child: SizedBox(
          width: lebar,
          height: 46,
          child: Center(
              child: Text(teks, style: judulFont(19, color: Colors.white))),
        ),
      ),
    );
  }
}

/// Kotak ungu muda dengan label di atasnya.
class _BlokUngu extends StatelessWidget {
  final String label;
  final Widget child;
  final double minTinggi;

  const _BlokUngu({
    required this.label,
    required this.child,
    this.minTinggi = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: minTinggi),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: BoxDecoration(
        color: _lavender,
        borderRadius: BorderRadius.circular(16),
        boxShadow: _bayangan,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: judulFont(13)),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }
}

/// Kotak krem membulat (untuk isi dropdown, switch, versi, deskripsi).
class _PilKrem extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double radius;

  const _PilKrem({
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    this.radius = 22,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: _kuning,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: _bayangan,
      ),
      child: child,
    );
  }
}

// ---------------------------------------------------------------------------
// Layar: Profil
// ---------------------------------------------------------------------------
class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  String _nama = '';
  int? _kelasSiswa;
  String? _foto;
  int _levelSelesai = 0;
  int _totalSkor = 0;
  int _hariBeruntun = 0;
  String? _galat;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final data = await ProfilApi.getProfile();
    if (!mounted) return;
    if (data['status'] != 'success') {
      setState(() => _galat = (data['message'] ?? 'Gagal memuat profil').toString());
      return;
    }
    final u = (data['user'] ?? {}) as Map;
    final st = (data['statistik'] ?? {}) as Map;
    setState(() {
      _galat = null;
      _nama = (u['nama'] ?? '').toString();
      _kelasSiswa = int.tryParse('${u['kelas']}');
      _foto = _fotoDari(data);
      _levelSelesai = int.tryParse('${st['level_selesai']}') ?? 0;
      _totalSkor = int.tryParse('${st['total_skor']}') ?? 0;
      _hariBeruntun = int.tryParse('${st['hari_beruntun']}') ?? 0;
    });
  }

  /// Buka layar lain, lalu muat ulang profil (data mungkin berubah).
  Future<void> _bukaLalu(Widget halaman) async {
    await Navigator.push(
        context, MaterialPageRoute(builder: (_) => halaman));
    if (mounted) _muat();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const NavBawah(aktif: 3),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 20),
          children: [
            _Kepala(tengah: _Avatar(ukuran: 118, fotoUrl: _foto)),
            const SizedBox(height: 6),
            Center(child: Text(_nama, style: judulFont(22))),
            const SizedBox(height: 6),
            Center(
                child: _PillKelas(
                    teks: _kelasSiswa == null
                        ? AppLanguage.teks('siswa', 'student')
                        : AppLanguage.teks('siswa kelas $_kelasSiswa', 'grade $_kelasSiswa student'))),
            if (_galat != null) ...[
              const SizedBox(height: 10),
              Center(
                child: Text(_galat!,
                    textAlign: TextAlign.center,
                    style: bodyFont(11, color: const Color(0xFFD32F2F))),
              ),
            ],
            const SizedBox(height: 18),
            GestureDetector(
              onTap: () => _buka(context, const ProgressPage()),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFE6F7),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: _bayangan,
                ),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: Center(
                          child: _Statistik(
                            ikon: Icons.star_rounded,
                            warna: const Color(0xFFFFC21F),
                            angka: '$_levelSelesai',
                            label: AppLanguage.teks('level selesai', 'levels completed'),
                          ),
                        ),
                      ),
                      Container(width: 1.5, color: const Color(0xFF9B7FD1)),
                      Expanded(
                        child: Center(
                          child: _Statistik(
                            ikon: Icons.emoji_events_rounded,
                            warna: const Color(0xFFF2B01E),
                            asset: 'assets/trophy.png',
                            angka: '$_totalSkor',
                            label: AppLanguage.teks('total skor', 'total score'),
                          ),
                        ),
                      ),
                      Container(width: 1.5, color: const Color(0xFF9B7FD1)),
                      Expanded(
                        child: Center(
                          child: _Statistik(
                            ikon: Icons.local_fire_department_rounded,
                            warna: const Color(0xFFF2672E),
                            asset: 'assets/api.png',
                            label: AppLanguage.teks('$_hariBeruntun hari berturut turut', '$_hariBeruntun-day streak'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _KartuMenu(
              ikon: _IkonBulat(
                ikon: Icons.person_rounded,
                warna: Colors.white,
                latar: const Color(0xFFD1639A),
                ukuran: 46,
                asset: 'assets/icon_edit_profil.png',
              ),
              judul: AppLanguage.teks('Edit profil', 'Edit profile'),
              isi: AppLanguage.teks('Ubah data diri kamu', 'Update your personal details'),
              onTap: () => _bukaLalu(const LengkapiDataPage()),
            ),
            const SizedBox(height: 14),
            _KartuMenu(
              ikon: _IkonBulat(
                ikon: Icons.settings_rounded,
                warna: Colors.white,
                latar: const Color(0xFF5CC9B5),
                ukuran: 46,
                asset: 'assets/icon_pengaturan.png',
              ),
              judul: AppLanguage.teks('Pengaturan', 'Settings'),
              isi: AppLanguage.teks('Atur preferensi aplikasi', 'Manage app preferences'),
              onTap: () => _bukaLalu(const PengaturanPage()),
            ),
            const SizedBox(height: 14),
            _KartuMenu(
              ikon: const _IkonInfo(ukuran: 46),
              judul: AppLanguage.teks('Tentang Mathventure', 'About Mathventure'),
              isi: 'Versi 1.0.0',
              onTap: () => _buka(context, const TentangPage()),
            ),
          ],
        ),
      ),
    );
  }
}

class _Statistik extends StatelessWidget {
  final IconData ikon;
  final Color warna;
  final String? angka;
  final String label;
  final String? asset;

  const _Statistik({
    required this.ikon,
    required this.warna,
    this.angka,
    required this.label,
    this.asset,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _GambarIkon(
            path: asset,
            ukuran: 28,
            fallback: Icon(ikon, color: warna, size: 26),
          ),
          if (angka != null) Text(angka!, style: judulFont(18)),
          Text(
            label,
            textAlign: TextAlign.center,
            style: judulFont(9, color: const Color(0xFF6A2FB5)),
          ),
        ],
      ),
    );
  }
}

/// Menu bawah: Home, Materi, Petunjuk, Profil.
/// [aktif]: 0 = Home, 1 = Materi, 2 = Petunjuk, 3 = Profil.
class NavBawah extends StatelessWidget {
  final int aktif;

  const NavBawah({super.key, required this.aktif});

  void _pilih(BuildContext context, int indeks) {
    if (indeks == aktif) return;
    final nav = Navigator.of(context);
    if (indeks == 0) {
      // Home adalah halaman paling dasar, jadi cukup kembali ke sana.
      nav.popUntil((rute) => rute.isFirst);
      return;
    }
    final rute = switch (indeks) {
      1 => AppRoutes.materi,
      2 => AppRoutes.petunjuk,
      _ => AppRoutes.profil,
    };
    if (aktif == 0) {
      nav.pushNamed(rute);
    } else {
      nav.pushReplacementNamed(rute);
    }
  }

  Widget _item(BuildContext context, int indeks, IconData ikon, String label,
      Color warna) {
    final menyala = indeks == aktif;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _pilih(context, indeks),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: menyala ? const Color(0xFFFFE6A8) : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ikon, color: warna, size: 28),
            Text(label, style: judulFont(10, color: warna)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _item(context, 0, Icons.home_rounded, 'Home',
                const Color(0xFF8B63E6)),
            _item(
              context, 1, Icons.menu_book_rounded,
              AppLanguage.teks('Materi', 'Materials'),
              const Color(0xFFF2B01E),
            ),
            _item(
              context, 2, Icons.lightbulb_rounded,
              AppLanguage.teks('Petunjuk', 'Guide'),
              const Color(0xFFEE6FA0),
            ),
            _item(
              context, 3, Icons.person_rounded,
              AppLanguage.teks('Profil', 'Profile'),
              const Color(0xFF5DADF0),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Layar: Lengkapi Data Yuk!
// ---------------------------------------------------------------------------
class LengkapiDataPage extends StatefulWidget {
  const LengkapiDataPage({super.key});

  @override
  State<LengkapiDataPage> createState() => _LengkapiDataPageState();
}

class _LengkapiDataPageState extends State<LengkapiDataPage> {
  String? _foto;

  @override
  void initState() {
    super.initState();
    _muatFoto();
  }

  Future<void> _muatFoto() async {
    final data = await ProfilApi.getProfile();
    if (!mounted) return;
    if (data['status'] == 'success') setState(() => _foto = _fotoDari(data));
  }

  /// Buka form Data Anak. Kalau berhasil disimpan, langsung kembali ke Profil.
  Future<void> _bukaDataAnak() async {
    final hasil = await Navigator.push<bool>(
        context, MaterialPageRoute(builder: (_) => const DataAnakPage()));
    if (!mounted) return;
    if (hasil == true) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 16),
                children: [
                  _Kepala(
                    tengah: _Avatar(
                        ukuran: 104,
                        lencana: Icons.edit_rounded,
                        fotoUrl: _foto),
                  ),
                  const SizedBox(height: 4),
                  Center(
                      child:
                          Text('Lengkapi Data Yuk !', style: judulFont(20))),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 20),
                    decoration: BoxDecoration(
                      color: _kuning,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: _bayangan,
                    ),
                    child: Text(
                      'Isi data kamu dan orang tua/ wali agar pengalaman belajar di Mathventure lebih lengkap',
                      textAlign: TextAlign.center,
                      style: judulFont(14, color: const Color(0xFF4A3B33)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Material(
                    color: _pinkKartu,
                    borderRadius: BorderRadius.circular(20),
                    elevation: 3,
                    shadowColor: Colors.black45,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: _bukaDataAnak,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            _Avatar(ukuran: 72, fotoUrl: _foto),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Data Anak', style: judulFont(17)),
                                  const SizedBox(height: 2),
                                  Text('Isi data diri kamu sebagai siswa.',
                                      style: bodyFont(10.5,
                                          color: const Color(0xFF5A4A4A))),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 28),
              child: _TombolPil(
                teks: 'Edit',
                warna: _pinkTombol,
                onTap: _bukaDataAnak,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Layar: Data Anak (form)
// ---------------------------------------------------------------------------
class DataAnakPage extends StatefulWidget {
  const DataAnakPage({super.key});

  @override
  State<DataAnakPage> createState() => _DataAnakPageState();
}

class _DataAnakPageState extends State<DataAnakPage> {
  final _nama = TextEditingController();
  final _kelas = TextEditingController();
  String _namaTampil = '';
  String? _foto;
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  @override
  void dispose() {
    _nama.dispose();
    _kelas.dispose();
    super.dispose();
  }

  void _info(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _muat() async {
    final data = await ProfilApi.getProfile();
    if (!mounted) return;
    if (data['status'] != 'success') {
      _info((data['message'] ?? 'Gagal memuat data').toString());
      return;
    }
    final u = (data['user'] ?? {}) as Map;
    setState(() {
      _namaTampil = (u['nama'] ?? '').toString();
      _nama.text = _namaTampil;
      _kelas.text = u['kelas'] == null ? '' : '${u['kelas']}';
      _foto = _fotoDari(data);
    });
  }

  Future<void> _simpan() async {
    final nama = _nama.text.trim();
    final kelas = int.tryParse(_kelas.text.trim());
    if (nama.isEmpty) {
      _info('Nama tidak boleh kosong');
      return;
    }
    if (kelas == null || kelas < 1 || kelas > 6) {
      _info('Kelas harus angka 1 sampai 6');
      return;
    }
    setState(() => _menyimpan = true);
    final data = await ProfilApi.updateProfile(nama: nama, kelas: kelas);
    if (!mounted) return;
    setState(() => _menyimpan = false);
    if (data['status'] == 'success') {
      _info('Data tersimpan');
      Navigator.pop(context, true);
    } else {
      _info((data['message'] ?? AppLanguage.teks('Gagal menyimpan', 'Failed to save')).toString());
    }
  }

  Widget _isian(TextEditingController controller) {
    return TextField(
      controller: controller,
      style: bodyFont(13, color: AppColors.ink),
      decoration: const InputDecoration(
        border: InputBorder.none,
        isDense: true,
        contentPadding: EdgeInsets.only(top: 6),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 16),
                children: [
                  _Kepala(
                    logo: true,
                    tinggi: 124,
                    tengah: _Avatar(
                        ukuran: 108,
                        lencana: Icons.photo_camera_rounded,
                        fotoUrl: _foto),
                  ),
                  const SizedBox(height: 4),
                  Center(child: Text(_namaTampil, style: judulFont(20))),
                  const SizedBox(height: 6),
                  Center(
                      child: _PillKelas(
                          teks: _kelas.text.trim().isEmpty
                              ? 'Siswa'
                              : 'Siswa kelas ${_kelas.text.trim()}')),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _kuning,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: _bayangan,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const _IkonBulat(
                              ikon: Icons.person_outline_rounded,
                              warna: _ungu,
                              latar: _lavender,
                              ukuran: 36,
                            ),
                            const SizedBox(width: 10),
                            Text('Informasi Anak', style: judulFont(15)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _BlokUngu(
                          label: 'Nama Lengkap:',
                          minTinggi: 74,
                          child: _isian(_nama),
                        ),
                        const SizedBox(height: 14),
                        _BlokUngu(
                          label: 'Kelas:',
                          minTinggi: 74,
                          child: _isian(_kelas),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 28),
              child: _TombolPil(
                teks: _menyimpan ? AppLanguage.teks('Menyimpan...', 'Saving...') : AppLanguage.teks('Simpan', 'Save'),
                warna: _biru,
                onTap: _menyimpan ? () {} : _simpan,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Layar: Pengaturan
// ---------------------------------------------------------------------------
class PengaturanPage extends StatefulWidget {
  const PengaturanPage({super.key});

  @override
  State<PengaturanPage> createState() => _PengaturanPageState();
}

class _PengaturanPageState extends State<PengaturanPage> {
  String _bahasa = 'Bahasa Indonesia';
  bool _suara = true;
  bool _musik = AudioService.instance.aktif;
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  void _info(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _muat() async {
    final data = await ProfilApi.getSettings();
    if (!mounted) return;
    if (data['status'] != 'success') {
      _info((data['message'] ?? AppLanguage.teks('Gagal memuat pengaturan', 'Failed to load settings')).toString());
      return;
    }
    final p = (data['pengaturan'] ?? {}) as Map;
    setState(() {
      _bahasa = p['bahasa'] == 'en' ? 'English' : 'Bahasa Indonesia';
      AppLanguage.ubah(p['bahasa'] == 'en' ? 'en' : 'id');
      _suara = p['suara'] == true || p['suara'] == 1;
      _musik = p['musik'] == true || p['musik'] == 1;
    });
  }

  /// Tombol Musik: musik langsung berhenti/menyala, status disimpan ke backend.
  Future<void> _ubahMusik(bool aktif) async {
    final ok = await AudioService.instance.setMusik(aktif);
    if (!mounted || ok) return;
    _info(AppLanguage.teks('Gagal menyimpan pengaturan musik',
        'Failed to save music setting'));
  }

  Future<void> _simpan() async {
    setState(() => _menyimpan = true);
    final data = await ProfilApi.saveSettings(
      bahasa: _bahasa == 'English' ? 'en' : 'id',
      suara: _suara,
      musik: _musik,
    );
    if (!mounted) return;
    setState(() => _menyimpan = false);
    if (data['status'] == 'success') {
      AppLanguage.ubah(_bahasa == 'English' ? 'en' : 'id');
      _info(AppLanguage.teks('Pengaturan disimpan', 'Settings saved'));
      Navigator.pop(context, true);
    } else {
      _info((data['message'] ?? AppLanguage.teks('Gagal menyimpan', 'Failed to save')).toString());
    }
  }

  Widget _pilSwitch(String teks, bool nilai, ValueChanged<bool> ubah) {
    return _PilKrem(
      padding: const EdgeInsets.fromLTRB(16, 2, 8, 2),
      child: Row(
        children: [
          Expanded(child: Text(teks, style: judulFont(12))),
          Switch(value: nilai, onChanged: ubah, activeTrackColor: _ungu),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 16),
                children: [
                  const _BarAtas(),
                  const SizedBox(height: 8),
                  Center(child: Text(AppLanguage.teks('Pengaturan', 'Settings'), style: judulFont(28))),
                  const SizedBox(height: 30),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _kuning,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: _bayangan,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const _IkonBulat(
                              ikon: Icons.tune_rounded,
                              warna: Colors.white,
                              latar: Color(0xFFF6B8E6),
                              ukuran: 36,
                            ),
                            const SizedBox(width: 10),
                            Text(AppLanguage.teks('Preferensi Aplikasi', 'App Preferences'),
                                style: judulFont(15)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _BlokUngu(
                          label: AppLanguage.teks('Bahasa', 'Language'),
                          child: _PilKrem(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 14),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _bahasa,
                                isExpanded: true,
                                dropdownColor: _kuning,
                                borderRadius: BorderRadius.circular(16),
                                icon: const Icon(
                                    Icons.arrow_drop_down_rounded,
                                    color: _ungu),
                                style: bodyFont(13),
                                items: ['Bahasa Indonesia', 'English']
                                    .map((b) => DropdownMenuItem<String>(
                                        value: b, child: Text(b)))
                                    .toList(),
                                onChanged: (v) =>
                                    setState(() => _bahasa = v ?? _bahasa),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _BlokUngu(
                          label: 'Sound',
                          child: Column(
                            children: [
                              _pilSwitch(AppLanguage.teks('Suara', 'Sound Effects'), _suara,
                                  (v) => setState(() => _suara = v)),
                              const SizedBox(height: 10),
                              _pilSwitch(AppLanguage.teks('Musik', 'Background Music'), _musik,
                                  (v) {
                                setState(() => _musik = v);
                                _ubahMusik(v);
                              }),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 28),
              child: _TombolPil(
                teks: _menyimpan ? AppLanguage.teks('Menyimpan...', 'Saving...') : AppLanguage.teks('Simpan', 'Save'),
                warna: _biru,
                onTap: _menyimpan ? () {} : _simpan,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Layar: Tentang Mathventure
// ---------------------------------------------------------------------------
class TentangPage extends StatefulWidget {
  const TentangPage({super.key});

  @override
  State<TentangPage> createState() => _TentangPageState();
}

class _TentangPageState extends State<TentangPage> {
  // Teks bawaan, dipakai sampai data dari server datang (atau kalau gagal).
  String _versi = '1.0.0';
  String _deskripsi =
      'Mathventure adalah aplikasi belajar matematika yang seru untuk siswa SD, dengan materi, kuis, dan permainan yang bikin anak semangat belajar.';

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final data = await ProfilApi.getAbout();
    if (!mounted || data['status'] != 'success') return;
    setState(() {
      _versi = (data['versi'] ?? _versi).toString();
      _deskripsi = (data['deskripsi'] ?? _deskripsi).toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
          children: [
            const _BarAtas(),
            const SizedBox(height: 8),
            Center(child: Text('Tentang Mathventure', style: judulFont(26))),
            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                children: [
                  const _IkonInfo(ukuran: 40),
                  const SizedBox(width: 10),
                  Text('Informasi Aplikasi', style: judulFont(15)),
                ],
              ),
            ),
            const SizedBox(height: 10),
            _BlokUngu(
              label: 'Versi Aplikasi',
              child: _PilKrem(
                child: Text(_versi, style: bodyFont(13)),
              ),
            ),
            const SizedBox(height: 14),
            _BlokUngu(
              label: 'Deskripsi',
              child: _PilKrem(
                radius: 18,
                padding: const EdgeInsets.all(16),
                child: Text(_deskripsi, style: bodyFont(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Layar: Petunjuk
// ---------------------------------------------------------------------------
class PetunjukPage extends StatelessWidget {
  const PetunjukPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
          children: [
            const _BarAtas(),
            const SizedBox(height: 4),
            Center(child: Text('Petunjuk', style: judulFont(24))),
            const SizedBox(height: 44),
            _KartuMenu(
              ikon: _IkonBulat(
                ikon: Icons.explore_rounded,
                warna: Colors.white,
                latar: const Color(0xFF1AA7E0),
                ukuran: 48,
                asset: 'assets/icon_navigasi.png',
              ),
              judul: 'Panduan Navigasi',
              isi: 'Kenali menu dan cara memakai aplikasi',
              onTap: () => _buka(context, const PanduanNavigasiPage()),
            ),
            const SizedBox(height: 18),
            _KartuMenu(
              ikon: _IkonBulat(
                ikon: Icons.people_alt_rounded,
                warna: const Color(0xFF3AA0D8),
                latar: const Color(0xFFB5EEDD),
                ukuran: 48,
                asset: 'assets/icon_orang_tua.png',
              ),
              judul: 'Panduan Untuk Orang Tua',
              isi: 'Tips mendampingi anak belajar',
              onTap: () => _buka(context, const PanduanOrangTuaPage()),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Layar: Panduan Navigasi
// ---------------------------------------------------------------------------
class PanduanNavigasiPage extends StatelessWidget {
  const PanduanNavigasiPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
          children: [
            const _BarAtas(),
            const SizedBox(height: 4),
            Center(child: Text('Panduan Navigasi', style: judulFont(20))),
            const SizedBox(height: 22),
            _KartuMenu(
              ikon: _IkonBulat(
                ikon: Icons.home_rounded,
                warna: Colors.white,
                latar: const Color(0xFFF2B01E),
                ukuran: 48,
                asset: 'assets/icon_home.png',
              ),
              judul: 'Home',
              besarJudul: 20,
              isi: 'Halaman utama untuk memulai belajar',
            ),
            const SizedBox(height: 14),
            _KartuMenu(
              ikon: _IkonBulat(
                ikon: Icons.menu_book_rounded,
                warna: Colors.white,
                latar: const Color(0xFFEE6B7B),
                ukuran: 48,
                asset: 'assets/icon_materi.png',
              ),
              judul: 'Materi',
              besarJudul: 20,
              isi: 'Belajar materi matematika dengan mudah',
            ),
            const SizedBox(height: 14),
            _KartuMenu(
              ikon: _IkonBulat(
                ikon: Icons.quiz_rounded,
                warna: Colors.white,
                latar: const Color(0xFFF4693A),
                ukuran: 48,
                asset: 'assets/icon_quiz.png',
              ),
              judul: 'Quiz',
              besarJudul: 20,
              isi: 'Uji kemampuan lewat kuis dan game',
            ),
            const SizedBox(height: 14),
            _KartuMenu(
              ikon: _IkonBulat(
                ikon: Icons.person_rounded,
                warna: Colors.white,
                latar: const Color(0xFFD1639A),
                ukuran: 48,
                asset: 'assets/icon_profil_kecil.png',
              ),
              judul: 'Profil',
              besarJudul: 20,
              isi: 'Lihat data, skor, dan pengaturan',
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Layar: Panduan Orang Tua
// ---------------------------------------------------------------------------
class PanduanOrangTuaPage extends StatelessWidget {
  const PanduanOrangTuaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
          children: [
            const _BarAtas(),
            const SizedBox(height: 4),
            Center(child: Text('Panduan Orang Tua', style: judulFont(20))),
            const SizedBox(height: 22),
            _KartuMenu(
              ikon: _IkonBulat(
                ikon: Icons.edit_rounded,
                warna: Colors.white,
                latar: const Color(0xFF7CC4B0),
                ukuran: 48,
                asset: 'assets/icon_lengkapi.png',
              ),
              judul: 'Lengkapi Data',
              isi: 'Isi data anak dan orang tua di profil',
            ),
            const SizedBox(height: 14),
            _KartuMenu(
              ikon: _IkonBulat(
                ikon: Icons.favorite_rounded,
                warna: Colors.white,
                latar: const Color(0xFFE5334F),
                ukuran: 48,
                asset: 'assets/icon_dampingi.png',
              ),
              judul: 'Dampingi Anak',
              isi: 'Temani anak saat belajar dan bermain',
            ),
            const SizedBox(height: 14),
            _KartuMenu(
              ikon: _IkonBulat(
                ikon: Icons.lightbulb_rounded,
                warna: const Color(0xFFF2B01E),
                latar: const Color(0xFFF8C6DE),
                ukuran: 48,
                asset: 'assets/icon_pantau.png',
              ),
              judul: 'Pantau Perkembangan',
              isi: 'Lihat level, skor, dan hari beruntun',
            ),
            const SizedBox(height: 14),
            _KartuMenu(
              ikon: _IkonBulat(
                ikon: Icons.access_time_rounded,
                warna: const Color(0xFF3AA0D8),
                latar: const Color(0xFFE0F3FF),
                ukuran: 48,
                asset: 'assets/icon_waktu.png',
              ),
              judul: 'Mengatur Waktu Belajar',
              isi: 'Biasakan belajar sedikit tiap hari',
            ),
          ],
        ),
      ),
    );
  }
}

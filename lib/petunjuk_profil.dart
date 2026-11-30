import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'api_service.dart';
import 'main.dart';

const Color _cardYellow = Color(0xFFFEF4CD);
const Color _purple = Color(0xFF8A6FE8);
const Color _ink = Color(0xFF4A3B33);

class _RoundBackButton extends StatelessWidget {
  const _RoundBackButton();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(14),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: _purple, size: 19),
        onPressed: () => Navigator.pop(context),
      ),
    );
  }
}

class _LogoBadge extends StatelessWidget {
  const _LogoBadge();

  @override
  Widget build(BuildContext context) {
    const size = 82.0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFEDEBE8),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFB9A3F8), width: 6.5),
      ),
      padding: const EdgeInsets.all(4),
      child: ClipOval(child: Image.asset('images/logo.png', fit: BoxFit.contain)),
    );
  }
}

class _PageFrame extends StatelessWidget {
  final String? title;
  final List<Widget> children;
  final bool showLogo;
  final Widget? bottom;

  const _PageFrame({
    this.title,
    required this.children,
    this.showLogo = true,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.cream,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 12, 22, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const _RoundBackButton(),
                      if (showLogo) const _LogoBadge() else const SizedBox(width: 44),
                    ],
                  ),
                ),
                if (title != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 10, bottom: 20),
                    child: Text(
                      title!,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.fredoka(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: _ink,
                      ),
                    ),
                  ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 26),
                    children: children,
                  ),
                ),
                if (bottom != null) ?bottom,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final Widget? icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final double titleSize;
  final double verticalPadding;
  final double bottomMargin;

  const _MenuCard({
    this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.titleSize = 20,
    this.verticalPadding = 20,
    this.bottomMargin = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottomMargin),
      child: Container(
        decoration: BoxDecoration(
          color: _cardYellow,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withAlpha(190), width: 1.4),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(38),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: verticalPadding),
              child: Row(
                children: [
                  SizedBox(
                    width: 64,
                    height: 64,
                    child: icon != null ? Center(child: icon) : const SizedBox.shrink(),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: GoogleFonts.fredoka(
                            fontSize: titleSize,
                            fontWeight: FontWeight.w700,
                            color: _ink,
                            height: 1.15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: GoogleFonts.fredoka(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: Colors.black87,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget _asset(String name, {double size = 62}) {
  return Image.asset('images/icons/$name', width: size, height: size, fit: BoxFit.contain);
}

// ==========================================
// 1. PETUNJUK (Gambar 1)
// ==========================================
class PetunjukScreen extends StatelessWidget {
  final String userName;
  final String userKelas;
  final String userSekolah;

  const PetunjukScreen({
    super.key,
    required this.userName,
    this.userKelas = '3 SD',
    this.userSekolah = '',
  });

  @override
  Widget build(BuildContext context) {
    return _PageFrame(
      title: 'Petunjuk',
      children: [
        const SizedBox(height: 46),
        _MenuCard(
          icon: _asset('IconKompas.png', size: 64),
          title: 'Panduan Navigasi',
          subtitle: 'Kenali menu dan cara\nmemakai aplikasi',
          verticalPadding: 24,
          bottomMargin: 20,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PanduanNavigasiScreen(
                userName: userName,
                userKelas: userKelas,
                userSekolah: userSekolah,
              ),
            ),
          ),
        ),
        _MenuCard(
          icon: _asset('IconOrtu.png', size: 64),
          title: 'Panduan Untuk Orang\nTua',
          subtitle: 'Tips mendampingi anak\nbelajar',
          verticalPadding: 24,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PanduanOrangTuaScreen(
                userName: userName,
                userKelas: userKelas,
                userSekolah: userSekolah,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ==========================================
// 2. PANDUAN ORANG TUA (Gambar 2)
// ==========================================
class PanduanOrangTuaScreen extends StatelessWidget {
  final String userName;
  final String userKelas;
  final String userSekolah;

  const PanduanOrangTuaScreen({
    super.key,
    required this.userName,
    this.userKelas = '3 SD',
    this.userSekolah = '',
  });

  @override
  Widget build(BuildContext context) {
    return _PageFrame(
      title: 'Panduan Orang Tua',
      children: [
        _MenuCard(
          icon: _asset('IconPensil.png', size: 62),
          title: 'Lengkapi Data',
          subtitle: 'Isi data anak dan orang tua di\nprofil',
          titleSize: 20,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => LengkapiDataScreen(
                userName: userName,
                userKelas: userKelas,
                userSekolah: userSekolah,
              ),
            ),
          ),
        ),
        _MenuCard(
          icon: _asset('IconHati.png', size: 62),
          title: 'Dampingi Anak',
          subtitle: 'Temani anak saat belajar dan\nbermain',
          titleSize: 20,
        ),
        _MenuCard(
          icon: _asset('IconLampuPuzzle.png', size: 62),
          title: 'Pantau Perkembangan',
          subtitle: 'Lihat level, skor,dan hari\nberuntun',
          titleSize: 19.5,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProfilScreen(
                userName: userName,
                userKelas: userKelas,
                userSekolah: userSekolah,
              ),
            ),
          ),
        ),
        _MenuCard(
          icon: null,
          title: 'Mengatur Waktu Belajar',
          subtitle: 'Biasakan belajar sedikit tiap\nhari',
          titleSize: 18.5,
        ),
      ],
    );
  }
}

// ==========================================
// 3. PANDUAN NAVIGASI (Gambar 3)
// ==========================================
class PanduanNavigasiScreen extends StatelessWidget {
  final String userName;
  final String userKelas;
  final String userSekolah;

  const PanduanNavigasiScreen({
    super.key,
    this.userName = 'Lala',
    this.userKelas = '3 SD',
    this.userSekolah = '',
  });

  @override
  Widget build(BuildContext context) {
    return _PageFrame(
      title: 'Panduan Navigasi',
      children: [
        _MenuCard(
          icon: _asset('IconNavHome.png', size: 60),
          title: 'Home',
          subtitle: 'Halaman utama untuk memulai\nbelajar',
          titleSize: 23,
          onTap: () => Navigator.popUntil(context, (r) => r.isFirst),
        ),
        _MenuCard(
          icon: _asset('IconNavMateri.png', size: 60),
          title: 'Materi',
          subtitle: 'Belajar materi matematika\ndengan mudah',
          titleSize: 23,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => MateriScreen(userName: userName)),
          ),
        ),
        _MenuCard(
          icon: _asset('IconNavQuiz.png', size: 60),
          title: 'Quiz',
          subtitle: 'Uji kemampuan lewat kuis dan\ngame',
          titleSize: 23,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => QuizGameMenuScreen(userName: userName)),
          ),
        ),
        _MenuCard(
          icon: _asset('IconNavProfil.png', size: 60),
          title: 'Profil',
          subtitle: 'Lihat data, skor,dan\npengaturan',
          titleSize: 23,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProfilScreen(
                userName: userName,
                userKelas: userKelas,
                userSekolah: userSekolah,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ==========================================
// SHARED PROFIL WIDGETS
// ==========================================
class _ProfilAvatar extends StatelessWidget {
  final double size;
  final IconData? badgeIcon;
  final Color badgeColor;
  final VoidCallback? onBadgeTap;

  const _ProfilAvatar({
    this.size = 152,
    this.badgeIcon,
    this.badgeColor = const Color(0xFF8368F0),
    this.onBadgeTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Image.asset('images/icons/AvatarSiswa.png', fit: BoxFit.contain),
          ),
          if (badgeIcon != null)
            Positioned(
              right: 2,
              bottom: 2,
              child: GestureDetector(
                onTap: onBadgeTap,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: badgeColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(35),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(badgeIcon, color: Colors.white, size: 25),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _KelasPill extends StatelessWidget {
  final String text;

  const _KelasPill({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 210,
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEDB0),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withAlpha(200), width: 1.4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(35),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Text(
          text,
          style: GoogleFonts.fredoka(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: const Color(0xFFFF8811),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 4. PROFIL (Gambar 4)
// ==========================================
class ProfilScreen extends StatefulWidget {
  final String userName;
  final String userKelas;
  final String userSekolah;

  const ProfilScreen({
    super.key,
    required this.userName,
    this.userKelas = '2',
    this.userSekolah = '',
  });

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  late String _nama = widget.userName.isEmpty ? 'Lala' : widget.userName;
  late String _kelas = widget.userKelas;
  int _levelSelesai = 5;
  final int _totalSkor = 95;
  final int _streakDays = 4;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final materi = await ApiService.fetchMateri();
      if (mounted && materi.isNotEmpty) {
        setState(() => _levelSelesai = materi.length);
      }
    } catch (_) {
      // Gunakan default bila server offline
    }
  }

  String get _kelasLabel {
    final angka = RegExp(r'd+').firstMatch(_kelas)?.group(0);
    return 'siswa kelas  ${angka ?? _kelas}';
  }

  Future<void> _openEdit() async {
    final result = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfilScreen(nama: _nama, kelas: _kelas),
      ),
    );
    if (result != null && mounted) {
      setState(() {
        _nama = result['nama'] ?? _nama;
        _kelas = result['kelas'] ?? _kelas;
      });
    }
  }

  void _openSettings() {
    final ctrl = TextEditingController(text: ApiService.baseUrl);
    String status = '';
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setModal) => AlertDialog(
          backgroundColor: AppPalette.cream,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Pengaturan Server',
              style: GoogleFonts.fredoka(fontWeight: FontWeight.w700, color: _ink)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Emulator: http://10.0.2.2:4000\nKomputer/Web: http://localhost:4000\nHP Fisik: http://IP-KOMPUTER:4000',
                style: GoogleFonts.fredoka(fontSize: 12.5, color: AppPalette.textMuted),
              ),
              const SizedBox(height: 10),
              TextField(controller: ctrl),
              if (status.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(status, style: GoogleFonts.fredoka(fontSize: 13)),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                ApiService.setCustomBaseUrl(ctrl.text.trim());
                setModal(() => status = 'Mengecek koneksi...');
                try {
                  final res = await ApiService.checkServer();
                  setModal(() => status = 'Terhubung: ${res['message'] ?? 'OK'}');
                } catch (e) {
                  setModal(() => status = 'Koneksi gagal: $e');
                }
              },
              child: const Text('Tes Koneksi'),
            ),
            TextButton(
              onPressed: () {
                ApiService.setCustomBaseUrl(ctrl.text.trim());
                Navigator.pop(context);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  void _openAbout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppPalette.cream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Tentang MathVenture',
            style: GoogleFonts.fredoka(fontWeight: FontWeight.w700, color: _ink)),
        content: Text(
          'MathVenture adalah aplikasi belajar matematika yang seru untuk siswa SD.\n\nVersi 1.0.0',
          style: GoogleFonts.fredoka(fontSize: 15, color: _ink, height: 1.4),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _PageFrame(
      title: null,
      showLogo: false,
      bottom: _ProfilBottomNav(
        userName: _nama,
        userKelas: _kelas,
        userSekolah: widget.userSekolah,
      ),
      children: [
        Center(child: _ProfilAvatar(size: 148)),
        const SizedBox(height: 6),
        Center(
          child: Text(
            _nama,
            style: GoogleFonts.fredoka(
              fontSize: 25,
              fontWeight: FontWeight.w700,
              color: _ink,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Center(child: _KelasPill(text: _kelasLabel)),
        const SizedBox(height: 16),
        Container(
          height: 98,
          decoration: BoxDecoration(
            color: const Color(0xFFF0E8FA),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withAlpha(210), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(35),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.star_rounded, color: Color(0xFFFFC107), size: 30),
                    const SizedBox(height: 1),
                    Text(
                      '$_levelSelesai',
                      style: GoogleFonts.fredoka(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF4E2A14),
                        height: 1.1,
                      ),
                    ),
                    Text(
                      'level selesai',
                      style: GoogleFonts.fredoka(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF7B2CBF),
                      ),
                    ),
                  ],
                ),
              ),
              Container(width: 1, height: double.infinity, color: const Color(0xFF3E2723)),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.emoji_events_rounded, color: Color(0xFFF5A623), size: 27),
                    const SizedBox(height: 2),
                    Text(
                      '$_totalSkor',
                      style: GoogleFonts.fredoka(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF4E2A14),
                        height: 1.1,
                      ),
                    ),
                    Text(
                      'total skor',
                      style: GoogleFonts.fredoka(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF7B2CBF),
                      ),
                    ),
                  ],
                ),
              ),
              Container(width: 1, height: double.infinity, color: const Color(0xFF3E2723)),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.local_fire_department_rounded,
                        color: Color(0xFFFF6D1F), size: 32),
                    const SizedBox(height: 4),
                    Text(
                      '$_streakDays hari berturut\nturut',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.fredoka(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF7B2CBF),
                        height: 1.15,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _MenuCard(
          icon: _asset('IconEditProfil.png', size: 56),
          title: 'Edit profil',
          subtitle: 'Ubah data diri kamu',
          titleSize: 19,
          verticalPadding: 14,
          bottomMargin: 13,
          onTap: _openEdit,
        ),
        _MenuCard(
          icon: _asset('IconPengaturan.png', size: 56),
          title: 'Pengaturan',
          subtitle: 'Atur preferensi aplikasi',
          titleSize: 19,
          verticalPadding: 14,
          bottomMargin: 13,
          onTap: _openSettings,
        ),
        _MenuCard(
          icon: _asset('IconTentang.png', size: 56),
          title: 'Tentang Mathventure',
          subtitle: 'Versi 1.0.0',
          titleSize: 19,
          verticalPadding: 14,
          bottomMargin: 12,
          onTap: _openAbout,
        ),
      ],
    );
  }
}

class _ProfilBottomNav extends StatelessWidget {
  final String userName;
  final String userKelas;
  final String userSekolah;

  const _ProfilBottomNav({
    required this.userName,
    required this.userKelas,
    required this.userSekolah,
  });

  Widget _item(
    BuildContext context,
    String icon,
    String label,
    bool highlightPill,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: highlightPill ? AppPalette.yellow : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Image.asset('images/icons/$icon', width: 26, height: 26),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.fredoka(
              fontSize: 12,
              fontWeight: highlightPill ? FontWeight.w700 : FontWeight.w600,
              color: highlightPill ? AppPalette.accentYellow : AppPalette.textDark,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(14),
            blurRadius: 16,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _item(context, 'Home.png', 'Home', true, () {
            Navigator.popUntil(context, (r) => r.isFirst);
          }),
          _item(
            context,
            'Materi.png',
            'Materi',
            false,
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => MateriScreen(userName: userName)),
            ),
          ),
          _item(
            context,
            'Petunjuk.png',
            'Petunjuk',
            false,
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PetunjukScreen(
                  userName: userName,
                  userKelas: userKelas,
                  userSekolah: userSekolah,
                ),
              ),
            ),
          ),
          _item(context, 'Profil.png', 'Profil', false, () {}),
        ],
      ),
    );
  }
}

// ==========================================
// 5. EDIT PROFIL (Gambar 5)
// ==========================================
class EditProfilScreen extends StatefulWidget {
  final String nama;
  final String kelas;

  const EditProfilScreen({super.key, required this.nama, required this.kelas});

  @override
  State<EditProfilScreen> createState() => _EditProfilScreenState();
}

class _EditProfilScreenState extends State<EditProfilScreen> {
  late final TextEditingController _namaCtrl = TextEditingController(text: widget.nama);
  late final TextEditingController _kelasCtrl = TextEditingController(text: widget.kelas);

  @override
  void initState() {
    super.initState();
    _namaCtrl.addListener(() => setState(() {}));
    _kelasCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _kelasCtrl.dispose();
    super.dispose();
  }

  Widget _field(String label, TextEditingController ctrl) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      decoration: BoxDecoration(
        color: const Color(0xFFDFC4FC),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withAlpha(210), width: 1.4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(35),
            blurRadius: 7,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.fredoka(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: _ink,
            ),
          ),
          TextField(
            controller: ctrl,
            style: GoogleFonts.fredoka(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: _ink,
            ),
            decoration: const InputDecoration(
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.only(top: 6, bottom: 2),
            ),
          ),
        ],
      ),
    );
  }

  void _save() {
    final nama = _namaCtrl.text.trim();
    final kelas = _kelasCtrl.text.trim();
    if (nama.isEmpty || kelas.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama dan kelas wajib diisi.')),
      );
      return;
    }
    Navigator.pop(context, {'nama': nama, 'kelas': kelas});
  }

  @override
  Widget build(BuildContext context) {
    final displayNama = _namaCtrl.text.trim().isEmpty ? widget.nama : _namaCtrl.text.trim();
    final angka = RegExp(r'\d+').firstMatch(_kelasCtrl.text)?.group(0) ?? '3';
    return _PageFrame(
      title: null,
      showLogo: true,
      children: [
        Center(
          child: _ProfilAvatar(
            size: 150,
            badgeIcon: Icons.photo_camera_rounded,
            badgeColor: const Color(0xFF7B66F0),
          ),
        ),
        const SizedBox(height: 6),
        Center(
          child: Text(
            displayNama.isEmpty ? 'Lala' : displayNama,
            style: GoogleFonts.fredoka(
              fontSize: 25,
              fontWeight: FontWeight.w700,
              color: _ink,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Center(child: _KelasPill(text: 'Siswa kelas  $angka')),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          decoration: BoxDecoration(
            color: _cardYellow,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withAlpha(190), width: 1.4),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(38),
                blurRadius: 9,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF3BAF5),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person_outline_rounded,
                      color: Color(0xFF8A56E8),
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Informasi Anak',
                    style: GoogleFonts.fredoka(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: _ink,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _field('Nama Lengkap:', _namaCtrl),
              _field('Kelas:', _kelasCtrl),
            ],
          ),
        ),
        const SizedBox(height: 42),
        Center(
          child: SizedBox(
            width: 176,
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3793E0),
                foregroundColor: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              ),
              onPressed: _save,
              child: Text(
                'Simpan',
                style: GoogleFonts.fredoka(fontSize: 20, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

// ==========================================
// 6. LENGKAPI DATA YUK ! (Gambar 6)
// ==========================================
class LengkapiDataScreen extends StatefulWidget {
  final String userName;
  final String userKelas;
  final String userSekolah;

  const LengkapiDataScreen({
    super.key,
    required this.userName,
    this.userKelas = '3 SD',
    this.userSekolah = '',
  });

  @override
  State<LengkapiDataScreen> createState() => _LengkapiDataScreenState();
}

class _LengkapiDataScreenState extends State<LengkapiDataScreen> {
  late String _nama = widget.userName.isEmpty ? 'Lala' : widget.userName;
  late String _kelas = widget.userKelas;

  Future<void> _goEdit() async {
    final result = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfilScreen(nama: _nama, kelas: _kelas),
      ),
    );
    if (result != null && mounted) {
      setState(() {
        _nama = result['nama'] ?? _nama;
        _kelas = result['kelas'] ?? _kelas;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return _PageFrame(
      title: null,
      showLogo: false,
      children: [
        Center(
          child: _ProfilAvatar(
            size: 150,
            badgeIcon: Icons.edit_rounded,
            badgeColor: const Color(0xFF8C72F5),
            onBadgeTap: _goEdit,
          ),
        ),
        const SizedBox(height: 20),
        Center(
          child: Text(
            'Lengkapi Data Yuk !',
            textAlign: TextAlign.center,
            style: GoogleFonts.fredoka(
              fontSize: 23,
              fontWeight: FontWeight.w700,
              color: _ink,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
          decoration: BoxDecoration(
            color: _cardYellow,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withAlpha(190), width: 1.4),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(38),
                blurRadius: 9,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Text(
            'Isi data kamu dan orang tua/\nwali agar pengalaman\nbelajar di Mathventure lebi\nlengakap',
            textAlign: TextAlign.center,
            style: GoogleFonts.fredoka(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: _ink,
              height: 1.28,
            ),
          ),
        ),
        const SizedBox(height: 20),
        GestureDetector(
          onTap: _goEdit,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFF5BED2),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withAlpha(200), width: 1.4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(38),
                  blurRadius: 9,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 96,
                  height: 96,
                  child: Image.asset('images/icons/AvatarSiswa.png', fit: BoxFit.contain),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Data Anak',
                        style: GoogleFonts.fredoka(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: _ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Isi data diri kamu\nsebagai siswa.',
                        style: GoogleFonts.fredoka(
                          fontSize: 14,
                          color: const Color(0xFF5A4E48),
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 68),
        Center(
          child: SizedBox(
            width: 176,
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF1A7C1),
                foregroundColor: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              ),
              onPressed: _goEdit,
              child: Text(
                'Edit',
                style: GoogleFonts.fredoka(fontSize: 20, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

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
      width: 46,
      height: 46,
      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: _purple, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
    );
  }
}

class _LogoBadge extends StatelessWidget {
  const _LogoBadge();

  @override
  Widget build(BuildContext context) {
    const size = 84.0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFC5B5F9), width: 7),
      ),
      padding: const EdgeInsets.all(4),
      child: ClipOval(child: Image.asset('images/logo.png', fit: BoxFit.contain)),
    );
  }
}

class _PageFrame extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final bool showLogo;
  final Widget? bottom;

  const _PageFrame({
    required this.title,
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
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const _RoundBackButton(),
                      if (showLogo) const _LogoBadge() else const SizedBox(width: 46),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 6, bottom: 22),
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.fredoka(
                      fontSize: 27,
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
  final Widget icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final double titleSize;

  const _MenuCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.titleSize = 21,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        decoration: BoxDecoration(
          color: _cardYellow,
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(45),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(26),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 22),
              child: Row(
                children: [
                  SizedBox(width: 66, height: 66, child: Center(child: icon)),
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
                            fontSize: 14.5,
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

Widget _asset(String name, {double size = 64}) {
  return Image.asset('images/icons/$name', width: size, height: size, fit: BoxFit.contain);
}

// ==========================================
// PETUNJUK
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
        const SizedBox(height: 60),
        _MenuCard(
          icon: _asset('IconKompas.png', size: 66),
          title: 'Panduan Navigasi',
          subtitle: 'Kenali menu dan cara\nmemakai aplikasi',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PanduanNavigasiScreen()),
          ),
        ),
        _MenuCard(
          icon: _asset('IconOrtu.png', size: 66),
          title: 'Panduan Untuk Orang Tua',
          subtitle: 'Tips mendampingi anak\nbelajar',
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

class PanduanNavigasiScreen extends StatelessWidget {
  const PanduanNavigasiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _PageFrame(
      title: 'Panduan Navigasi',
      children: [
        _MenuCard(
          icon: _asset('IconNavHome.png', size: 60),
          title: 'Home',
          subtitle: 'Halaman utama untuk memulai\nbelajar',
          titleSize: 24,
        ),
        _MenuCard(
          icon: _asset('IconNavMateri.png', size: 60),
          title: 'Materi',
          subtitle: 'Belajar materi matematika\ndengan mudah',
          titleSize: 24,
        ),
        _MenuCard(
          icon: _asset('IconNavQuiz.png', size: 60),
          title: 'Quiz',
          subtitle: 'Uji kemampuan lewat kuis dan\ngame',
          titleSize: 24,
        ),
        _MenuCard(
          icon: _asset('IconNavProfil.png', size: 60),
          title: 'Profil',
          subtitle: 'Lihat data, skor,dan\npengaturan',
          titleSize: 24,
        ),
      ],
    );
  }
}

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
          titleSize: 20,
        ),
        _MenuCard(
          icon: Container(
            width: 62,
            height: 62,
            decoration: const BoxDecoration(color: Color(0xFFFFE3A0), shape: BoxShape.circle),
            child: const Icon(Icons.access_time_filled_rounded, color: Color(0xFFF5A623), size: 36),
          ),
          title: 'Mengatur Waktu Belajar',
          subtitle: 'Biasakan belajar sedikit tiap\nhari',
          titleSize: 19,
        ),
      ],
    );
  }
}

// ==========================================
// PROFIL
// ==========================================
class _ProfilAvatar extends StatelessWidget {
  final double size;
  final IconData? badgeIcon;

  const _ProfilAvatar({this.size = 158, this.badgeIcon});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: Image.asset('images/icons/AvatarSiswa.png', fit: BoxFit.contain)),
          if (badgeIcon != null)
            Positioned(
              right: -2,
              bottom: 4,
              child: Container(
                width: 54,
                height: 54,
                decoration: const BoxDecoration(color: _purple, shape: BoxShape.circle),
                child: Icon(badgeIcon, color: Colors.white, size: 28),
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
      width: 200,
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEDB0),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(35), blurRadius: 8, offset: const Offset(0, 4)),
        ],
      ),
      child: Center(
        child: Text(
          text,
          style: GoogleFonts.fredoka(
              fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFFFF8A00)),
        ),
      ),
    );
  }
}

class ProfilScreen extends StatefulWidget {
  final String userName;
  final String userKelas;
  final String userSekolah;

  const ProfilScreen({
    super.key,
    required this.userName,
    this.userKelas = '3 SD',
    this.userSekolah = '',
  });

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  late String _nama = widget.userName;
  late String _kelas = widget.userKelas;
  int _levelSelesai = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final materi = await ApiService.fetchMateri();
      if (mounted) setState(() => _levelSelesai = materi.length);
    } catch (_) {
      // abaikan bila server offline
    }
  }

  String get _kelasLabel {
    final angka = RegExp(r'\d+').firstMatch(_kelas)?.group(0);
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
          'MathVenture adalah aplikasi belajar matematika yang seru untuk siswa kelas 3 SD.\n\nVersi 1.0.0',
          style: GoogleFonts.fredoka(fontSize: 15, color: _ink, height: 1.4),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup')),
        ],
      ),
    );
  }

  Widget _statCell(Widget icon, String value, String label) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon,
          const SizedBox(height: 2),
          Text(value,
              style: GoogleFonts.fredoka(fontSize: 22, fontWeight: FontWeight.w700, color: _ink)),
          Text(label,
              textAlign: TextAlign.center,
              style: GoogleFonts.fredoka(
                  fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF7B1FA2))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _PageFrame(
      title: _nama,
      showLogo: false,
      bottom: _ProfilBottomNav(
        userName: _nama,
        userKelas: _kelas,
        userSekolah: widget.userSekolah,
      ),
      children: [
        Center(child: _ProfilAvatar(size: 150)),
        const SizedBox(height: 12),
        Center(child: _KelasPill(text: _kelasLabel)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFFEFE6FA),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(color: Colors.black.withAlpha(35), blurRadius: 8, offset: const Offset(0, 4)),
            ],
          ),
          child: IntrinsicHeight(
            child: Row(
              children: [
                _statCell(const Icon(Icons.star_rounded, color: Color(0xFFFFC107), size: 30),
                    '$_levelSelesai', 'level selesai'),
                const VerticalDivider(color: Colors.black87, width: 1, thickness: 1),
                _statCell(const Icon(Icons.emoji_events_rounded, color: Color(0xFFF5A623), size: 28),
                    '0', 'total skor'),
                const VerticalDivider(color: Colors.black87, width: 1, thickness: 1),
                _statCell(const Icon(Icons.local_fire_department_rounded, color: Color(0xFFFF6E2E), size: 30),
                    '1', 'hari berturut\nturut'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        _MenuCard(
          icon: _asset('IconEditProfil.png', size: 56),
          title: 'Edit profil',
          subtitle: 'Ubah data diri kamu',
          titleSize: 19,
          onTap: _openEdit,
        ),
        _MenuCard(
          icon: _asset('IconPengaturan.png', size: 56),
          title: 'Pengaturan',
          subtitle: 'Atur preferensi aplikasi',
          titleSize: 19,
          onTap: _openSettings,
        ),
        _MenuCard(
          icon: _asset('IconTentang.png', size: 56),
          title: 'Tentang Mathventure',
          subtitle: 'Versi 1.0.0',
          titleSize: 19,
          onTap: _openAbout,
        ),
        const SizedBox(height: 8),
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

  Widget _item(BuildContext context, String icon, String label, bool selected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: selected ? AppPalette.yellow : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Image.asset('images/icons/$icon', width: 26, height: 26),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.fredoka(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? AppPalette.accentYellow : AppPalette.textDark,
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
          BoxShadow(color: Colors.black.withAlpha(12), blurRadius: 16, offset: const Offset(0, -2)),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _item(context, 'Home.png', 'Home', false, () => Navigator.popUntil(context, (r) => r.isFirst)),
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
          _item(context, 'Profil.png', 'Profil', true, () {}),
        ],
      ),
    );
  }
}

// ==========================================
// EDIT PROFIL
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
  void dispose() {
    _namaCtrl.dispose();
    _kelasCtrl.dispose();
    super.dispose();
  }

  Widget _field(String label, TextEditingController ctrl) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      decoration: BoxDecoration(
        color: const Color(0xFFE9D3FF),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(35), blurRadius: 8, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: GoogleFonts.fredoka(fontSize: 15, fontWeight: FontWeight.w700, color: _ink)),
          TextField(
            controller: ctrl,
            style: GoogleFonts.fredoka(fontSize: 16, color: _ink),
            decoration: const InputDecoration(border: InputBorder.none, isDense: true),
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
    final angka = RegExp(r'\d+').firstMatch(_kelasCtrl.text)?.group(0) ?? _kelasCtrl.text;
    return _PageFrame(
      title: _namaCtrl.text.isEmpty ? widget.nama : _namaCtrl.text,
      children: [
        Center(child: _ProfilAvatar(size: 150, badgeIcon: Icons.photo_camera_rounded)),
        const SizedBox(height: 12),
        Center(child: _KelasPill(text: 'Siswa kelas  $angka')),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _cardYellow,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(color: Colors.black.withAlpha(45), blurRadius: 10, offset: const Offset(0, 5)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(color: Color(0xFFF3C4F3), shape: BoxShape.circle),
                    child: const Icon(Icons.person_outline_rounded, color: _purple, size: 28),
                  ),
                  const SizedBox(width: 10),
                  Text('Informasi Anak',
                      style: GoogleFonts.fredoka(
                          fontSize: 20, fontWeight: FontWeight.w700, color: _ink)),
                ],
              ),
              const SizedBox(height: 10),
              _field('Nama Lengkap:', _namaCtrl),
              _field('Kelas:', _kelasCtrl),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Center(
          child: SizedBox(
            width: 170,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3E9BE5),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
              ),
              onPressed: _save,
              child: Text('Simpan',
                  style: GoogleFonts.fredoka(fontSize: 19, fontWeight: FontWeight.w700)),
            ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

// ==========================================
// LENGKAPI DATA YUK
// ==========================================
class LengkapiDataScreen extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return _PageFrame(
      title: 'Lengkapi Data Yuk !',
      showLogo: false,
      children: [
        Center(child: _ProfilAvatar(size: 130, badgeIcon: Icons.edit_rounded)),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
          decoration: BoxDecoration(
            color: _cardYellow,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(color: Colors.black.withAlpha(45), blurRadius: 10, offset: const Offset(0, 5)),
            ],
          ),
          child: Text(
            'Isi data kamu dan orang tua/\nwali agar pengalaman\nbelajar di Mathventure lebih\nlengkap',
            textAlign: TextAlign.center,
            style: GoogleFonts.fredoka(
                fontSize: 18, fontWeight: FontWeight.w700, color: _ink, height: 1.3),
          ),
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF7B9CE),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(color: Colors.black.withAlpha(45), blurRadius: 10, offset: const Offset(0, 5)),
            ],
          ),
          child: Row(
            children: [
              SizedBox(
                width: 86,
                height: 86,
                child: Image.asset('images/icons/AvatarSiswa.png', fit: BoxFit.contain),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Data Anak',
                        style: GoogleFonts.fredoka(
                            fontSize: 19, fontWeight: FontWeight.w700, color: _ink)),
                    const SizedBox(height: 4),
                    Text('Isi data diri kamu\nsebagai siswa.',
                        style: GoogleFonts.fredoka(
                            fontSize: 14, color: const Color(0xFF6B5E57), height: 1.25)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 70),
        Center(
          child: SizedBox(
            width: 170,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF3A6C0),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
              ),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EditProfilScreen(nama: userName, kelas: userKelas),
                ),
              ),
              child: Text('Edit',
                  style: GoogleFonts.fredoka(fontSize: 20, fontWeight: FontWeight.w700)),
            ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

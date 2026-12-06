import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'api_service.dart';
import 'app_palette.dart';
import 'app_routes.dart';
import 'app_session.dart';
import 'app_strings.dart';
import 'progress_store.dart';
import 'widgets/app_bottom_nav.dart';
import 'widgets/page_widgets.dart';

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
    return AppPageFrame(
      title: context.tr('guide.title'),
      bottom: const AppBottomNav(current: AppNavTab.petunjuk),
      children: [
        const SizedBox(height: 46),
        AppMenuCard(
          icon: appIcon('IconKompas.png', size: 64),
          title: context.tr('guide.nav'),
          subtitle: context.tr('guide.nav.sub'),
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
        AppMenuCard(
          icon: appIcon('IconOrtu.png', size: 64),
          title: context.tr('guide.parent'),
          subtitle: context.tr('guide.parent.sub'),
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
    return AppPageFrame(
      title: context.tr('parent.title'),
      children: [
        AppMenuCard(
          icon: appIcon('IconPensil.png', size: 62),
          title: context.tr('parent.data'),
          subtitle: context.tr('parent.data.sub'),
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
        AppMenuCard(
          icon: appIcon('IconHati.png', size: 62),
          title: context.tr('parent.accompany'),
          subtitle: context.tr('parent.accompany.sub'),
          titleSize: 20,
        ),
        AppMenuCard(
          icon: appIcon('IconLampuPuzzle.png', size: 62),
          title: context.tr('parent.monitor'),
          subtitle: context.tr('parent.monitor.sub'),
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
        AppMenuCard(
          icon: null,
          title: context.tr('parent.time'),
          subtitle: context.tr('parent.time.sub'),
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
    return AppPageFrame(
      title: context.tr('navguide.title'),
      children: [
        AppMenuCard(
          icon: appIcon('IconNavHome.png', size: 60),
          title: context.tr('nav.home'),
          subtitle: context.tr('navguide.home.sub'),
          titleSize: 23,
          onTap: () => Navigator.popUntil(context, (r) => r.isFirst),
        ),
        AppMenuCard(
          icon: appIcon('IconNavMateri.png', size: 60),
          title: context.tr('nav.materi'),
          subtitle: context.tr('navguide.materi.sub'),
          titleSize: 23,
          onTap: () => Navigator.pushNamed(context, AppRoutes.materi),
        ),
        AppMenuCard(
          icon: appIcon('IconNavQuiz.png', size: 60),
          title: context.tr('navguide.quiz'),
          subtitle: context.tr('navguide.quiz.sub'),
          titleSize: 23,
          onTap: () => Navigator.pushNamed(context, AppRoutes.quiz),
        ),
        AppMenuCard(
          icon: appIcon('IconNavProfil.png', size: 60),
          title: context.tr('nav.profil'),
          subtitle: context.tr('navguide.profil.sub'),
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

  @override
  void initState() {
    super.initState();
    // Level, skor, dan hari berturut-turut berasal dari ProgressStore
    // (diisi ketika siswa menyelesaikan kuis).
    ProgressStore.instance.addListener(_onProgressChanged);
  }

  @override
  void dispose() {
    ProgressStore.instance.removeListener(_onProgressChanged);
    super.dispose();
  }

  void _onProgressChanged() {
    if (mounted) setState(() {});
  }

  String _kelasLabel(BuildContext context) {
    final angka = RegExp(r'\d+').firstMatch(_kelas)?.group(0);
    return context.tr('profile.class', args: {'n': angka ?? _kelas});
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
    Navigator.pushNamed(context, AppRoutes.pengaturan);
  }

  void _openAbout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppPalette.cream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(context.tr('about.title'),
            style: GoogleFonts.fredoka(fontWeight: FontWeight.w700, color: kInk)),
        content: Text(
          context.tr('about.body'),
          style: GoogleFonts.fredoka(fontSize: 15, color: kInk, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.tr('common.close')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = ProgressStore.instance;
    return AppPageFrame(
      title: null,
      showLogo: false,
      bottom: const AppBottomNav(current: AppNavTab.profil),
      children: [
        Center(child: _ProfilAvatar(size: 148)),
        const SizedBox(height: 6),
        Center(
          child: Text(
            _nama,
            style: GoogleFonts.fredoka(
              fontSize: 25,
              fontWeight: FontWeight.w700,
              color: kInk,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Center(child: _KelasPill(text: _kelasLabel(context))),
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
                      '${progress.rounds}',
                      style: GoogleFonts.fredoka(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF4E2A14),
                        height: 1.1,
                      ),
                    ),
                    Text(
                      context.tr('profile.level'),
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
                      '${progress.totalScore}',
                      style: GoogleFonts.fredoka(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF4E2A14),
                        height: 1.1,
                      ),
                    ),
                    Text(
                      context.tr('profile.score'),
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
                      context.tr('profile.streak', args: {'n': '${progress.streak}'}),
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
        AppMenuCard(
          icon: appIcon('IconEditProfil.png', size: 56),
          title: context.tr('profile.edit'),
          subtitle: context.tr('profile.edit.sub'),
          titleSize: 19,
          verticalPadding: 14,
          bottomMargin: 13,
          onTap: _openEdit,
        ),
        AppMenuCard(
          icon: appIcon('IconPengaturan.png', size: 56),
          title: context.tr('profile.settings'),
          subtitle: context.tr('profile.settings.sub'),
          titleSize: 19,
          verticalPadding: 14,
          bottomMargin: 13,
          onTap: _openSettings,
        ),
        AppMenuCard(
          icon: appIcon('IconTentang.png', size: 56),
          title: context.tr('profile.about'),
          subtitle: context.tr('profile.about.sub'),
          titleSize: 19,
          verticalPadding: 14,
          bottomMargin: 12,
          onTap: _openAbout,
        ),
      ],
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
              color: kInk,
            ),
          ),
          TextField(
            controller: ctrl,
            style: GoogleFonts.fredoka(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: kInk,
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

  bool _saving = false;

  Future<void> _save() async {
    if (_saving) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final nama = _namaCtrl.text.trim();
    final kelas = _kelasCtrl.text.trim();
    if (nama.isEmpty || kelas.isEmpty) {
      messenger.showSnackBar(
        SnackBar(content: Text(context.tr('edit.required'))),
      );
      return;
    }
    final savedMsg = context.tr('edit.saved');
    final savedLocalMsg = context.tr('edit.savedLocal');

    setState(() => _saving = true);
    var savedToServer = false;
    final current = AppSession.user;
    if (current != null && current.id > 0) {
      try {
        // Profil disimpan ke backend (PUT /api/users/:id).
        await ApiService.updateUser(
          id: current.id,
          nama: nama,
          kelas: kelas,
          sekolah: current.sekolah.isEmpty ? '-' : current.sekolah,
          token: current.token,
        );
        savedToServer = true;
      } catch (_) {
        savedToServer = false;
      }
    }
    AppSession.update(nama: nama, kelas: kelas);
    if (!mounted) return;
    setState(() => _saving = false);
    messenger.showSnackBar(
      SnackBar(content: Text(savedToServer ? savedMsg : savedLocalMsg)),
    );
    navigator.pop({'nama': nama, 'kelas': kelas});
  }

  @override
  Widget build(BuildContext context) {
    final displayNama = _namaCtrl.text.trim().isEmpty ? widget.nama : _namaCtrl.text.trim();
    final angka = RegExp(r'\d+').firstMatch(_kelasCtrl.text)?.group(0) ?? '3';
    return AppPageFrame(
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
              color: kInk,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Center(child: _KelasPill(text: context.tr('edit.class.pill', args: {'n': angka}))),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          decoration: BoxDecoration(
            color: kCardYellow,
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
                    context.tr('edit.info'),
                    style: GoogleFonts.fredoka(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: kInk,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _field(context.tr('edit.name'), _namaCtrl),
              _field(context.tr('edit.class'), _kelasCtrl),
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
              onPressed: _saving ? null : _save,
              child: Text(
                _saving ? context.tr('common.saving') : context.tr('common.save'),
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
    return AppPageFrame(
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
            context.tr('complete.title'),
            textAlign: TextAlign.center,
            style: GoogleFonts.fredoka(
              fontSize: 23,
              fontWeight: FontWeight.w700,
              color: kInk,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
          decoration: BoxDecoration(
            color: kCardYellow,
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
            context.tr('complete.body'),
            textAlign: TextAlign.center,
            style: GoogleFonts.fredoka(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: kInk,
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
                        context.tr('complete.child'),
                        style: GoogleFonts.fredoka(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: kInk,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.tr('complete.child.sub'),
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
                context.tr('complete.edit'),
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

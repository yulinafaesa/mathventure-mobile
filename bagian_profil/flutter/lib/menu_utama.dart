import 'package:flutter/material.dart';

import 'api_service.dart';
import 'main.dart';
import 'profil.dart';

/// Menu Utama (Home). Halaman paling depan yang tersambung ke semua layar lain.
class MenuUtamaPage extends StatefulWidget {
  const MenuUtamaPage({super.key});

  @override
  State<MenuUtamaPage> createState() => _MenuUtamaPageState();
}

class _MenuUtamaPageState extends State<MenuUtamaPage> {
  // Nama diambil dari backend (GET /profile).
  String _nama = '';

  @override
  void initState() {
    super.initState();
    _muatNama();
  }

  Future<void> _muatNama() async {
    final data = await ApiService.getProfile();
    if (!mounted) return;
    if (data['status'] == 'success') {
      setState(() => _nama = (data['user']?['nama'] ?? '').toString());
    }
  }

  void _belumAda(BuildContext context, String halaman) {
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Halaman $halaman belum dibuat')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const NavBawah(aktif: 0),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _nama.isEmpty ? 'Halo !' : 'Halo, $_nama !',
                    style: judulFont(22,
                        color: const Color(0xFF3B1F1F), w: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Padding(
                    padding: const EdgeInsets.only(left: 20),
                    child: Text(
                      'Yuk lanjutkan belajarmu',
                      style: bodyFont(12.5, color: const Color(0xFF4A4A4A)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            _KartuUtama(
              ikon: const _GambarMenu(
                path: 'assets/menu_materi.png',
                ikon: Icons.menu_book_rounded,
                warna: Color(0xFFF2A81D),
              ),
              judul: 'Materi',
              isi: 'Pelajari konsep matematika',
              warna: const Color(0xFFFFF0C8),
              warnaPanah: const Color(0xFFFFB82E),
              onTap: () => _belumAda(context, 'Materi'),
            ),
            const SizedBox(height: 18),
            _KartuUtama(
              ikon: const _GambarMenu(
                path: 'assets/menu_quiz.png',
                ikon: Icons.sports_esports_rounded,
                warna: Color(0xFF9B7FE8),
              ),
              judul: 'Quiz Game',
              isi: 'Uji kemampuanmu dengan seru',
              warna: const Color(0xFFEFE6F7),
              warnaPanah: const Color(0xFF8B63E6),
              onTap: () => _belumAda(context, 'Quiz Game'),
            ),
            const SizedBox(height: 18),
            _KartuUtama(
              ikon: const _GambarMenu(
                path: 'assets/menu_progress.png',
                ikon: Icons.bar_chart_rounded,
                warna: Color(0xFF5DADF0),
              ),
              judul: 'Progress',
              isi: 'Pantau perkembangan belajarmu',
              warna: const Color(0xFFFBE4EC),
              warnaPanah: const Color(0xFFF0577E),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const ProgressPage())),
            ),
            const SizedBox(height: 18),
            _KartuUtama(
              ikon: const _GambarMenu(
                path: 'assets/menu_ai.png',
                ikon: Icons.chat_bubble_rounded,
                warna: Color(0xFF9CCBF0),
              ),
              judul: 'Tanya AI',
              isi: 'Tanya apa saja seputar matematika',
              warna: const Color(0xFFD5ECFA),
              warnaPanah: const Color(0xFF5DADF0),
              onTap: () => _belumAda(context, 'Tanya AI'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Gambar menu dari assets/. Kalau file-nya belum ada, pakai ikon bawaan.
class _GambarMenu extends StatelessWidget {
  final String path;
  final IconData ikon;
  final Color warna;

  const _GambarMenu({
    required this.path,
    required this.ikon,
    required this.warna,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      path,
      width: 52,
      height: 52,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stack) =>
          Icon(ikon, size: 44, color: warna),
    );
  }
}

class _KartuUtama extends StatelessWidget {
  final Widget ikon;
  final String judul;
  final String isi;
  final Color warna;
  final Color warnaPanah;
  final VoidCallback onTap;

  const _KartuUtama({
    required this.ikon,
    required this.judul,
    required this.isi,
    required this.warna,
    required this.warnaPanah,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: warna,
      borderRadius: BorderRadius.circular(20),
      elevation: 3,
      shadowColor: Colors.black45,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              SizedBox(width: 56, height: 56, child: Center(child: ikon)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(judul, style: judulFont(16)),
                    const SizedBox(height: 2),
                    Text(isi,
                        style: bodyFont(10, color: const Color(0xFF4A4A4A))),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 28,
                height: 28,
                decoration:
                    BoxDecoration(color: warnaPanah, shape: BoxShape.circle),
                child: const Icon(Icons.arrow_forward_rounded,
                    size: 15, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

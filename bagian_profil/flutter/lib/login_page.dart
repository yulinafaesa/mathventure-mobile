import 'package:flutter/material.dart';

import 'api_service.dart';
import 'main.dart';
import 'menu_utama.dart';

/// Layar pembuka (tanpa form). Alur di wireframe langsung ke Menu Utama,
/// jadi aplikasi masuk otomatis memakai satu akun bawaan. Kalau akun itu
/// belum ada di database, dibuat otomatis.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  static const _namaAkun = 'Lala';
  static const _emailAkun = 'lala@mathventure.com';
  static const _passwordAkun = 'mathventure123';
  static const _kelasAkun = 2;

  String? _pesan;

  @override
  void initState() {
    super.initState();
    _masuk();
  }

  Future<void> _masuk() async {
    setState(() => _pesan = null);

    var data = await ApiService.login(_emailAkun, _passwordAkun);
    if (data['status'] != 'success') {
      data = await ApiService.register(_namaAkun, _emailAkun, _passwordAkun,
          kelas: _kelasAkun);
    }

    if (!mounted) return;

    if (data['status'] == 'success') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MenuUtamaPage()),
      );
    } else {
      setState(() =>
          _pesan = (data['message'] ?? 'Terjadi kesalahan').toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFF3EEF8),
                    border:
                        Border.all(color: const Color(0xFFC5B3EA), width: 5),
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/logo.png',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stack) => Center(
                        child: Text(
                          'MATH\nVENTURE',
                          textAlign: TextAlign.center,
                          style: judulFont(13,
                              color: const Color(0xFFE85D9A),
                              w: FontWeight.w700),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                if (_pesan == null) ...[
                  const SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                        strokeWidth: 3, color: AppColors.purple),
                  ),
                  const SizedBox(height: 12),
                  Text('Memuat...', style: bodyFont(12)),
                ] else ...[
                  Text(
                    _pesan!,
                    textAlign: TextAlign.center,
                    style: bodyFont(12, color: const Color(0xFFD32F2F)),
                  ),
                  const SizedBox(height: 16),
                  Material(
                    color: AppColors.badgeBlue,
                    borderRadius: BorderRadius.circular(30),
                    elevation: 3,
                    shadowColor: Colors.black45,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(30),
                      onTap: _masuk,
                      child: SizedBox(
                        width: 190,
                        height: 46,
                        child: Center(
                          child: Text('Coba lagi',
                              style: judulFont(19, color: Colors.white)),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

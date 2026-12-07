import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'api_service.dart';
import 'app_palette.dart';
import 'app_routes.dart';
import 'app_session.dart';
import 'app_settings.dart';
import 'app_strings.dart';
import 'petunjuk_profil.dart';
import 'profil.dart' show ProfilPage, PengaturanPage, PetunjukPage;
import 'profil_support.dart' show ProgressPage;
import 'progress_store.dart';
import 'settings_screen.dart';
import 'widgets/app_bottom_nav.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Muat pengaturan tersimpan (bahasa & musik) sebelum aplikasi tampil.
  await AppSettings.instance.load();
  runApp(const MathVentureApp());
}

class MathVentureApp extends StatefulWidget {
  const MathVentureApp({super.key});

  @override
  State<MathVentureApp> createState() => _MathVentureAppState();
}

class _MathVentureAppState extends State<MathVentureApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      MusicService.instance.onAppForeground();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      MusicService.instance.onAppBackground();
    }
  }

  Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    final Widget page;
    switch (settings.name) {
      case AppRoutes.materi:
        page = MateriScreen(userName: AppSession.nama);
      case AppRoutes.quiz:
        page = QuizGameMenuScreen(userName: AppSession.nama);
      case AppRoutes.petunjuk:
        page = const PetunjukPage();
      case AppRoutes.profil:
        page = const ProfilPage();
      case AppRoutes.pengaturan:
        page = const PengaturanPage();
      default:
        return null;
    }
    return MaterialPageRoute<void>(settings: settings, builder: (_) => page);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Math Venture',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppPalette.cream,
        fontFamily: GoogleFonts.fredoka().fontFamily,
        useMaterial3: true,
      ),
      onGenerateRoute: _onGenerateRoute,
      builder: (context, child) {
        // Menyebarkan bahasa aktif ke semua halaman dan memulai musik
        // pada sentuhan pertama (browser memblokir autoplay sebelum itu).
        return ListenableBuilder(
          listenable: AppSettings.instance,
          builder: (context, _) => AppLangScope(
            language: AppSettings.instance.language,
            child: Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: (_) => MusicService.instance.ensureStarted(),
              onPointerUp: (_) => MusicService.instance.ensureStarted(),
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        );
      },
      home: const SplashLoginScreen(),
    );
  }
}

// ==========================================
// 1. SPLASH LOADING & LOGIN SCREEN
// ==========================================
class SplashLoginScreen extends StatefulWidget {
  const SplashLoginScreen({super.key});

  @override
  State<SplashLoginScreen> createState() => _SplashLoginScreenState();
}

class _SplashLoginScreenState extends State<SplashLoginScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  late AnimationController _transitionController;
  late Animation<double> _logoAlignmentY;
  late Animation<double> _logoScale;
  late Animation<double> _formOpacity;
  late Animation<Offset> _formSlide;

  bool _isLoading = true;
  bool _isSubmitting = false;
  Timer? _loadingTimer;

  late final TextEditingController _namaController;
  late final TextEditingController _kelasController;
  late final TextEditingController _sekolahController;

  @override
  void initState() {
    super.initState();

    _namaController = TextEditingController();
    _kelasController = TextEditingController(text: '3 SD');
    _sekolahController = TextEditingController();

    _namaController.addListener(() => setState(() {}));
    _kelasController.addListener(() => setState(() {}));
    _sekolahController.addListener(() => setState(() {}));

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _transitionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _logoAlignmentY = Tween<double>(begin: 0.0, end: -0.80).animate(
      CurvedAnimation(
        parent: _transitionController,
        curve: Curves.easeInOutCubic,
      ),
    );

    _logoScale = Tween<double>(begin: 1.0, end: 0.84).animate(
      CurvedAnimation(
        parent: _transitionController,
        curve: Curves.easeInOutCubic,
      ),
    );

    _formOpacity = CurvedAnimation(
      parent: _transitionController,
      curve: const Interval(0.35, 1.0, curve: Curves.easeIn),
    );

    _formSlide = Tween<Offset>(
      begin: const Offset(0.0, 0.20),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _transitionController,
        curve: const Interval(0.25, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _loadingTimer = Timer(const Duration(milliseconds: 2300), () {
      if (mounted) {
        _pulseController.stop();
        setState(() {
          _isLoading = false;
        });
        _transitionController.forward();
      }
    });
  }

  @override
  void dispose() {
    _loadingTimer?.cancel();
    _pulseController.dispose();
    _transitionController.dispose();
    _namaController.dispose();
    _kelasController.dispose();
    _sekolahController.dispose();
    super.dispose();
  }

  bool get _isFormFilled {
    return _namaController.text.trim().isNotEmpty &&
        _kelasController.text.trim().isNotEmpty &&
        _sekolahController.text.trim().isNotEmpty;
  }

  Future<void> _onLoginPressed() async {
    if (_isSubmitting) return;
    final enteredName = _namaController.text.trim();
    final enteredKelas = _kelasController.text.trim();
    final enteredSekolah = _sekolahController.text.trim();

    setState(() => _isSubmitting = true);
    try {
      final user = await ApiService.loginStudent(
        nama: enteredName,
        kelas: enteredKelas,
        sekolah: enteredSekolah,
      );
      AppSession.start(user);
      await ProgressStore.instance.loadFor(user.nama);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => HomeScreen(
            userName: user.nama,
            userKelas: user.kelas,
            userSekolah: user.sekolah,
          ),
        ),
      );
    } on ApiAuthException catch (authErr) {
      if (!mounted) return;
      _showAlertDialog(authErr.message);
    } catch (err) {
      if (!mounted) return;
      // Fallback offline khusus user demo 'eca' bila server belum dinyalakan
      if (enteredName.toLowerCase() == 'eca') {
        AppSession.start(UserModel(
          id: 0,
          nama: enteredName,
          kelas: enteredKelas,
          sekolah: enteredSekolah,
        ));
        await ProgressStore.instance.loadFor(enteredName);
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => HomeScreen(
              userName: enteredName,
              userKelas: enteredKelas,
              userSekolah: enteredSekolah,
            ),
          ),
        );
        return;
      }
      _showAlertDialog(
        'Gagal terhubung ke server backend (${ApiService.baseUrl}). Pastikan server Node.js & MySQL sudah berjalan, atau atur IP server di pojok kanan atas.',
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _showAlertDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppPalette.cream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Perhatian',
          style: GoogleFonts.fredoka(
            fontWeight: FontWeight.w700,
            color: AppPalette.textDark,
          ),
        ),
        content: Text(
          message,
          style: GoogleFonts.fredoka(
            fontSize: 15,
            color: AppPalette.textDark,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Tutup',
              style: GoogleFonts.fredoka(
                fontWeight: FontWeight.w700,
                color: AppPalette.buttonActive,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showServerSettingsDialog() {
    final urlCtrl = TextEditingController(text: ApiService.baseUrl);
    String testStatus = '';
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          backgroundColor: AppPalette.cream,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            'Pengaturan Server Backend',
            style: GoogleFonts.fredoka(
              fontWeight: FontWeight.w700,
              color: AppPalette.textDark,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Emulator: http://10.0.2.2:4000\nKomputer/Web: http://localhost:4000\nHP Fisik: http://IP-KOMPUTER:4000',
                style: GoogleFonts.fredoka(fontSize: 12.5, color: AppPalette.textMuted, height: 1.35),
              ),
              const SizedBox(height: 12),
              _buildInputField(controller: urlCtrl, hintText: 'http://10.0.2.2:4000'),
              if (testStatus.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  testStatus,
                  style: GoogleFonts.fredoka(fontSize: 13, color: AppPalette.textDark),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                ApiService.setCustomBaseUrl(urlCtrl.text.trim());
                setModalState(() => testStatus = 'Mengecek koneksi...');
                try {
                  final res = await ApiService.checkServer();
                  setModalState(() => testStatus = 'Terhubung: ${res['message'] ?? 'OK'}');
                } catch (e) {
                  setModalState(() => testStatus = 'Koneksi gagal: $e');
                }
              },
              child: Text(
                'Tes Koneksi',
                style: GoogleFonts.fredoka(fontWeight: FontWeight.w600, color: AppPalette.accentBlue),
              ),
            ),
            TextButton(
              onPressed: () {
                ApiService.setCustomBaseUrl(urlCtrl.text.trim());
                Navigator.pop(context);
              },
              child: Text(
                'Simpan',
                style: GoogleFonts.fredoka(fontWeight: FontWeight.w700, color: AppPalette.buttonActive),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.cream,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: Listenable.merge([_pulseController, _transitionController]),
          builder: (context, child) {
            final yAlignment = _isLoading ? 0.0 : _logoAlignmentY.value;
            final scale = _isLoading ? _pulseAnimation.value : _logoScale.value;

            return Stack(
              children: [
                Align(
                  alignment: Alignment(0.0, yAlignment),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Transform.scale(
                      scale: scale,
                      child: Image.asset(
                        'images/logo.png',
                        width: 290,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
                if (!_isLoading)
                  Positioned.fill(
                    child: FadeTransition(
                      opacity: _formOpacity,
                      child: SlideTransition(
                        position: _formSlide,
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return SingleChildScrollView(
                              padding: const EdgeInsets.symmetric(horizontal: 36.0),
                              child: ConstrainedBox(
                                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    const SizedBox(height: 220),
                                    Center(
                                      child: Text(
                                        'Isi Data Diri',
                                        style: GoogleFonts.fredoka(
                                          fontSize: 24,
                                          fontWeight: FontWeight.w700,
                                          color: AppPalette.textDark,
                                          letterSpacing: 0.2,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 28),
                                    Text(
                                      'Nama',
                                      style: GoogleFonts.fredoka(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: AppPalette.textDark,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    _buildInputField(
                                      controller: _namaController,
                                      hintText: 'Masukkan nama',
                                    ),
                                    const SizedBox(height: 18),
                                    Text(
                                      'Kelas',
                                      style: GoogleFonts.fredoka(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: AppPalette.textDark,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    _buildInputField(
                                      controller: _kelasController,
                                      hintText: 'Masukkan kelas',
                                    ),
                                    const SizedBox(height: 18),
                                    Text(
                                      'Asal Sekolah',
                                      style: GoogleFonts.fredoka(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: AppPalette.textDark,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    _buildInputField(
                                      controller: _sekolahController,
                                      hintText: 'Masukkan asal sekolah',
                                    ),
                                    const SizedBox(height: 52),
                                    Center(
                                      child: SizedBox(
                                        width: 190,
                                        height: 50,
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: _isFormFilled
                                                ? AppPalette.buttonActive
                                                : AppPalette.buttonInactive,
                                            elevation: _isFormFilled ? 2 : 0,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(25),
                                            ),
                                            padding: EdgeInsets.zero,
                                          ),
                                          onPressed: (_isFormFilled && !_isSubmitting) ? _onLoginPressed : null,
                                          child: Text(
                                            _isSubmitting ? 'Memuat...' : 'Mulai Belajar',
                                            style: GoogleFonts.fredoka(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 36),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                if (!_isLoading)
                  Positioned(
                    top: 8,
                    right: 12,
                    child: IconButton(
                      tooltip: 'Pengaturan Server Backend',
                      icon: const Icon(Icons.settings_ethernet_rounded, color: AppPalette.textMuted, size: 22),
                      onPressed: _showServerSettingsDialog,
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hintText,
  }) {
    return TextFormField(
      controller: controller,
      style: GoogleFonts.fredoka(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: AppPalette.textDark,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: GoogleFonts.fredoka(
          color: AppPalette.textHint,
          fontSize: 14,
        ),
        filled: false,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppPalette.border, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppPalette.buttonActive, width: 1.8),
        ),
      ),
    );
  }
}

// ==========================================
// 2. HOME SCREEN (Gambar 1)
// ==========================================
class HomeScreen extends StatefulWidget {
  final String userName;
  final String userKelas;
  final String userSekolah;
  const HomeScreen({
    super.key,
    required this.userName,
    this.userKelas = '3 SD',
    this.userSekolah = 'SD Brawijaya',
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  void _navigateToMateri() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => MateriScreen(userName: widget.userName),
      ),
    );
  }

  void _navigateToQuizGame() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => QuizGameMenuScreen(userName: widget.userName),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.cream,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                children: [
                  // Header Greeting Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(10),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.tr('home.hello', args: {'name': widget.userName}),
                                style: GoogleFonts.fredoka(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: AppPalette.textDark,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                context.tr('home.continue'),
                                style: GoogleFonts.fredoka(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                  color: AppPalette.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: context.tr('settings.title'),
                          icon: const Icon(
                            Icons.settings_rounded,
                            color: AppPalette.accentLavender,
                            size: 28,
                          ),
                          onPressed: () =>
                              Navigator.of(context).pushNamed(AppRoutes.pengaturan),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Menu 1: Materi
                  _buildMenuCard(
                    bgColor: AppPalette.yellow,
                    iconAsset: 'images/icons/Materi.png',
                    title: context.tr('menu.materi'),
                    subtitle: context.tr('menu.materi.sub'),
                    buttonColor: AppPalette.accentYellow,
                    onTap: _navigateToMateri,
                  ),
                  const SizedBox(height: 16),

                  // Menu 2: Quiz Game
                  _buildMenuCard(
                    bgColor: AppPalette.lavender,
                    iconAsset: 'images/icons/QuizGame.png',
                    title: context.tr('menu.quiz'),
                    subtitle: context.tr('menu.quiz.sub'),
                    buttonColor: AppPalette.accentLavender,
                    onTap: _navigateToQuizGame,
                  ),
                  const SizedBox(height: 16),

                  // Menu 3: Progress
                  _buildMenuCard(
                    bgColor: AppPalette.pink,
                    iconAsset: 'images/icons/Progress.png',
                    title: context.tr('menu.progress'),
                    subtitle: context.tr('menu.progress.sub'),
                    buttonColor: AppPalette.accentPink,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const ProgressPage(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Menu 4: Tanya AI
                  _buildMenuCard(
                    bgColor: AppPalette.blue,
                    iconAsset: 'images/icons/TanyaAI.png',
                    title: context.tr('menu.ai'),
                    subtitle: context.tr('menu.ai.sub'),
                    buttonColor: AppPalette.accentBlue,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => TanyaAIScreen(userName: widget.userName),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const AppBottomNav(current: AppNavTab.home),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard({
    required Color bgColor,
    required String iconAsset,
    required String title,
    required String subtitle,
    required Color buttonColor,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Row(
              children: [
                Image.asset(
                  iconAsset,
                  width: 54,
                  height: 54,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.fredoka(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppPalette.textDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: GoogleFonts.fredoka(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: AppPalette.textDark,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: buttonColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 3. MATERI SCREEN (Gambar 2)
// ==========================================
class MateriScreen extends StatefulWidget {
  final String userName;
  const MateriScreen({super.key, required this.userName});

  @override
  State<MateriScreen> createState() => _MateriScreenState();
}

class _MateriScreenState extends State<MateriScreen> {
  String get userName => widget.userName;
  List<MateriModel> _backendMateri = [];
  bool _loadingMateri = true;

  @override
  void initState() {
    super.initState();
    ProgressStore.instance.addListener(_onProgress);
    _loadMateriFromBackend();
  }

  @override
  void dispose() {
    ProgressStore.instance.removeListener(_onProgress);
    super.dispose();
  }

  void _onProgress() {
    if (mounted) setState(() {});
  }

  String _labelPersen(String judul) {
    final p = ProgressStore.instance.persen(judul);
    return p == 0 ? 'Belum dimulai' : '$p% selesai';
  }

  double _nilaiPersen(String judul) => ProgressStore.instance.persen(judul) / 100.0;

  /// Materi bawaan (dipakai bila server mati) dibuka lewat layar materi umum.
  void _bukaMateriBawaan(String judul, String deskripsi) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DynamicMateriDetailScreen(
          userName: userName,
          materi: MateriModel(id: 0, judul: judul, deskripsi: deskripsi),
        ),
      ),
    );
  }

  Future<void> _loadMateriFromBackend() async {
    try {
      final list = await ApiService.fetchMateri();
      if (mounted && list.isNotEmpty) {
        setState(() {
          _backendMateri = list;
          _loadingMateri = false;
        });
        ProgressStore.instance.setDaftar(list.map((e) => e.judul).toList());
        return;
      }
    } catch (_) {
      // Gunakan daftar default jika server sedang offline
    }
    if (mounted) {
      setState(() => _loadingMateri = false);
      ProgressStore.instance.setDaftar(ProgressStore.daftarBawaan);
    }
  }

  void _openMateriDetail(BuildContext context, MateriModel item) {
    if (item.judul.toLowerCase().contains('mengenal bilangan')) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => MengenalBilanganDetailScreen(
            userName: userName,
            customDescription: item.deskripsi,
          ),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DynamicMateriDetailScreen(
            userName: userName,
            materi: item,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.cream,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(12),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Color(0xFF8A6FE8),
                          size: 18,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                  Text(
                    'Materi',
                    style: GoogleFonts.fredoka(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: AppPalette.textDark,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                children: [
                  if (_loadingMateri && _backendMateri.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Center(
                        child: Text(
                          'Memuat materi terbaru dari server...',
                          style: GoogleFonts.fredoka(fontSize: 13, color: AppPalette.textMuted),
                        ),
                      ),
                    ),
                  if (_backendMateri.isNotEmpty)
                    ..._backendMateri.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final m = entry.value;
                      final bgColors = [
                        AppPalette.pink,
                        AppPalette.blue,
                        AppPalette.yellow,
                        AppPalette.lavender,
                      ];
                      final accentColors = [
                        AppPalette.accentPink,
                        AppPalette.accentBlue,
                        AppPalette.accentYellow,
                        AppPalette.accentLavender,
                      ];
                      final icons = [
                        'images/icons/MengenalBilangan.png',
                        'images/icons/PenjumlahanPengurangan.png',
                        'images/icons/BentukGeometri.png',
                        'images/icons/Materi.png',
                      ];
                      final progressVal = _nilaiPersen(m.judul);
                      final progressText = _labelPersen(m.judul);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _buildMateriItemCard(
                          bgColor: bgColors[idx % bgColors.length],
                          iconWidget: Image.asset(
                            icons[idx % icons.length],
                            width: 36,
                            height: 36,
                            fit: BoxFit.contain,
                          ),
                          title: m.judul,
                          progressValue: progressVal,
                          progressLabel: progressText,
                          accentColor: accentColors[idx % accentColors.length],
                          onTap: () => _openMateriDetail(context, m),
                        ),
                      );
                    }),
                  if (_backendMateri.isEmpty) ...[
                  _buildMateriItemCard(
                    bgColor: AppPalette.pink,
                    iconWidget: Image.asset(
                      'images/icons/MengenalBilangan.png',
                      width: 36,
                      height: 36,
                      fit: BoxFit.contain,
                    ),
                    title: 'Mengenal Bilangan',
                    progressValue: _nilaiPersen('Mengenal Bilangan'),
                    progressLabel: _labelPersen('Mengenal Bilangan'),
                    accentColor: AppPalette.accentPink,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => MengenalBilanganDetailScreen(userName: userName),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                  _buildMateriItemCard(
                    bgColor: AppPalette.blue,
                    iconWidget: Image.asset(
                      'images/icons/PenjumlahanPengurangan.png',
                      width: 36,
                      height: 36,
                      fit: BoxFit.contain,
                    ),
                    title: 'Penjumlahan & Pengurangan',
                    progressValue: _nilaiPersen('Penjumlahan & Pengurangan'),
                    progressLabel: _labelPersen('Penjumlahan & Pengurangan'),
                    accentColor: AppPalette.accentBlue,
                    onTap: () => _bukaMateriBawaan(
                      'Penjumlahan & Pengurangan',
                      'Belajar menambah dan mengurangi bilangan dengan cara yang mudah dan menyenangkan.',
                    ),
                  ),
                  const SizedBox(height: 14),
                  _buildMateriItemCard(
                    bgColor: AppPalette.yellow,
                    iconWidget: Image.asset(
                      'images/icons/BentukGeometri.png',
                      width: 36,
                      height: 36,
                      fit: BoxFit.contain,
                    ),
                    title: 'Bentuk Geometri',
                    progressValue: _nilaiPersen('Bentuk Geometri'),
                    progressLabel: _labelPersen('Bentuk Geometri'),
                    accentColor: AppPalette.accentYellow,
                    onTap: () => _bukaMateriBawaan(
                      'Bentuk Geometri',
                      'Mengenal bentuk-bentuk dasar seperti persegi, segitiga, lingkaran, dan persegi panjang.',
                    ),
                  ),
                  const SizedBox(height: 14),
                  _buildMateriItemCard(
                    bgColor: AppPalette.lavender,
                    iconWidget: SizedBox(
                      width: 36,
                      height: 36,
                      child: Stack(
                        children: [
                          Positioned(
                            left: 2,
                            bottom: 4,
                            child: Container(
                              width: 14,
                              height: 14,
                              decoration: const BoxDecoration(
                                color: Color(0xFFF5A623),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          Positioned(
                            right: 4,
                            top: 2,
                            child: Container(
                              width: 22,
                              height: 22,
                              decoration: const BoxDecoration(
                                color: Color(0xFF8A6FE8),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    title: 'Perbandingan Ukuran',
                    progressValue: _nilaiPersen('Perbandingan Ukuran'),
                    progressLabel: _labelPersen('Perbandingan Ukuran'),
                    accentColor: AppPalette.accentLavender,
                    onTap: () => _bukaMateriBawaan(
                      'Perbandingan Ukuran',
                      'Membandingkan benda: mana yang lebih panjang, lebih pendek, lebih besar, atau lebih kecil.',
                    ),
                  ),
                  ],
                  const SizedBox(height: 24),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Image.asset(
                        'images/icons/Bintang.png',
                        width: 82,
                        height: 82,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withAlpha(8),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Text(
                            'Pilih materi yang mau kamu pelajari hari ini!',
                            style: GoogleFonts.fredoka(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppPalette.textDark,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMateriItemCard({
    required Color bgColor,
    required Widget iconWidget,
    required String title,
    required double progressValue,
    required String progressLabel,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(child: iconWidget),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.fredoka(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppPalette.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: progressValue,
                          minHeight: 8,
                          backgroundColor: Colors.white,
                          valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        progressLabel,
                        style: GoogleFonts.fredoka(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppPalette.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    'Mulai',
                    style: GoogleFonts.fredoka(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 3.0 DETAIL MATERI DINAMIS (DARI DATABASE MYSQL ADMIN)
// ==========================================
class DynamicMateriDetailScreen extends StatefulWidget {
  final String userName;
  final MateriModel materi;

  const DynamicMateriDetailScreen({
    super.key,
    required this.userName,
    required this.materi,
  });

  @override
  State<DynamicMateriDetailScreen> createState() => _DynamicMateriDetailScreenState();
}

class _DynamicMateriDetailScreenState extends State<DynamicMateriDetailScreen> {
  List<SoalModel> _relatedSoal = [];
  bool _loadingSoal = true;

  @override
  void initState() {
    super.initState();
    // Dibuka = dipelajari (ditunda sampai layar selesai dibangun).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ProgressStore.instance.markDipelajari(widget.materi.judul);
    });
    _loadRelatedSoal();
  }

  Future<void> _loadRelatedSoal() async {
    try {
      final list = await ApiService.fetchSoal(materiId: widget.materi.id);
      if (mounted) {
        setState(() {
          _relatedSoal = list;
          _loadingSoal = false;
        });
        return;
      }
    } catch (_) {
      // Abaikan jika gagal memuat contoh soal
    }
    if (mounted) {
      setState(() => _loadingSoal = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.cream,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(12),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Color(0xFF8A6FE8),
                          size: 18,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 56.0),
                    child: Text(
                      widget.materi.judul,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.fredoka(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppPalette.textDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(10),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            widget.materi.judul,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.fredoka(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF7E57C2),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            widget.materi.deskripsi,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.fredoka(
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                              color: AppPalette.textDark,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (_loadingSoal)
                      Text(
                        'Memuat contoh soal...',
                        style: GoogleFonts.fredoka(fontSize: 14, color: AppPalette.textMuted),
                      ),
                    if (!_loadingSoal && _relatedSoal.isNotEmpty) ...[
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Contoh Soal & Jawaban:',
                          style: GoogleFonts.fredoka(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppPalette.textDark,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      ..._relatedSoal.map(
                        (s) => Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                          decoration: BoxDecoration(
                            color: AppPalette.yellow,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Soal: ${s.pertanyaan}',
                                style: GoogleFonts.fredoka(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppPalette.textDark,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Jawaban: ${s.jawaban}',
                                style: GoogleFonts.fredoka(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF7E57C2),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    SizedBox(
                      width: 190,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3E9BE5),
                          foregroundColor: Colors.white,
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SpinGameScreen(
                                userName: widget.userName,
                                materiId: widget.materi.id,
                              ),
                            ),
                          );
                        },
                        child: Text(
                          'Mulai Quiz',
                          style: GoogleFonts.fredoka(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 3.1 DETAIL MATERI: MENGENAL BILANGAN (3 Halaman Sesuai Gambar 1, 2, 3)
// ==========================================
class MengenalBilanganDetailScreen extends StatefulWidget {
  final String userName;
  final String? customDescription;
  const MengenalBilanganDetailScreen({
    super.key,
    required this.userName,
    this.customDescription,
  });

  @override
  State<MengenalBilanganDetailScreen> createState() => _MengenalBilanganDetailScreenState();
}

class _MengenalBilanganDetailScreenState extends State<MengenalBilanganDetailScreen> {
  int _currentPage = 0; // 0: Halaman 1, 1: Halaman 2, 2: Halaman 3

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.cream,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar: Back Button & Two-Line Title "Mengenal Bilangan"
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(12),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Color(0xFF8A6FE8),
                          size: 18,
                        ),
                        onPressed: () {
                          if (_currentPage > 0) {
                            setState(() => _currentPage--);
                          } else {
                            Navigator.pop(context);
                          }
                        },
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Mengenal',
                        style: GoogleFonts.fredoka(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppPalette.textDark,
                          height: 1.1,
                        ),
                      ),
                      Text(
                        'Bilangan',
                        style: GoogleFonts.fredoka(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppPalette.textDark,
                          height: 1.1,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Progress Bar and Page Indicator
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: (_currentPage + 1) / 3,
                      minHeight: 8,
                      backgroundColor: const Color(0xFFEFEFEF),
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF8A6FE8)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Halaman ${_currentPage + 1} dari 3',
                    style: GoogleFonts.fredoka(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppPalette.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Scrollable Page Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                child: Column(
                  children: [
                    if (_currentPage == 0) _buildPage1(),
                    if (_currentPage == 1) _buildPage2(),
                    if (_currentPage == 2) _buildPage3(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- HALAMAN 1 (Gambar 1) ---
  Widget _buildPage1() {
    return Column(
      children: [
        // Top Visual Card: 456 = 400 ratusan + 50 puluhan + 6 satuan
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(10),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                '456',
                style: GoogleFonts.fredoka(
                  fontSize: 44,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF7E57C2),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '=',
                    style: GoogleFonts.fredoka(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF7E57C2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // 400 ratusan
                  _buildDecompositionBox(
                    bgColor: const Color(0xFFFDE8EF),
                    numberText: '400',
                    numberColor: const Color(0xFFC23E72),
                    labelText: 'ratusan',
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '+',
                    style: GoogleFonts.fredoka(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF7E57C2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // 50 puluhan
                  _buildDecompositionBox(
                    bgColor: const Color(0xFFDBF2FC),
                    numberText: '50',
                    numberColor: const Color(0xFF2E82C2),
                    labelText: 'puluhan',
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '+',
                    style: GoogleFonts.fredoka(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF7E57C2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // 6 satuan
                  _buildDecompositionBox(
                    bgColor: const Color(0xFFFEF4CD),
                    numberText: '6',
                    numberColor: const Color(0xFFD1981E),
                    labelText: 'satuan',
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Explanation Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(8),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Text(
            'Bilangan 456 bisa diuraikan jadi 4 ratusan (400) , 5 puluhan (50) , dan 6 satuan (6) . Perhatikan baik-baik ya!',
            textAlign: TextAlign.center,
            style: GoogleFonts.fredoka(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: AppPalette.textDark,
              height: 1.45,
            ),
          ),
        ),
        const SizedBox(height: 36),

        // Bottom Button: Lanjut
        SizedBox(
          width: 190,
          height: 50,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF8A6FE8),
              foregroundColor: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
            onPressed: () {
              setState(() => _currentPage = 1);
            },
            child: Text(
              'Lanjut',
              style: GoogleFonts.fredoka(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // --- HALAMAN 2 (Gambar 2) ---
  Widget _buildPage2() {
    return Column(
      children: [
        // Top Visual Card: 245 > 198
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(10),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // 245 (2 ratusan)
                  Container(
                    width: 96,
                    height: 80,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDE8EF),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '245',
                          style: GoogleFonts.fredoka(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFC23E72),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '2 ratusan',
                          style: GoogleFonts.fredoka(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppPalette.textDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  // Circle >
                  Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(
                      color: Color(0xFF8A6FE8),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '>',
                        style: GoogleFonts.fredoka(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  // 198 (1 ratusan)
                  Container(
                    width: 96,
                    height: 80,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDE8EF),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '198',
                          style: GoogleFonts.fredoka(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFC23E72),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '1 ratusan',
                          style: GoogleFonts.fredoka(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppPalette.textDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Pill: Lihat ratusannya dulu
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFEDE7F6),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Lihat ratusannya dulu',
                  style: GoogleFonts.fredoka(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF8A6FE8),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Explanation Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(8),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Text(
            'Bilangan 245 lebih besar daripada 198. Untuk membandingkan bilangan, kita bisa melihat angka dari tempat terbesar terlebih dahulu, yaitu ratusan. Karena 2 ratusan lebih besar dari 1 ratusan, maka 245 lebih besar dari 198.',
            textAlign: TextAlign.center,
            style: GoogleFonts.fredoka(
              fontSize: 15,
              fontWeight: FontWeight.w400,
              color: AppPalette.textDark,
              height: 1.45,
            ),
          ),
        ),
        const SizedBox(height: 28),

        // Bottom Buttons: Sebelumnya & Lanjut
        SizedBox(
          width: 190,
          height: 48,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFFD3C5F8), width: 1.8),
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            onPressed: () {
              setState(() => _currentPage = 0);
            },
            child: Text(
              'Sebelumnya',
              style: GoogleFonts.fredoka(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF8A6FE8),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: 190,
          height: 50,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF8A6FE8),
              foregroundColor: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
            onPressed: () {
              setState(() => _currentPage = 2);
              ProgressStore.instance.markDipelajari('Mengenal Bilangan');
            },
            child: Text(
              'Lanjut',
              style: GoogleFonts.fredoka(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // --- HALAMAN 3 (Gambar 3) ---
  Widget _buildPage3() {
    return Column(
      children: [
        // Top Visual Card: 54, 62, 76, 85 with gradient bar
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(10),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildCircleNumber(numberText: '54', bgColor: const Color(0xFFFDE8EF), textColor: const Color(0xFFC23E72)),
                  _buildCircleNumber(numberText: '62', bgColor: const Color(0xFFFEF4CD), textColor: const Color(0xFFD1981E)),
                  _buildCircleNumber(numberText: '76', bgColor: const Color(0xFFE8E0FA), textColor: const Color(0xFF7E57C2)),
                  _buildCircleNumber(numberText: '85', bgColor: const Color(0xFFDBF2FC), textColor: const Color(0xFF2E82C2)),
                ],
              ),
              const SizedBox(height: 20),
              // Gradient Line: terkecil -> terbesar
              Row(
                children: [
                  Text(
                    'terkecil',
                    style: GoogleFonts.fredoka(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppPalette.textDark,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      height: 6,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(3),
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFFA3B8), Color(0xFF8A6FE8)],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'terbesar',
                    style: GoogleFonts.fredoka(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppPalette.textDark,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Explanation Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(8),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Text(
            (widget.customDescription != null && widget.customDescription!.trim().isNotEmpty)
                ? widget.customDescription!
                : 'Bilangan dapat diurutkan dari yang terkecil hingga terbesar dengan membandingkan nilai tempatnya. Bilangan dengan ratusan yang lebih kecil diletakkan lebih dahulu. Jadi, urutan bilangan dari yang terkecil adalah 54, 62, 76, kemudian 85.',
            textAlign: TextAlign.center,
            style: GoogleFonts.fredoka(
              fontSize: 15,
              fontWeight: FontWeight.w400,
              color: AppPalette.textDark,
              height: 1.45,
            ),
          ),
        ),
        const SizedBox(height: 28),

        // Bottom Buttons: Sebelumnya & Mulai Quiz
        SizedBox(
          width: 190,
          height: 48,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFFD3C5F8), width: 1.8),
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            onPressed: () {
              setState(() => _currentPage = 1);
            },
            child: Text(
              'Sebelumnya',
              style: GoogleFonts.fredoka(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF8A6FE8),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: 190,
          height: 50,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3E9BE5), // Blue button as shown in Gambar 3
              foregroundColor: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
            onPressed: () {
              ProgressStore.instance.markDipelajari('Mengenal Bilangan');
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SpinGameScreen(userName: widget.userName),
                ),
              );
            },
            child: Text(
              'Mulai Quiz',
              style: GoogleFonts.fredoka(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDecompositionBox({
    required Color bgColor,
    required String numberText,
    required Color numberColor,
    required String labelText,
  }) {
    return Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            numberText,
            style: GoogleFonts.fredoka(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: numberColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            labelText,
            style: GoogleFonts.fredoka(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppPalette.textDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCircleNumber({
    required String numberText,
    required Color bgColor,
    required Color textColor,
  }) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          numberText,
          style: GoogleFonts.fredoka(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
      ),
    );
  }
}


// ==========================================
// 4. QUIZ GAME MENU SCREEN (Gambar 1 dari upload baru)
// ==========================================
class QuizGameMenuScreen extends StatelessWidget {
  final String userName;
  const QuizGameMenuScreen({super.key, required this.userName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.cream,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(12),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Color(0xFF8A6FE8),
                          size: 18,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                  Text(
                    'Quiz Game',
                    style: GoogleFonts.fredoka(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: AppPalette.textDark,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                child: Column(
                  children: [
                    Expanded(
                      child: GridView.count(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 0.85,
                        children: [
                          // 1. Spin Game
                          _buildGridCard(
                            bgColor: AppPalette.pink,
                            iconWidget: _buildWheelIcon(),
                            title: 'Spin Game',
                            buttonColor: AppPalette.accentPink,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => SpinGameScreen(userName: userName),
                                ),
                              );
                            },
                          ),
                          // 2. Menjodohkan
                          _buildGridCard(
                            bgColor: AppPalette.lavender,
                            iconWidget: _buildMatchingIcon(),
                            title: 'Menjodohkan',
                            buttonColor: AppPalette.accentLavender,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => MenjodohkanScreen(userName: userName),
                                ),
                              );
                            },
                          ),
                          // 3. Flash Card
                          _buildGridCard(
                            bgColor: AppPalette.blue,
                            iconWidget: _buildFlashCardIcon(),
                            title: 'Flash Card',
                            buttonColor: AppPalette.accentBlue,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => FlashCardScreen(userName: userName),
                                ),
                              );
                            },
                          ),
                          // 4. Hasil Quiz
                          _buildGridCard(
                            bgColor: AppPalette.yellow,
                            iconWidget: _buildResultIcon(),
                            title: 'Hasil Quiz',
                            buttonColor: AppPalette.accentYellow,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => HasilQuizScreen.progress(userName: userName),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    // Bottom Mascot banner
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Image.asset(
                          'images/icons/Bintang.png',
                          width: 82,
                          height: 82,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withAlpha(8),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Text(
                              'Ayo pilih satu permainan!',
                              style: GoogleFonts.fredoka(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppPalette.textDark,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridCard({
    required Color bgColor,
    required Widget iconWidget,
    required String title,
    required Color buttonColor,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: 58, child: Center(child: iconWidget)),
                const SizedBox(height: 10),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.fredoka(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppPalette.textDark,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: buttonColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWheelIcon() {
    return SizedBox(
      width: 54,
      height: 54,
      child: CustomPaint(
        painter: WheelMiniPainter(),
      ),
    );
  }

  Widget _buildMatchingIcon() {
    return SizedBox(
      width: 60,
      height: 40,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 0,
            child: Container(
              width: 26,
              height: 32,
              decoration: BoxDecoration(
                color: const Color(0xFFFFB6C1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 0,
            child: Container(
              width: 26,
              height: 32,
              decoration: BoxDecoration(
                color: const Color(0xFFB8A2F8),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
          Container(
            width: 22,
            height: 2.5,
            color: const Color(0xFF8A6FE8),
          ),
        ],
      ),
    );
  }

  Widget _buildFlashCardIcon() {
    return SizedBox(
      width: 50,
      height: 48,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 4,
            child: Container(
              width: 36,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFBBE5FB),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          Positioned(
            right: 2,
            top: 0,
            child: Container(
              width: 36,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF099),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Center(
                child: Text(
                  '?',
                  style: GoogleFonts.fredoka(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF56CCF2),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultIcon() {
    return SizedBox(
      width: 48,
      height: 52,
      child: Stack(
        children: [
          Container(
            width: 40,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFFFCC66), width: 2),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_rounded, size: 14, color: Color(0xFF26A69A)),
                Icon(Icons.check_rounded, size: 14, color: Color(0xFF26A69A)),
              ],
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 22,
              height: 22,
              decoration: const BoxDecoration(
                color: Color(0xFFFFB6C1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.star_rounded, color: Colors.white, size: 16),
            ),
          ),
        ],
      ),
    );
  }
}

class WheelMiniPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final colors = [
      const Color(0xFFB8A2F8),
      const Color(0xFFFFA3B8),
      const Color(0xFFFFA962),
      const Color(0xFFFFD600),
      const Color(0xFF24D3A7),
      const Color(0xFF56CCF2),
    ];

    const sweep = (2 * math.pi) / 6;
    for (int i = 0; i < 6; i++) {
      final paint = Paint()..color = colors[i];
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        i * sweep - (math.pi / 2),
        sweep,
        true,
        paint,
      );
    }

    final hubPaint = Paint()..color = Colors.white;
    canvas.drawCircle(center, radius * 0.35, hubPaint);

    final pointerPaint = Paint()..color = const Color(0xFFFF6E2E);
    final path = Path()
      ..moveTo(center.dx, 0)
      ..lineTo(center.dx - 4, -6)
      ..lineTo(center.dx + 4, -6)
      ..close();
    canvas.drawPath(path, pointerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ==========================================
// 5. SPIN GAME SCREEN (Gambar 2 dari upload baru)
// ==========================================
class SpinGameScreen extends StatefulWidget {
  final String userName;
  final int? materiId;
  const SpinGameScreen({super.key, required this.userName, this.materiId});

  @override
  State<SpinGameScreen> createState() => _SpinGameScreenState();
}

class _SpinGameScreenState extends State<SpinGameScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _spinController;
  late Animation<double> _spinAnimation;

  double _currentAngle = 0.0;
  bool _isSpinning = false;

  final TextEditingController _answerController = TextEditingController();

  final List<Map<String, dynamic>> _wheelQuestions = [
    {'color': const Color(0xFFB8A2F8), 'name': 'Ungu', 'question': '45 + 32 = ...?', 'answer': '77'},
    {'color': const Color(0xFFFFA3B8), 'name': 'Pink', 'question': '75 + 63 = ...?', 'answer': '138'},
    {'color': const Color(0xFFFFA962), 'name': 'Oranye', 'question': '84 - 29 = ...?', 'answer': '55'},
    {'color': const Color(0xFFFFD600), 'name': 'Kuning', 'question': '58 + 36 = ...?', 'answer': '94'},
    {'color': const Color(0xFF24D3A7), 'name': 'Hijau', 'question': '95 - 48 = ...?', 'answer': '47'},
    {'color': const Color(0xFF56CCF2), 'name': 'Biru', 'question': '67 - 25 = ...?', 'answer': '42'},
  ];

  int _selectedColorIndex = 1; // Default to pink: 75 + 63 = ...?

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );
    _loadSoalFromBackend();
  }

  Future<void> _loadSoalFromBackend() async {
    try {
      final allSoal = await ApiService.fetchSoal();
      final prioritized = widget.materiId != null
          ? [
              ...allSoal.where((s) => s.materiId == widget.materiId),
              ...allSoal.where((s) => s.materiId != widget.materiId),
            ]
          : allSoal;
      if (mounted && prioritized.isNotEmpty) {
        setState(() {
          for (int i = 0; i < prioritized.length && i < _wheelQuestions.length; i++) {
            _wheelQuestions[i]['question'] = prioritized[i].pertanyaan;
            _wheelQuestions[i]['answer'] = prioritized[i].jawaban;
          }
        });
      }
    } catch (_) {
      // Gunakan soal default bila server offline
    }
  }

  @override
  void dispose() {
    _spinController.dispose();
    _answerController.dispose();
    super.dispose();
  }

  void _spinWheel() {
    if (_isSpinning) return;

    setState(() {
      _isSpinning = true;
    });

    final random = math.Random();
    final targetIndex = random.nextInt(_wheelQuestions.length);
    // 6 segments, each is 60 deg (pi/3)
    const segmentAngle = 2 * math.pi / 6;
    // Calculate final angle to land targetIndex at top pointer
    final extraRotations = (4 + random.nextInt(3)) * 2 * math.pi;
    final targetAngle = extraRotations + (targetIndex * segmentAngle) + (segmentAngle / 2);

    _spinAnimation = Tween<double>(begin: _currentAngle, end: _currentAngle + targetAngle).animate(
      CurvedAnimation(parent: _spinController, curve: Curves.decelerate),
    );

    _spinController.forward(from: 0.0).then((_) {
      setState(() {
        _currentAngle = (_currentAngle + targetAngle) % (2 * math.pi);
        _selectedColorIndex = targetIndex;
        _isSpinning = false;
      });
    });
  }

  void _resetInput() {
    setState(() {
      _answerController.clear();
    });
  }

  void _isiJawaban(String teks) {
    _answerController.value = TextEditingValue(
      text: teks,
      selection: TextSelection.collapsed(offset: teks.length),
    );
  }

  void _tekanAngka(String angka) {
    if (_answerController.text.length >= 40) return;
    _isiJawaban(_answerController.text + angka);
  }

  void _hapusAngka() {
    final teks = _answerController.text;
    if (teks.isEmpty) return;
    _isiJawaban(teks.substring(0, teks.length - 1));
  }

  /// Tombol Cek: tampilkan bintang "Benar" atau silang "Salah".
  /// Nilai akhir tetap dihitung di akhir rangkaian game dan dilihat di skor.
  Future<void> _cekJawaban() async {
    final input = _answerController.text.trim();
    if (input.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi jawabanmu dulu ya')),
      );
      return;
    }
    final expected =
        (_wheelQuestions[_selectedColorIndex]['answer'] ?? '').toString().trim().toLowerCase();
    await _tampilkanUmpanBalik(context, input.toLowerCase() == expected);
  }

  Widget _tombolKeypad(
    String label,
    VoidCallback onTap, {
    Color warna = Colors.white,
    Color teks = const Color(0xFF3A2A22),
  }) {
    return Material(
      color: warna,
      elevation: 3,
      shadowColor: Colors.black38,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: SizedBox(
          height: 46,
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.fredoka(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: teks,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tombolAngka(String angka) => _tombolKeypad(angka, () => _tekanAngka(angka));

  @override
  Widget build(BuildContext context) {
    final currentQ = _wheelQuestions[_selectedColorIndex];

    return Scaffold(
      backgroundColor: AppPalette.cream,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(12),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Color(0xFF8A6FE8),
                          size: 18,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                  Text(
                    'Spin Game',
                    style: GoogleFonts.fredoka(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: AppPalette.textDark,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Column(
                  children: [
                    Text(
                      'Putar roda, lalu ketik jawabanmu!',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.fredoka(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppPalette.textDark,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // WHEEL OF FORTUNE
                    SizedBox(
                      width: 250,
                      height: 250,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          AnimatedBuilder(
                            animation: _spinController,
                            builder: (context, child) {
                              final angle = _isSpinning ? _spinAnimation.value : _currentAngle;
                              return Transform.rotate(
                                angle: angle,
                                child: CustomPaint(
                                  size: const Size(240, 240),
                                  painter: BigWheelPainter(),
                                ),
                              );
                            },
                          ),
                          // Pointer Triangle at Top
                          Positioned(
                            top: 0,
                            child: CustomPaint(
                              size: const Size(28, 28),
                              painter: PointerPainter(),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Button: Putar
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFA756),
                        foregroundColor: Colors.white,
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
                      ),
                      onPressed: _isSpinning ? null : _spinWheel,
                      child: Text(
                        'Putar',
                        style: GoogleFonts.fredoka(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Soal Card
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(10),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Text(
                        currentQ['question'] as String,
                        style: GoogleFonts.fredoka(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: AppPalette.textDark,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Kolom jawaban: bisa diketik (huruf dan angka) lewat keyboard
                    // HP/laptop, atau memakai keypad angka di bawahnya.
                    Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(maxWidth: 340),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFF8A6FE8), width: 2),
                      ),
                      child: TextField(
                        controller: _answerController,
                        keyboardType: TextInputType.text,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _cekJawaban(),
                        style: GoogleFonts.fredoka(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppPalette.textDark,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Ketik jawabanmu di sini',
                          hintStyle: GoogleFonts.fredoka(
                            fontSize: 15,
                            color: AppPalette.textHint,
                          ),
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Keypad angka: 1-9, Hapus, 0, Cek
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 340),
                      child: Column(
                        children: [
                          for (final baris in const [
                            ['1', '2', '3'],
                            ['4', '5', '6'],
                            ['7', '8', '9'],
                          ])
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                children: [
                                  for (int i = 0; i < baris.length; i++) ...[
                                    if (i > 0) const SizedBox(width: 10),
                                    Expanded(child: _tombolAngka(baris[i])),
                                  ],
                                ],
                              ),
                            ),
                          Row(
                            children: [
                              Expanded(
                                child: _tombolKeypad(
                                  'Hapus',
                                  _hapusAngka,
                                  warna: const Color(0xFFFFD9E2),
                                  teks: const Color(0xFFD32F4F),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(child: _tombolAngka('0')),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _tombolKeypad(
                                  'Cek',
                                  _cekJawaban,
                                  warna: const Color(0xFF7FCB8F),
                                  teks: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Action buttons: Ulangi & Lanjut
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFFD3C5F8), width: 1.8),
                              backgroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: _resetInput,
                            child: Text(
                              'Ulangi',
                              style: GoogleFonts.fredoka(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF8A6FE8),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF8A6FE8),
                              foregroundColor: Colors.white,
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: () {
                              final expected = (currentQ['answer'] ?? '').toString().trim().toLowerCase();
                              final input = _answerController.text.trim().toLowerCase();
                              final isCorrect = input.isNotEmpty && input == expected;
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => FlashCardScreen(
                                    userName: widget.userName,
                                    initialBenar: isCorrect ? 1 : 0,
                                    initialSalah: isCorrect ? 0 : 1,
                                  ),
                                ),
                              );
                            },
                            child: Text(
                              'Lanjut',
                              style: GoogleFonts.fredoka(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Umpan balik jawaban: bintang timbul + "Benar!" atau tanda silang + "Salah".
Future<void> _tampilkanUmpanBalik(BuildContext context, bool benar) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 28, 28, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.3, end: 1.0),
              duration: const Duration(milliseconds: 600),
              curve: Curves.elasticOut,
              builder: (context, nilai, anak) =>
                  Transform.scale(scale: nilai, child: anak),
              child: benar
                  ? Image.asset('images/icons/Bintang.png', width: 96, height: 96)
                  : Container(
                      width: 84,
                      height: 84,
                      decoration: const BoxDecoration(
                        color: Color(0xFFEC407A),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close_rounded, color: Colors.white, size: 52),
                    ),
            ),
            const SizedBox(height: 16),
            Text(
              benar ? 'Benar!' : 'Salah',
              style: GoogleFonts.fredoka(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: benar ? const Color(0xFF3DA66A) : const Color(0xFFEC407A),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8A6FE8),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(
                  'OK',
                  style: GoogleFonts.fredoka(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class BigWheelPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final colors = [
      const Color(0xFFB8A2F8),
      const Color(0xFFFFA3B8),
      const Color(0xFFFFA962),
      const Color(0xFFFFD600),
      const Color(0xFF24D3A7),
      const Color(0xFF56CCF2),
    ];

    const sweep = (2 * math.pi) / 6;
    for (int i = 0; i < 6; i++) {
      final paint = Paint()..color = colors[i];
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        i * sweep - (math.pi / 2),
        sweep,
        true,
        paint,
      );
    }

    final hubPaint = Paint()..color = Colors.white;
    canvas.drawCircle(center, radius * 0.28, hubPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class PointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFFFF5722);
    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(0, 0)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ==========================================
// 6. FLASH CARD SCREEN (Gambar 3 dari upload baru)
// ==========================================
class FlashCardScreen extends StatefulWidget {
  final String userName;
  final int initialBenar;
  final int initialSalah;
  const FlashCardScreen({
    super.key,
    required this.userName,
    this.initialBenar = 0,
    this.initialSalah = 0,
  });

  @override
  State<FlashCardScreen> createState() => _FlashCardScreenState();
}

class _FlashCardScreenState extends State<FlashCardScreen> {
  final TextEditingController _answerController = TextEditingController();
  String _questionText = '75 + 63 = ...?';
  String _expectedAnswer = '138';

  @override
  void initState() {
    super.initState();
    _loadFlashCardSoal();
  }

  Future<void> _loadFlashCardSoal() async {
    try {
      final list = await ApiService.fetchSoal();
      if (mounted && list.isNotEmpty) {
        final item = list.length > 3 ? list[3] : list.first;
        setState(() {
          _questionText = item.pertanyaan;
          _expectedAnswer = item.jawaban;
        });
      }
    } catch (_) {
      // Gunakan soal default bila server offline
    }
  }

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  void _resetInput() {
    setState(() {
      _answerController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.cream,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(12),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Color(0xFF8A6FE8),
                          size: 18,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                  Text(
                    'Flash Card',
                    style: GoogleFonts.fredoka(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: AppPalette.textDark,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Column(
                  children: [
                    const SizedBox(height: 12),
                    // BIG FLASH CARD (Pink)
                    Container(
                      width: double.infinity,
                      height: 250,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFB8C6),
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(12),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Text(
                            _questionText,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.fredoka(
                              fontSize: 30,
                              fontWeight: FontWeight.w700,
                              color: AppPalette.textDark,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Question prompt
                    Text(
                      'Berapa hasil penjumlahan ini?',
                      style: GoogleFonts.fredoka(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppPalette.textDark,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Input Field
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(8),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _answerController,
                        style: GoogleFonts.fredoka(
                          fontSize: 15,
                          color: AppPalette.textDark,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Masukkan jawabanmu di sini',
                          hintStyle: GoogleFonts.fredoka(
                            color: AppPalette.textHint,
                            fontSize: 14,
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 48),

                    // Action buttons: Ulangi & Lanjut
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFFD3C5F8), width: 1.8),
                              backgroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: _resetInput,
                            child: Text(
                              'Ulangi',
                              style: GoogleFonts.fredoka(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF8A6FE8),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF8A6FE8),
                              foregroundColor: Colors.white,
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: () {
                              final input = _answerController.text.trim().toLowerCase();
                              final expected = _expectedAnswer.trim().toLowerCase();
                              final isCorrect = input.isNotEmpty && input == expected;
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => MenjodohkanScreen(
                                    userName: widget.userName,
                                    initialBenar: widget.initialBenar + (isCorrect ? 1 : 0),
                                    initialSalah: widget.initialSalah + (isCorrect ? 0 : 1),
                                  ),
                                ),
                              );
                            },
                            child: Text(
                              'Lanjut',
                              style: GoogleFonts.fredoka(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 7. MENJODOHKAN SCREEN (Gambar 4 dari upload baru)
// ==========================================
class MenjodohkanScreen extends StatefulWidget {
  final String userName;
  final int initialBenar;
  final int initialSalah;
  const MenjodohkanScreen({
    super.key,
    required this.userName,
    this.initialBenar = 0,
    this.initialSalah = 0,
  });

  @override
  State<MenjodohkanScreen> createState() => _MenjodohkanScreenState();
}

class _MenjodohkanScreenState extends State<MenjodohkanScreen> {
  // Left items (soal)
  List<String> _soalList = ['2 + 5', '1 + 5', '3 + 2', '6 + 4'];
  // Right items (jawaban)
  List<String> _jawabanList = ['6', '5', '7', '10'];
  // Kunci pasangan benar: Map<LeftIndex, JawabanString>
  List<String> _kunciJawabanKiri = ['7', '6', '5', '10'];

  // Stored matches: Map<LeftIndex, RightIndex>
  final Map<int, int> _matches = {};

  int? _selectedLeftIndex;
  int? _selectedRightIndex;

  @override
  void initState() {
    super.initState();
    _loadMenjodohkanSoal();
  }

  Future<void> _loadMenjodohkanSoal() async {
    try {
      final list = await ApiService.fetchSoal();
      if (mounted && list.length >= 4) {
        final picked = list.take(4).toList();
        final soal = picked.map((s) => s.pertanyaan).toList();
        final kunci = picked.map((s) => s.jawaban).toList();
        final kanan = [kunci[1], kunci[2], kunci[0], kunci[3]];
        setState(() {
          _soalList = soal;
          _kunciJawabanKiri = kunci;
          _jawabanList = kanan;
        });
      }
    } catch (_) {
      // Gunakan soal default bila server offline
    }
  }

  void _onLeftTap(int leftIndex) {
    setState(() {
      if (_selectedRightIndex != null) {
        // Pairing directly if right was selected first
        _matches[leftIndex] = _selectedRightIndex!;
        _selectedRightIndex = null;
        _selectedLeftIndex = null;
      } else if (_selectedLeftIndex == leftIndex) {
        // Toggle unselect
        _selectedLeftIndex = null;
      } else {
        _selectedLeftIndex = leftIndex;
      }
    });
  }

  void _onRightTap(int rightIndex) {
    setState(() {
      if (_selectedLeftIndex != null) {
        // Pairing directly if left was selected first
        _matches[_selectedLeftIndex!] = rightIndex;
        _selectedLeftIndex = null;
        _selectedRightIndex = null;
      } else if (_selectedRightIndex == rightIndex) {
        // Toggle unselect
        _selectedRightIndex = null;
      } else {
        _selectedRightIndex = rightIndex;
      }
    });
  }

  void _resetMatches() {
    setState(() {
      _matches.clear();
      _selectedLeftIndex = null;
      _selectedRightIndex = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.cream,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(12),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Color(0xFF8A6FE8),
                          size: 18,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                  Text(
                    'Menjodohkan',
                    style: GoogleFonts.fredoka(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: AppPalette.textDark,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Text(
                'Hubungkan angka dengan jumlah gambar yang sesuai!',
                textAlign: TextAlign.center,
                style: GoogleFonts.fredoka(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppPalette.textDark,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // MATCHING BOARD WITH INTERACTIVE TALI
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final width = constraints.maxWidth;
                        final height = constraints.maxHeight;
                        final stepY = height / 4;

                        // Middle gap for cord curvature
                        final middleGap = (width > 380) ? 80.0 : 64.0;
                        final colWidth = (width - middleGap) / 2;

                        const dotSize = 22.0;
                        const dotMargin = 8.0;

                        // Exact centers of the dots in Stack coordinates
                        final leftDotX = colWidth - (dotSize / 2);
                        final rightDotX = (width - colWidth) + (dotSize / 2);

                        return Stack(
                          children: [
                            // Two Columns (Soal & Jawaban)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Left Column (Soal)
                                SizedBox(
                                  width: colWidth,
                                  height: height,
                                  child: Column(
                                    children: List.generate(4, (index) {
                                      final isSelected = _selectedLeftIndex == index;
                                      final isMatched = _matches.containsKey(index);

                                      return Expanded(
                                        child: Center(
                                          child: GestureDetector(
                                            behavior: HitTestBehavior.opaque,
                                            onTap: () => _onLeftTap(index),
                                            child: Row(
                                              children: [
                                                Expanded(
                                                  child: _buildTrainCard(
                                                    text: _soalList[index],
                                                    isSelected: isSelected,
                                                  ),
                                                ),
                                                const SizedBox(width: dotMargin),
                                                _buildYellowDot(
                                                  isSelected: isSelected,
                                                  isMatched: isMatched,
                                                  size: dotSize,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      );
                                    }),
                                  ),
                                ),

                                // Right Column (Jawaban)
                                SizedBox(
                                  width: colWidth,
                                  height: height,
                                  child: Column(
                                    children: List.generate(4, (index) {
                                      final isSelected = _selectedRightIndex == index;
                                      final isMatched = _matches.containsValue(index);

                                      return Expanded(
                                        child: Center(
                                          child: GestureDetector(
                                            behavior: HitTestBehavior.opaque,
                                            onTap: () => _onRightTap(index),
                                            child: Row(
                                              children: [
                                                _buildYellowDot(
                                                  isSelected: isSelected,
                                                  isMatched: isMatched,
                                                  size: dotSize,
                                                ),
                                                const SizedBox(width: dotMargin),
                                                Expanded(
                                                  child: _buildTrainCard(
                                                    text: _jawabanList[index],
                                                    isSelected: isSelected,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      );
                                    }),
                                  ),
                                ),
                              ],
                            ),

                            // Foreground Line Painter so rope connects precisely inside the yellow dots
                            Positioned.fill(
                              child: IgnorePointer(
                                child: CustomPaint(
                                  size: Size(width, height),
                                  painter: MatchingTaliPainter(
                                    matches: _matches,
                                    stepY: stepY,
                                    leftDotX: leftDotX,
                                    rightDotX: rightDotX,
                                    selectedLeft: _selectedLeftIndex,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),

            // Action Buttons: Ulangi & Cek Hasil
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFFD3C5F8), width: 1.8),
                            backgroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: _resetMatches,
                          child: Text(
                            'Ulangi',
                            style: GoogleFonts.fredoka(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF8A6FE8),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF8A6FE8),
                            foregroundColor: Colors.white,
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: () {
                            int matchBenar = 0;
                            for (int i = 0; i < 4; i++) {
                              final rightIdx = _matches[i];
                              if (rightIdx != null &&
                                  rightIdx >= 0 &&
                                  rightIdx < _jawabanList.length &&
                                  _jawabanList[rightIdx].trim().toLowerCase() ==
                                      _kunciJawabanKiri[i].trim().toLowerCase()) {
                                matchBenar++;
                              }
                            }
                            final matchSalah = 4 - matchBenar;
                            final totalBenar = widget.initialBenar + matchBenar;
                            final totalSalah = widget.initialSalah + matchSalah;
                            // Simpan hasil ronde ini ke progress belajar siswa.
                            ProgressStore.instance.recordRound(
                              benar: totalBenar,
                              salah: totalSalah,
                            );
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => HasilQuizScreen(
                                  userName: widget.userName,
                                  benarCount: totalBenar,
                                  salahCount: totalSalah,
                                ),
                              ),
                            );
                          },
                          child: Text(
                            'Cek Hasil',
                            style: GoogleFonts.fredoka(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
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
    );
  }

  Widget _buildYellowDot({
    required bool isSelected,
    required bool isMatched,
    required double size,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFFFD600),
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected
              ? const Color(0xFF8A6FE8)
              : (isMatched ? const Color(0xFF704BD8) : Colors.white),
          width: isSelected ? 3.0 : 2.5,
        ),
        boxShadow: [
          BoxShadow(
            color: isSelected
                ? const Color(0xFF8A6FE8).withAlpha(120)
                : Colors.black.withAlpha(25),
            blurRadius: isSelected ? 8 : 4,
            offset: const Offset(0, 1.5),
          ),
        ],
      ),
      child: isMatched
          ? Center(
              child: Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: Color(0xFF704BD8),
                  shape: BoxShape.circle,
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildTrainCard({
    required String text,
    bool isSelected = false,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      height: 70,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF099),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? const Color(0xFF8A6FE8) : const Color(0xFFFFE566),
          width: isSelected ? 2.5 : 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: isSelected
                ? const Color(0xFF8A6FE8).withAlpha(60)
                : Colors.black.withAlpha(12),
            blurRadius: isSelected ? 8 : 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Container(
        margin: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: Text(
            text,
            style: GoogleFonts.fredoka(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppPalette.textDark,
            ),
          ),
        ),
      ),
    );
  }
}

class MatchingTaliPainter extends CustomPainter {
  final Map<int, int> matches;
  final double stepY;
  final double leftDotX;
  final double rightDotX;
  final int? selectedLeft;

  MatchingTaliPainter({
    required this.matches,
    required this.stepY,
    required this.leftDotX,
    required this.rightDotX,
    this.selectedLeft,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final shadowPaint = Paint()
      ..color = const Color(0xFF8A6FE8).withAlpha(50)
      ..strokeWidth = 6.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final ropePaint = Paint()
      ..color = const Color(0xFF8A6FE8)
      ..strokeWidth = 3.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final pinPaint = Paint()
      ..color = const Color(0xFF704BD8)
      ..style = PaintingStyle.fill;

    matches.forEach((leftIdx, rightIdx) {
      final startY = (leftIdx * stepY) + (stepY / 2);
      final endY = (rightIdx * stepY) + (stepY / 2);

      final path = Path();
      path.moveTo(leftDotX, startY);

      if ((startY - endY).abs() < 1.0) {
        // Same row: soft natural catenary sag downward
        final midX = (leftDotX + rightDotX) / 2;
        path.quadraticBezierTo(midX, startY + 8.0, rightDotX, endY);
      } else {
        // Crossing rows: smooth symmetric S-curve
        final dx = rightDotX - leftDotX;
        final c1X = leftDotX + dx * 0.5;
        final c2X = leftDotX + dx * 0.5;
        path.cubicTo(c1X, startY, c2X, endY, rightDotX, endY);
      }

      // Draw shadow and rope
      canvas.drawPath(path, shadowPaint);
      canvas.drawPath(path, ropePaint);

      // Draw socket pins firmly anchoring the rope into the yellow circle centers
      canvas.drawCircle(Offset(leftDotX, startY), 4.5, pinPaint);
      canvas.drawCircle(Offset(rightDotX, endY), 4.5, pinPaint);
    });

    // Optional indicator guide if a left item is selected but not yet paired
    if (selectedLeft != null && !matches.containsKey(selectedLeft)) {
      final startY = (selectedLeft! * stepY) + (stepY / 2);
      final previewPaint = Paint()
        ..color = const Color(0xFF8A6FE8).withAlpha(140)
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      final previewPath = Path();
      previewPath.moveTo(leftDotX, startY);
      previewPath.lineTo(leftDotX + 22.0, startY);
      canvas.drawPath(previewPath, previewPaint);
      canvas.drawCircle(Offset(leftDotX + 22.0, startY), 3.0, previewPaint..style = PaintingStyle.fill);
    }
  }

  @override
  bool shouldRepaint(covariant MatchingTaliPainter oldDelegate) => true;
}
// 8. HASIL QUIZ SCREEN (Gambar 5 dari upload baru)
// ==========================================
class HasilQuizScreen extends StatelessWidget {
  final String userName;
  final int benarCount;
  final int salahCount;
  const HasilQuizScreen({
    super.key,
    required this.userName,
    this.benarCount = 0,
    this.salahCount = 0,
  });

  /// Menampilkan akumulasi progress siswa (dari ProgressStore) untuk menu Progress / Hasil Quiz.
  HasilQuizScreen.progress({super.key, required this.userName})
      : benarCount = ProgressStore.instance.totalBenar,
        salahCount = ProgressStore.instance.totalSalah;

  int get _calculatedScore {
    final total = benarCount + salahCount;
    if (total <= 0) return 0;
    return ((benarCount / total) * 100).round();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.cream,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(12),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Color(0xFF8A6FE8),
                      size: 18,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 3 STARS
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Transform.translate(
                          offset: const Offset(0, 10),
                          child: Image.asset('images/icons/Bintang.png', width: 68, height: 68),
                        ),
                        const SizedBox(width: 8),
                        Image.asset('images/icons/Bintang.png', width: 88, height: 88),
                        const SizedBox(width: 8),
                        Transform.translate(
                          offset: const Offset(0, 10),
                          child: Image.asset('images/icons/Bintang.png', width: 68, height: 68),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Greeting & Title
                    Text(
                      'Kerja Bagus, $userName!',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.fredoka(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: AppPalette.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Skor kamu adalah $_calculatedScore',
                      style: GoogleFonts.fredoka(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppPalette.textMuted,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // CIRCULAR SCORE GAUGE
                    Container(
                      width: 170,
                      height: 170,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFFE4D9FA), Color(0xFFB8A2F8)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(8),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(10),
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$_calculatedScore',
                              style: GoogleFonts.fredoka(
                                fontSize: 46,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF6748D8),
                              ),
                            ),
                            Text(
                              'dari 100',
                              style: GoogleFonts.fredoka(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppPalette.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 36),

                    // STATS CARDS: Benar & Salah
                    Row(
                      children: [
                        // Benar (Blue card)
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDBF2FC),
                              borderRadius: BorderRadius.circular(22),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withAlpha(6),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF42A5F5),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.check_rounded, color: Colors.white, size: 24),
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '$benarCount',
                                      style: GoogleFonts.fredoka(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: AppPalette.textDark,
                                      ),
                                    ),
                                    Text(
                                      'Benar',
                                      style: GoogleFonts.fredoka(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: AppPalette.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),

                        // Salah (Pink card)
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFCDBE6),
                              borderRadius: BorderRadius.circular(22),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withAlpha(6),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFEC407A),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.close_rounded, color: Colors.white, size: 24),
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '$salahCount',
                                      style: GoogleFonts.fredoka(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: AppPalette.textDark,
                                      ),
                                    ),
                                    Text(
                                      'Salah',
                                      style: GoogleFonts.fredoka(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: AppPalette.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),

                    // Action buttons: Ulangi & Selesai
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFFD3C5F8), width: 1.8),
                              backgroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => SpinGameScreen(userName: userName),
                                ),
                              );
                            },
                            child: Text(
                              'Ulangi',
                              style: GoogleFonts.fredoka(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF8A6FE8),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF3E9BE5),
                              foregroundColor: Colors.white,
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: () {
                              Navigator.popUntil(context, (route) => route.isFirst);
                            },
                            child: Text(
                              'Selesai',
                              style: GoogleFonts.fredoka(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 9. TANYA AI SCREEN (7 FITUR LENGKAP & RAMAH ANAK KELAS 3 SD)
// ==========================================
class _AiHistoryEntry {
  final String timestamp;
  final String topicLabel;
  final String topicKey;
  final String userQuestion;
  final String aiSummary;
  final String visualExample;
  final List<String> steps;

  const _AiHistoryEntry({
    required this.timestamp,
    required this.topicLabel,
    required this.topicKey,
    required this.userQuestion,
    required this.aiSummary,
    this.visualExample = '',
    this.steps = const [],
  });
}

class _AiChatMessage {
  final bool isUser;
  final String text;
  final String visualExample;
  final List<String> steps;
  final String hint;
  final String topic;
  final AiPendingQuestion? pendingQuestion;
  final AiInteractiveQuiz? quiz;
  final int? selectedQuizOption;
  final String gamePrompt;
  final List<String> recommendedGames;

  const _AiChatMessage({
    required this.isUser,
    required this.text,
    this.visualExample = '',
    this.steps = const [],
    this.hint = '',
    this.topic = 'perkalian',
    this.pendingQuestion,
    this.quiz,
    this.selectedQuizOption,
    this.gamePrompt = '',
    this.recommendedGames = const [],
  });

  _AiChatMessage copyWith({
    int? selectedQuizOption,
  }) {
    return _AiChatMessage(
      isUser: isUser,
      text: text,
      visualExample: visualExample,
      steps: steps,
      hint: hint,
      topic: topic,
      pendingQuestion: pendingQuestion,
      quiz: quiz,
      selectedQuizOption: selectedQuizOption ?? this.selectedQuizOption,
      gamePrompt: gamePrompt,
      recommendedGames: recommendedGames,
    );
  }
}

class TanyaAIScreen extends StatefulWidget {
  final String userName;
  const TanyaAIScreen({super.key, required this.userName});

  @override
  State<TanyaAIScreen> createState() => _TanyaAIScreenState();
}

class _TanyaAIScreenState extends State<TanyaAIScreen> {
  // Riwayat percakapan disimpan secara statis selama aplikasi berjalan agar anak bisa melihat kembali
  static final List<_AiHistoryEntry> _savedHistory = [];

  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<_AiChatMessage> _messages = [];
  bool _isTyping = false;
  String _selectedTopic = 'perkalian';
  AiPendingQuestion? _activePendingQuestion;

  static const List<Map<String, String>> _topics = [
    {'key': 'perkalian', 'label': 'Perkalian', 'emoji': '✖️'},
    {'key': 'pembagian', 'label': 'Pembagian', 'emoji': '➗'},
    {'key': 'pecahan', 'label': 'Pecahan', 'emoji': '🍕'},
    {'key': 'pengukuran', 'label': 'Pengukuran', 'emoji': '📏'},
    {'key': 'penjumlahan', 'label': 'Penjumlahan', 'emoji': '➕'},
    {'key': 'pengurangan', 'label': 'Pengurangan', 'emoji': '➖'},
    {'key': 'nilai_tempat', 'label': 'Nilai Tempat', 'emoji': '🔢'},
  ];

  String _topicLabelFor(String key) {
    for (final t in _topics) {
      if (t['key'] == key) return '${t['emoji']} ${t['label']}';
    }
    return '✖️ Perkalian';
  }

  @override
  void initState() {
    super.initState();
    _addWelcomeMessage();
  }

  void _addWelcomeMessage() {
    _messages.add(
      _AiChatMessage(
        isUser: false,
        text:
            'Halo ${widget.userName}! 👋 Aku Kak Bintang, AI Tutor Matematikamu di MathVenture!\n\nYuk pilih materi belajar di atas (Perkalian, Pembagian, Pecahan, atau Pengukuran), ketik soalmu untuk kubimbing langkah demi langkah, atau coba Latihan Soal & Kuis Interaktif!',
        visualExample:
            '🍎 Apel untuk Perkalian & Penjumlahan\n🍬 Permen untuk Pembagian\n🍕 Pizza untuk Pecahan\n📏 Penggaris untuk Pengukuran',
        steps: const [
          'Kak Bintang tidak langsung membocorkan jawaban akhir supaya kamu makin pintar menemukan jawabannya sendiri!',
          'Kalau kesulitan menjawab, tekan tombol "💡 Minta Petunjuk (Hint)" kapan saja ya!',
        ],
      ),
    );
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _nowTimeLabel() {
    final now = DateTime.now();
    final h = now.hour.toString().padLeft(2, '0');
    final m = now.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _sendMessage({
    String? presetText,
    String mode = '',
    String? forceTopic,
  }) async {
    final text = (presetText ?? _inputController.text).trim();
    if (text.isEmpty || _isTyping) return;

    if (presetText == null) {
      _inputController.clear();
    }

    final topicToUse = forceTopic ?? _selectedTopic;

    final recentHistory = _messages
        .skip(_messages.length > 6 ? _messages.length - 6 : 0)
        .map((m) => {'role': m.isUser ? 'user' : 'ai', 'text': m.text})
        .toList();

    setState(() {
      if (forceTopic != null) {
        _selectedTopic = forceTopic;
      }
      _messages.add(_AiChatMessage(isUser: true, text: text, topic: topicToUse));
      _isTyping = true;
    });
    _scrollToBottom();

    final aiReply = await ApiService.askAi(
      message: text,
      userName: widget.userName,
      topic: topicToUse,
      mode: mode,
      pendingQuestion: _activePendingQuestion,
      history: recentHistory,
    );

    if (!mounted) return;
    final cleanReply = aiReply.reply.replaceAll('**', '');

    setState(() {
      _isTyping = false;
      if (aiReply.topic.isNotEmpty) {
        _selectedTopic = aiReply.topic;
      }
      _activePendingQuestion = aiReply.pendingQuestion;

      _messages.add(
        _AiChatMessage(
          isUser: false,
          text: cleanReply,
          visualExample: aiReply.visualExample,
          steps: aiReply.steps,
          hint: aiReply.hint,
          topic: aiReply.topic,
          pendingQuestion: aiReply.pendingQuestion,
          quiz: aiReply.quiz,
          gamePrompt: aiReply.gamePrompt,
          recommendedGames: aiReply.recommendedGames,
        ),
      );

      // Simpan ke Riwayat Percakapan (Fitur 7)
      _savedHistory.insert(
        0,
        _AiHistoryEntry(
          timestamp: _nowTimeLabel(),
          topicLabel: _topicLabelFor(_selectedTopic),
          topicKey: _selectedTopic,
          userQuestion: text,
          aiSummary: cleanReply,
          visualExample: aiReply.visualExample,
          steps: aiReply.steps,
        ),
      );
    });
    _scrollToBottom();
  }

  void _onSelectTopic(String topicKey, String topicLabel) {
    setState(() {
      _selectedTopic = topicKey;
    });
    _sendMessage(
      presetText: 'Pilih materi $topicLabel dan jelaskan dengan contoh visual benda sehari-hari!',
      mode: 'topic',
      forceTopic: topicKey,
    );
  }

  void _onSelectQuizOption(int messageIndex, int optionIndex) {
    final msg = _messages[messageIndex];
    if (msg.quiz == null) return;
    setState(() {
      _messages[messageIndex] = msg.copyWith(selectedQuizOption: optionIndex);
    });
  }

  void _showHistorySheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFFDF8F4),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.68,
          minChildSize: 0.45,
          maxChildSize: 0.9,
          builder: (_, scrollCtrl) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.black26,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.history_rounded, color: Color(0xFF8364E8), size: 26),
                          const SizedBox(width: 8),
                          Text(
                            'Riwayat Percakapan',
                            style: GoogleFonts.fredoka(
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
                              color: AppPalette.textDark,
                            ),
                          ),
                        ],
                      ),
                      if (_savedHistory.isNotEmpty)
                        TextButton.icon(
                          onPressed: () {
                            setState(() {
                              _savedHistory.clear();
                            });
                            Navigator.pop(ctx);
                          },
                          icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Colors.redAccent),
                          label: Text(
                            'Hapus',
                            style: GoogleFonts.fredoka(color: Colors.redAccent, fontWeight: FontWeight.w600),
                          ),
                        ),
                    ],
                  ),
                  Text(
                    'Lihat kembali pertanyaan dan materi yang pernah kamu pelajari bersama Kak Bintang:',
                    style: GoogleFonts.fredoka(
                      fontSize: 13.5,
                      color: AppPalette.textMuted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: _savedHistory.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.chat_bubble_outline_rounded,
                                    size: 48, color: Color(0xFFB9A3F8)),
                                const SizedBox(height: 10),
                                Text(
                                  'Belum ada riwayat percakapan.\nYuk pilih materi atau tanya soal ke Kak Bintang!',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.fredoka(
                                    fontSize: 15,
                                    color: AppPalette.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            controller: scrollCtrl,
                            itemCount: _savedHistory.length,
                            itemBuilder: (_, i) {
                              final item = _savedHistory[i];
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(color: const Color(0xFFE4D9FA), width: 1.4),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withAlpha(12),
                                      blurRadius: 6,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: ListTile(
                                  contentPadding:
                                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                  title: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(
                                        padding:
                                            const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEDE4FF),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          item.topicLabel,
                                          style: GoogleFonts.fredoka(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF6B46C1),
                                          ),
                                        ),
                                      ),
                                      Text(
                                        item.timestamp,
                                        style: GoogleFonts.fredoka(
                                          fontSize: 12,
                                          color: AppPalette.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 6),
                                      Text(
                                        'Pertanyaan: "${item.userQuestion}"',
                                        style: GoogleFonts.fredoka(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppPalette.textDark,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        item.aiSummary,
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.fredoka(
                                          fontSize: 13.5,
                                          color: AppPalette.textMuted,
                                          height: 1.3,
                                        ),
                                      ),
                                    ],
                                  ),
                                  onTap: () {
                                    Navigator.pop(ctx);
                                    setState(() {
                                      _selectedTopic = item.topicKey;
                                      _messages.add(
                                        _AiChatMessage(
                                          isUser: true,
                                          text: item.userQuestion,
                                          topic: item.topicKey,
                                        ),
                                      );
                                      _messages.add(
                                        _AiChatMessage(
                                          isUser: false,
                                          text: item.aiSummary,
                                          visualExample: item.visualExample,
                                          steps: item.steps,
                                          topic: item.topicKey,
                                        ),
                                      );
                                    });
                                    _scrollToBottom();
                                  },
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 240,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _openGame(String gameKey) {
    if (gameKey == 'spin') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SpinGameScreen(userName: widget.userName),
        ),
      );
    } else if (gameKey == 'flashcard') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => FlashCardScreen(userName: widget.userName),
        ),
      );
    } else if (gameKey == 'matching') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => MenjodohkanScreen(userName: widget.userName),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => QuizGameMenuScreen(userName: widget.userName),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F4),
      body: Column(
        children: [
          // Top Purple-Pink Gradient Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(16, topPadding + 14, 16, 16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF8C72F2), Color(0xFFD799D7)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        color: Color(0xFFC5B5F9),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 56,
                      height: 56,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(8),
                      child: Image.asset(
                        'images/icons/Bintang.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AI Tutor MathVenture',
                            style: GoogleFonts.fredoka(
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              height: 1.15,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Bimbingan langkah demi langkah!',
                            style: GoogleFonts.fredoka(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Tombol Riwayat Percakapan (Fitur 7)
                    InkWell(
                      onTap: _showHistorySheet,
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(55),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: Colors.white70, width: 1.2),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.history_rounded, color: Colors.white, size: 17),
                            const SizedBox(width: 4),
                            Text(
                              'Riwayat',
                              style: GoogleFonts.fredoka(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Bar 1: Pilih Materi (Fitur 1: Perkalian, Pembagian, Pecahan, Pengukuran, dll.)
          Container(
            width: double.infinity,
            color: const Color(0xFFF6F0FE),
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Text(
                              '📚 Pilih Materi:',
                              style: GoogleFonts.fredoka(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF5B3FA8),
                              ),
                            ),
                          ),
                          ..._topics.map((t) {
                            final key = t['key']!;
                            final label = t['label']!;
                            final emoji = t['emoji']!;
                            final isSelected = _selectedTopic == key;
                            return Padding(
                              padding: const EdgeInsets.only(right: 7),
                              child: InkWell(
                                onTap: () => _onSelectTopic(key, label),
                                borderRadius: BorderRadius.circular(18),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: isSelected ? const Color(0xFF8364E8) : Colors.white,
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color: isSelected
                                          ? const Color(0xFF8364E8)
                                          : const Color(0xFFD6C6F8),
                                      width: 1.4,
                                    ),
                                  ),
                                  child: Text(
                                    '$emoji $label',
                                    style: GoogleFonts.fredoka(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: isSelected ? Colors.white : AppPalette.textDark,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Bar 2: Aksi Pintar (Fitur 3: Hint, Fitur 4: Latihan Soal, Fitur 5: Kuis Interaktif, Fitur 6: Contoh Visual)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Row(
                        children: [
                          _buildActionChip(
                            label: '💡 Minta Petunjuk (Hint)',
                            bgColor: const Color(0xFFFFF3C4),
                            textColor: const Color(0xFF8A5A00),
                            onTap: () => _sendMessage(
                              presetText: 'Minta petunjuk (hint) dong Kak Bintang!',
                              mode: 'hint',
                            ),
                          ),
                          _buildActionChip(
                            label: '📝 Latihan Soal',
                            bgColor: const Color(0xFFDBF2FC),
                            textColor: const Color(0xFF0B6288),
                            onTap: () => _sendMessage(
                              presetText:
                                  'Buatkan aku 1 latihan soal ${_topicLabelFor(_selectedTopic)}!',
                              mode: 'practice',
                            ),
                          ),
                          _buildActionChip(
                            label: '🎯 Kuis Interaktif',
                            bgColor: const Color(0xFFFCDBE6),
                            textColor: const Color(0xFF9C1D4E),
                            onTap: () => _sendMessage(
                              presetText:
                                  'Berikan aku kuis interaktif pilihan ganda ${_topicLabelFor(_selectedTopic)}!',
                              mode: 'quiz',
                            ),
                          ),
                          _buildActionChip(
                            label: '🍎 Contoh Visual',
                            bgColor: const Color(0xFFE2F8E8),
                            textColor: const Color(0xFF156E34),
                            onTap: () => _sendMessage(
                              presetText:
                                  'Jelaskan ${_topicLabelFor(_selectedTopic)} dengan contoh visual benda sehari-hari!',
                              mode: 'visual',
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

          // Chat Messages Area
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(14, 18, 18, 16),
                  itemCount: _messages.length + (_isTyping ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == _messages.length && _isTyping) {
                      return _buildTypingBubble();
                    }
                    final msg = _messages[index];
                    return msg.isUser
                        ? _buildUserBubble(msg)
                        : _buildAiBubble(msg, index);
                  },
                ),
              ),
            ),
          ),

          // Bottom Floating Pill Input Bar
          SafeArea(
            top: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 6, 18, 16),
                  child: Container(
                    height: 54,
                    padding: const EdgeInsets.only(left: 22, right: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(22),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _inputController,
                            onSubmitted: (_) => _sendMessage(),
                            style: GoogleFonts.fredoka(
                              fontSize: 15,
                              color: AppPalette.textDark,
                            ),
                            decoration: InputDecoration(
                              hintText: _activePendingQuestion != null
                                  ? 'Ketik jawabanmu di sini atau minta hint...'
                                  : 'Tulis soal matematika (misal: 6 x 4 atau 1/4 + 2/4)...',
                              hintStyle: GoogleFonts.fredoka(
                                fontSize: 14,
                                color: const Color(0xFF9E9E9E),
                              ),
                              border: InputBorder.none,
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: Color(0xFF8364E8),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            icon: const Icon(
                              Icons.send_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                            onPressed: _isTyping ? null : () => _sendMessage(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionChip({
    required String label,
    required Color bgColor,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            label,
            style: GoogleFonts.fredoka(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUserBubble(_AiChatMessage msg) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16, left: 54),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        decoration: BoxDecoration(
          color: const Color(0xFF8364E8),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(15),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Text(
          msg.text,
          style: GoogleFonts.fredoka(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Colors.white,
            height: 1.38,
          ),
        ),
      ),
    );
  }

  Widget _buildTypingBubble() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildSmallStarAvatar(),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(20),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Text(
              'Kak Bintang sedang menyiapkan bimbingan...',
              style: GoogleFonts.fredoka(
                fontSize: 14.5,
                fontWeight: FontWeight.w400,
                color: AppPalette.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmallStarAvatar() {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(22),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(6),
      child: Image.asset(
        'images/icons/Bintang.png',
        fit: BoxFit.contain,
      ),
    );
  }

  Widget _buildAiBubble(_AiChatMessage msg, int messageIndex) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18, right: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: _buildSmallStarAvatar(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(20),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    msg.text,
                    style: GoogleFonts.fredoka(
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      color: AppPalette.textDark,
                      height: 1.42,
                    ),
                  ),

                  // FITUR 6: Belajar dengan Contoh Visual (Apel, Permen, Pizza, Penggaris)
                  if (msg.visualExample.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF6FF),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFB7E0FA), width: 1.2),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '🍎 Contoh Visual Sehari-hari:',
                            style: GoogleFonts.fredoka(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF0C5D87),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            msg.visualExample,
                            style: GoogleFonts.fredoka(
                              fontSize: 13.5,
                              color: AppPalette.textDark,
                              height: 1.38,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // FITUR 2: Panduan Langkah demi Langkah (Bimbingan tanpa langsung memberi jawaban)
                  if (msg.steps.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppPalette.yellow,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '🧭 Panduan Langkah demi Langkah:',
                            style: GoogleFonts.fredoka(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppPalette.textDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          ...msg.steps.map(
                            (step) => Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(
                                '• $step',
                                style: GoogleFonts.fredoka(
                                  fontSize: 13.5,
                                  color: AppPalette.textDark,
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // FITUR 3: Tombol Cepat Minta Petunjuk (Hint) saat ada soal yang sedang dibimbing
                  if (msg.pendingQuestion != null) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        InkWell(
                          onTap: () => _sendMessage(
                            presetText: 'Minta petunjuk (hint) untuk soal ini dong!',
                            mode: 'hint',
                          ),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFECB3),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: const Color(0xFFFFCA28)),
                            ),
                            child: Text(
                              '💡 Minta Petunjuk (Hint)',
                              style: GoogleFonts.fredoka(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF7A4F00),
                              ),
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () => _sendMessage(
                            presetText: 'Buatkan latihan soal lainnya!',
                            mode: 'practice',
                          ),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEDE4FF),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              '🔄 Ganti Soal Lain',
                              style: GoogleFonts.fredoka(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF6B46C1),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],

                  // FITUR 5: Kuis Interaktif Pilihan Ganda & Feedback Langsung
                  if (msg.quiz != null) ...[
                    const SizedBox(height: 12),
                    _buildInteractiveQuizCard(msg, messageIndex),
                  ],

                  if (msg.gamePrompt.isNotEmpty && msg.recommendedGames.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      msg.gamePrompt,
                      style: GoogleFonts.fredoka(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF8364E8),
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildGameShortcutButton(
                          label: 'Spin Game',
                          color: AppPalette.accentPink,
                          onTap: () => _openGame('spin'),
                        ),
                        _buildGameShortcutButton(
                          label: 'Flash Card',
                          color: AppPalette.accentBlue,
                          onTap: () => _openGame('flashcard'),
                        ),
                        _buildGameShortcutButton(
                          label: 'Menjodohkan',
                          color: AppPalette.accentLavender,
                          onTap: () => _openGame('matching'),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInteractiveQuizCard(_AiChatMessage msg, int messageIndex) {
    final quiz = msg.quiz!;
    final selectedIdx = msg.selectedQuizOption;
    final hasAnswered = selectedIdx != null;
    final isCorrect = hasAnswered && selectedIdx == quiz.correctIndex;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F1FF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFD2C0FA), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '🎯 Pertanyaan Kuis:',
            style: GoogleFonts.fredoka(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF6B46C1),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            quiz.question,
            style: GoogleFonts.fredoka(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppPalette.textDark,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 10),
          ...List.generate(quiz.options.length, (optIdx) {
            final isThisSelected = selectedIdx == optIdx;
            final isThisCorrect = optIdx == quiz.correctIndex;

            Color bg = Colors.white;
            Color borderCol = const Color(0xFFD9CBF9);
            Color textCol = AppPalette.textDark;

            if (hasAnswered) {
              if (isThisCorrect) {
                bg = const Color(0xFFDDF7E3);
                borderCol = const Color(0xFF2EB85C);
                textCol = const Color(0xFF145C2C);
              } else if (isThisSelected && !isThisCorrect) {
                bg = const Color(0xFFFFE5E5);
                borderCol = const Color(0xFFE55353);
                textCol = const Color(0xFF8A1C1C);
              }
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                onTap: () => _onSelectQuizOption(messageIndex, optIdx),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: borderCol, width: 1.5),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          quiz.options[optIdx],
                          style: GoogleFonts.fredoka(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: textCol,
                          ),
                        ),
                      ),
                      if (hasAnswered && isThisCorrect)
                        const Icon(Icons.check_circle_rounded, color: Color(0xFF2EB85C), size: 20),
                      if (hasAnswered && isThisSelected && !isThisCorrect)
                        const Icon(Icons.cancel_rounded, color: Color(0xFFE55353), size: 20),
                    ],
                  ),
                ),
              ),
            );
          }),

          // Feedback Langsung ketika opsi diklik
          if (hasAnswered) ...[
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isCorrect ? const Color(0xFFE8FAEC) : const Color(0xFFFFF4E0),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isCorrect ? const Color(0xFF4CAF50) : const Color(0xFFFFB300),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isCorrect
                        ? '🎉 Yeay, Jawabanmu BENAR! Hebat sekali, ${widget.userName}!'
                        : '💡 Belum tepat nih, yuk kita lihat caranya bersama-sama:',
                    style: GoogleFonts.fredoka(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isCorrect ? const Color(0xFF1B5E20) : const Color(0xFF8A5100),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    quiz.explanation,
                    style: GoogleFonts.fredoka(
                      fontSize: 13.5,
                      color: AppPalette.textDark,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: InkWell(
                      onTap: () => _sendMessage(
                        presetText: 'Berikan soal kuis interaktif berikutnya!',
                        mode: 'quiz',
                      ),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF8364E8),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Soal Kuis Berikutnya ➡️',
                          style: GoogleFonts.fredoka(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGameShortcutButton({
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: GoogleFonts.fredoka(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

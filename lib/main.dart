import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const MathVentureApp());
}

/// Official Pastel Palette from design guide
class AppPalette {
  static const Color cream = Color(0xFFFEFBF3); // Background
  static const Color yellow = Color(0xFFFEF4CD); // Materi
  static const Color lavender = Color(0xFFE4D9FA); // Quiz Game
  static const Color blue = Color(0xFFDBF2FC); // Tanya AI
  static const Color pink = Color(0xFFFCDBE6); // Progress & Petunjuk

  static const Color textDark = Color(0xFF372820); // Dark chocolate heading & body
  static const Color textMuted = Color(0xFF6B5E57); // Soft body text
  static const Color textHint = Color(0xFFA0A0A0); // Input placeholder
  static const Color border = Color(0xFFB0B0B0); // Outline border
  static const Color buttonActive = Color(0xFFF5A623); // Golden Yellow button
  static const Color buttonInactive = Color(0xFFB0B0B0); // Disabled button

  // Accent button colors for cards
  static const Color accentYellow = Color(0xFFF5A623);
  static const Color accentLavender = Color(0xFF8A6FE8);
  static const Color accentPink = Color(0xFFEE5A83);
  static const Color accentBlue = Color(0xFF3E9BE5);
}

class MathVentureApp extends StatelessWidget {
  const MathVentureApp({super.key});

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
  Timer? _loadingTimer;

  // Controllers start EMPTY as requested (must be typed manually)
  late final TextEditingController _namaController;
  late final TextEditingController _kelasController;
  late final TextEditingController _sekolahController;

  @override
  void initState() {
    super.initState();

    _namaController = TextEditingController();
    _kelasController = TextEditingController();
    _sekolahController = TextEditingController();

    _namaController.addListener(() => setState(() {}));
    _kelasController.addListener(() => setState(() {}));
    _sekolahController.addListener(() => setState(() {}));

    // Loading animation: pulse/breathing
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Transition animation: logo moves up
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

  void _onLoginPressed() {
    final enteredName = _namaController.text.trim();

    // Check if name is registered (registered user: Eca)
    if (enteredName.toLowerCase() != 'eca') {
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
            'Mohon maaf nama tidak terdaftar segera hubungi admin',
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
      return;
    }

    // Name is valid -> navigate to Home Screen
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => HomeScreen(userName: enteredName),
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
                // LOGO (Center on loading, smoothly glides up to top)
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

                // FORM LOGIN (Isi Data Diri)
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

                                    // Title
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

                                    // Field: Nama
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

                                    // Field: Kelas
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

                                    // Field: Asal Sekolah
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

                                    // Button: Mulai Belajar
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
                                          onPressed: _isFormFilled ? _onLoginPressed : null,
                                          child: Text(
                                            'Mulai Belajar',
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
  const HomeScreen({super.key, required this.userName});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentNavIndex = 0;

  void _navigateToMateri() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const MateriScreen(),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Halo, ${widget.userName} !',
                          style: GoogleFonts.fredoka(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: AppPalette.textDark,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Yuk lanjutkan belajarmu',
                          style: GoogleFonts.fredoka(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: AppPalette.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Menu 1: Materi (Yellow Card)
                  _buildMenuCard(
                    bgColor: AppPalette.yellow,
                    iconAsset: 'images/icons/Materi.png',
                    title: 'Materi',
                    subtitle: 'Pelajari konsep\nmatematika',
                    buttonColor: AppPalette.accentYellow,
                    onTap: _navigateToMateri,
                  ),
                  const SizedBox(height: 16),

                  // Menu 2: Quiz Game (Lavender Card)
                  _buildMenuCard(
                    bgColor: AppPalette.lavender,
                    iconAsset: 'images/icons/QuizGame.png',
                    title: 'Quiz Game',
                    subtitle: 'Uji kemampuanmu\ndengan seru',
                    buttonColor: AppPalette.accentLavender,
                    onTap: () {},
                  ),
                  const SizedBox(height: 16),

                  // Menu 3: Progress (Pink Card)
                  _buildMenuCard(
                    bgColor: AppPalette.pink,
                    iconAsset: 'images/icons/Progress.png',
                    title: 'Progress',
                    subtitle: 'Pantau perkembangan\nbelajarmu',
                    buttonColor: AppPalette.accentPink,
                    onTap: () {},
                  ),
                  const SizedBox(height: 16),

                  // Menu 4: Tanya AI (Blue Card)
                  _buildMenuCard(
                    bgColor: AppPalette.blue,
                    iconAsset: 'images/icons/TanyaAI.png',
                    title: 'Tanya AI',
                    subtitle: 'Pantau perkembangan\nbelajarmu',
                    buttonColor: AppPalette.accentBlue,
                    onTap: () {},
                  ),
                ],
              ),
            ),

            // Bottom Navigation Dock
            _buildBottomNav(),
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

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(12),
            blurRadius: 16,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(
            index: 0,
            iconAsset: 'images/icons/Home.png',
            label: 'Home',
            isSelected: _currentNavIndex == 0,
            onTap: () => setState(() => _currentNavIndex = 0),
          ),
          _buildNavItem(
            index: 1,
            iconAsset: 'images/icons/Materi.png',
            label: 'Materi',
            isSelected: _currentNavIndex == 1,
            onTap: _navigateToMateri,
          ),
          _buildNavItem(
            index: 2,
            iconAsset: 'images/icons/Petunjuk.png',
            label: 'Petunjuk',
            isSelected: _currentNavIndex == 2,
            onTap: () => setState(() => _currentNavIndex = 2),
          ),
          _buildNavItem(
            index: 3,
            iconAsset: 'images/icons/Profil.png',
            label: 'Profil',
            isSelected: _currentNavIndex == 3,
            onTap: () => setState(() => _currentNavIndex = 3),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required String iconAsset,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: isSelected ? AppPalette.yellow : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Image.asset(
              iconAsset,
              width: 26,
              height: 26,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.fredoka(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? AppPalette.accentYellow : AppPalette.textDark,
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// 3. MATERI SCREEN (Gambar 2)
// ==========================================
class MateriScreen extends StatelessWidget {
  const MateriScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.cream,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar with back button and title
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

            // Content List
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                children: [
                  // Card 1: Mengenal Bilangan
                  _buildMateriItemCard(
                    bgColor: AppPalette.pink,
                    iconWidget: Image.asset(
                      'images/icons/MengenalBilangan.png',
                      width: 36,
                      height: 36,
                      fit: BoxFit.contain,
                    ),
                    title: 'Mengenal Bilangan',
                    progressValue: 0.55,
                    progressLabel: '55% selesai',
                    accentColor: AppPalette.accentPink,
                  ),
                  const SizedBox(height: 14),

                  // Card 2: Penjumlahan & Pengurangan
                  _buildMateriItemCard(
                    bgColor: AppPalette.blue,
                    iconWidget: Image.asset(
                      'images/icons/PenjumlahanPengurangan.png',
                      width: 36,
                      height: 36,
                      fit: BoxFit.contain,
                    ),
                    title: 'Penjumlahan & Pengurangan',
                    progressValue: 0.40,
                    progressLabel: '40% selesai',
                    accentColor: AppPalette.accentBlue,
                  ),
                  const SizedBox(height: 14),

                  // Card 3: Bentuk Geometri
                  _buildMateriItemCard(
                    bgColor: AppPalette.yellow,
                    iconWidget: Image.asset(
                      'images/icons/BentukGeometri.png',
                      width: 36,
                      height: 36,
                      fit: BoxFit.contain,
                    ),
                    title: 'Bentuk Geometri',
                    progressValue: 0.0,
                    progressLabel: 'Belum dimulai',
                    accentColor: AppPalette.accentYellow,
                  ),
                  const SizedBox(height: 14),

                  // Card 4: Perbandingan Ukuran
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
                    progressValue: 0.0,
                    progressLabel: 'Belum dimulai',
                    accentColor: AppPalette.accentLavender,
                  ),
                  const SizedBox(height: 24),

                  // Bottom Mascot Speech Bubble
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
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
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
      child: Row(
        children: [
          // White rounded box for icon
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

          // Title & Progress Bar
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

          // Mulai button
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
    );
  }
}

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const MathVentureApp());
}

/// Pastel Palette matching the official MathVenture design guide:
/// - Cream (#FEFBF3): Background
/// - Yellow (#FEF4CD): Materi
/// - Lavender (#E4D9FA): Quiz Game
/// - Blue (#DBF2FC): Tanya AI
/// - Pink (#FCDBE6): Petunjuk
/// - Typography: Fredoka / Fredoka One (#372820)
class AppPalette {
  static const Color cream = Color(0xFFFEFBF3); // Background
  static const Color yellow = Color(0xFFFEF4CD); // Materi
  static const Color lavender = Color(0xFFE4D9FA); // Quiz Game
  static const Color blue = Color(0xFFDBF2FC); // Tanya AI
  static const Color pink = Color(0xFFFCDBE6); // Petunjuk

  static const Color textDark = Color(0xFF372820); // Dark heading & body
  static const Color textHint = Color(0xFFA0A0A0); // Input placeholder
  static const Color border = Color(0xFFB0B0B0); // Input outline border
  static const Color buttonActive = Color(0xFFF5A623); // Button active
  static const Color buttonInactive = Color(0xFFB0B0B0); // Button inactive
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

class SplashLoginScreen extends StatefulWidget {
  const SplashLoginScreen({super.key});

  @override
  State<SplashLoginScreen> createState() => _SplashLoginScreenState();
}

class _SplashLoginScreenState extends State<SplashLoginScreen>
    with TickerProviderStateMixin {
  // Controller for loading animation (breathing/pulse effect on logo)
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  // Controller for transition (logo moving up & login form appearing)
  late AnimationController _transitionController;
  late Animation<double> _logoAlignmentY;
  late Animation<double> _logoScale;
  late Animation<double> _formOpacity;
  late Animation<Offset> _formSlide;

  bool _isLoading = true;
  Timer? _loadingTimer;

  // Form controllers pre-filled with Eca, Kelas 3, SD Brawijaya
  late final TextEditingController _namaController;
  late final TextEditingController _kelasController;
  late final TextEditingController _sekolahController;

  @override
  void initState() {
    super.initState();

    _namaController = TextEditingController(text: 'Eca');
    _kelasController = TextEditingController(text: '3');
    _sekolahController = TextEditingController(text: 'SD Brawijaya');

    _namaController.addListener(() => setState(() {}));
    _kelasController.addListener(() => setState(() {}));
    _sekolahController.addListener(() => setState(() {}));

    // 1. Loading animation: smooth floating / pulse
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // 2. Transition animation: logo moves up, form slides & fades in
    _transitionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    // Moves logo alignment from center (0.0) up to the top (-0.80)
    _logoAlignmentY = Tween<double>(begin: 0.0, end: -0.80).animate(
      CurvedAnimation(
        parent: _transitionController,
        curve: Curves.easeInOutCubic,
      ),
    );

    // Scales logo slightly for the login header
    _logoScale = Tween<double>(begin: 1.0, end: 0.84).animate(
      CurvedAnimation(
        parent: _transitionController,
        curve: Curves.easeInOutCubic,
      ),
    );

    // Fades in the form
    _formOpacity = CurvedAnimation(
      parent: _transitionController,
      curve: const Interval(0.35, 1.0, curve: Curves.easeIn),
    );

    // Slides the form up from below
    _formSlide = Tween<Offset>(
      begin: const Offset(0.0, 0.20),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _transitionController,
        curve: const Interval(0.25, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    // Loading time: 2.3 seconds, then start transition to login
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
                // 1. LOGO MATH VENTURE (Center on loading, smoothly glides up to top)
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

                // 2. FORM LOGIN (Isi Data Diri)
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
                                    const SizedBox(height: 220), // Clearance for logo at top

                                    // Title: Isi Data Diri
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
                                          onPressed: _isFormFilled
                                              ? () {
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        'Halo ${_namaController.text} (Kelas ${_kelasController.text}, ${_sekolahController.text})! Siap belajar! ✨',
                                                        style: GoogleFonts.fredoka(),
                                                      ),
                                                      backgroundColor: AppPalette.buttonActive,
                                                    ),
                                                  );
                                                }
                                              : null,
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

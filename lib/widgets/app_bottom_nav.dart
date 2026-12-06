import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../app_palette.dart';
import '../app_routes.dart';
import '../app_strings.dart';

enum AppNavTab { home, materi, petunjuk, profil }

/// Bottom navigation bersama untuk Home, Petunjuk, Profil, dan Pengaturan.
/// Perpindahan memakai rute bernama sehingga tidak ada import melingkar.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.current});

  final AppNavTab current;

  void _go(BuildContext context, AppNavTab tab) {
    if (tab == current) return;
    final navigator = Navigator.of(context);
    if (tab == AppNavTab.home) {
      navigator.popUntil((route) => route.isFirst);
      return;
    }
    final route = switch (tab) {
      AppNavTab.materi => AppRoutes.materi,
      AppNavTab.petunjuk => AppRoutes.petunjuk,
      AppNavTab.profil => AppRoutes.profil,
      AppNavTab.home => '',
    };
    if (current == AppNavTab.home) {
      navigator.pushNamed(route);
    } else {
      // Dari tab selain Home: ganti halaman supaya tumpukan tidak menumpuk.
      navigator.pushReplacementNamed(route);
    }
  }

  Widget _item(BuildContext context, AppNavTab tab, String icon, String label) {
    final selected = tab == current;
    return InkWell(
      onTap: () => _go(context, tab),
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
          _item(context, AppNavTab.home, 'Home.png', context.tr('nav.home')),
          _item(context, AppNavTab.materi, 'Materi.png', context.tr('nav.materi')),
          _item(context, AppNavTab.petunjuk, 'Petunjuk.png', context.tr('nav.petunjuk')),
          _item(context, AppNavTab.profil, 'Profil.png', context.tr('nav.profil')),
        ],
      ),
    );
  }
}

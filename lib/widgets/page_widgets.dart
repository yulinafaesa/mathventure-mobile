import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../app_palette.dart';

const Color kCardYellow = Color(0xFFFEF4CD);
const Color kPurple = Color(0xFF8A6FE8);
const Color kInk = Color(0xFF4A3B33);

class AppRoundBackButton extends StatelessWidget {
  const AppRoundBackButton({super.key});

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
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: kPurple, size: 19),
        onPressed: () => Navigator.pop(context),
      ),
    );
  }
}

class AppLogoBadge extends StatelessWidget {
  const AppLogoBadge({super.key});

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

class AppPageFrame extends StatelessWidget {
  final String? title;
  final List<Widget> children;
  final bool showLogo;
  final Widget? bottom;

  const AppPageFrame({
    super.key,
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
                      const AppRoundBackButton(),
                      if (showLogo) const AppLogoBadge() else const SizedBox(width: 44),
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
                        color: kInk,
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

class AppMenuCard extends StatelessWidget {
  final Widget? icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final double titleSize;
  final double verticalPadding;
  final double bottomMargin;

  const AppMenuCard({
    super.key,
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
          color: kCardYellow,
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
                            color: kInk,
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

Widget appIcon(String name, {double size = 62}) {
  return Image.asset('images/icons/$name', width: size, height: size, fit: BoxFit.contain);
}



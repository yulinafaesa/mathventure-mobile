import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'api_service.dart';
import 'app_palette.dart';
import 'app_routes.dart';
import 'app_settings.dart';
import 'app_strings.dart';
import 'widgets/app_bottom_nav.dart';
import 'widgets/page_widgets.dart';

/// Halaman Pengaturan: bahasa, musik latar, petunjuk, dan alamat server.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _serverCtrl =
      TextEditingController(text: ApiService.baseUrl);
  String _serverStatus = '';

  @override
  void dispose() {
    _serverCtrl.dispose();
    super.dispose();
  }

  BoxDecoration _cardDecoration(Color color) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: Colors.white.withAlpha(190), width: 1.4),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withAlpha(38),
          blurRadius: 8,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  Widget _cardHeader(String title, String subtitle, Widget icon) {
    return Row(
      children: [
        SizedBox(width: 48, height: 48, child: Center(child: icon)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.fredoka(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: kInk,
                ),
              ),
              Text(
                subtitle,
                style: GoogleFonts.fredoka(fontSize: 13, color: AppPalette.textMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _languageButton(String code, String label) {
    final selected = AppSettings.instance.language == code;
    return Expanded(
      child: GestureDetector(
        onTap: () => AppSettings.instance.setLanguage(code),
        child: Container(
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppPalette.accentLavender : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppPalette.accentLavender : AppPalette.border,
              width: 1.4,
            ),
          ),
          child: Text(
            label,
            style: GoogleFonts.fredoka(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : kInk,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _testServer() async {
    ApiService.setCustomBaseUrl(_serverCtrl.text.trim());
    setState(() => _serverStatus = context.tr('settings.server.checking'));
    String result;
    try {
      final res = await ApiService.checkServer();
      if (!mounted) return;
      result = context.tr('settings.server.ok', args: {'msg': '${res['message'] ?? 'OK'}'});
    } catch (e) {
      if (!mounted) return;
      result = context.tr('settings.server.fail', args: {'msg': '$e'});
    }
    setState(() => _serverStatus = result);
  }

  void _saveServer() {
    ApiService.setCustomBaseUrl(_serverCtrl.text.trim());
    setState(() => _serverStatus = context.tr('settings.server.saved'));
  }

  @override
  Widget build(BuildContext context) {
    return AppPageFrame(
      title: context.tr('settings.title'),
      bottom: const AppBottomNav(current: AppNavTab.profil),
      children: [
        ListenableBuilder(
          listenable: AppSettings.instance,
          builder: (context, _) {
            final settings = AppSettings.instance;
            return Column(
              children: [
                // Bahasa
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: _cardDecoration(kCardYellow),
                  child: Column(
                    children: [
                      _cardHeader(
                        context.tr('settings.language'),
                        context.tr('settings.language.sub'),
                        const Icon(Icons.translate_rounded, color: kPurple, size: 32),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          _languageButton('id', context.tr('settings.lang.id')),
                          const SizedBox(width: 12),
                          _languageButton('en', context.tr('settings.lang.en')),
                        ],
                      ),
                    ],
                  ),
                ),
                // Musik
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: _cardDecoration(kCardYellow),
                  child: Row(
                    children: [
                      Expanded(
                        child: _cardHeader(
                          context.tr('settings.music'),
                          context.tr('settings.music.sub'),
                          Icon(
                            settings.musicOn
                                ? Icons.music_note_rounded
                                : Icons.music_off_rounded,
                            color: kPurple,
                            size: 32,
                          ),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Switch(
                            value: settings.musicOn,
                            activeThumbColor: AppPalette.accentLavender,
                            onChanged: (v) => settings.setMusicOn(v),
                          ),
                          Text(
                            settings.musicOn
                                ? context.tr('settings.music.on')
                                : context.tr('settings.music.off'),
                            style: GoogleFonts.fredoka(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: kInk,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        // Petunjuk penggunaan
        AppMenuCard(
          icon: appIcon('Petunjuk.png', size: 52),
          title: context.tr('settings.guide'),
          subtitle: context.tr('settings.guide.sub'),
          titleSize: 19,
          verticalPadding: 14,
          onTap: () => Navigator.pushNamed(context, AppRoutes.petunjuk),
        ),
        // Server backend
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: _cardDecoration(kCardYellow),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _cardHeader(
                context.tr('settings.server'),
                context.tr('settings.server.sub'),
                const Icon(Icons.settings_ethernet_rounded, color: kPurple, size: 32),
              ),
              const SizedBox(height: 10),
              Text(
                context.tr('settings.server.hint'),
                style: GoogleFonts.fredoka(fontSize: 12.5, color: AppPalette.textMuted),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _serverCtrl,
                keyboardType: TextInputType.url,
                style: GoogleFonts.fredoka(fontSize: 15, color: kInk),
                decoration: InputDecoration(
                  isDense: true,
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              if (_serverStatus.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(_serverStatus, style: GoogleFonts.fredoka(fontSize: 13, color: kInk)),
              ],
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _testServer,
                    child: Text(context.tr('settings.server.test')),
                  ),
                  TextButton(
                    onPressed: _saveServer,
                    child: Text(context.tr('common.save')),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

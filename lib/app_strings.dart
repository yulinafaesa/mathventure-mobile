import 'package:flutter/widgets.dart';

/// Menyediakan bahasa aktif ke seluruh pohon widget. Widget yang memanggil
/// `context.tr(...)` otomatis dibangun ulang ketika bahasa diganti.
class AppLangScope extends InheritedWidget {
  const AppLangScope({super.key, required this.language, required super.child});

  final String language;

  static String of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppLangScope>();
    return scope?.language ?? 'id';
  }

  @override
  bool updateShouldNotify(AppLangScope oldWidget) => oldWidget.language != language;
}

extension AppTranslate on BuildContext {
  /// Terjemahkan [key]. Isi `{nama}` dst. dengan [args].
  String tr(String key, {Map<String, String>? args}) {
    final lang = AppLangScope.of(this);
    var text = _strings[lang]?[key] ?? _strings['id']?[key] ?? key;
    if (args != null) {
      args.forEach((k, v) => text = text.replaceAll('{$k}', v));
    }
    return text;
  }
}

const Map<String, Map<String, String>> _strings = {
  'id': {
    'common.close': 'Tutup',
    'common.save': 'Simpan',
    'common.saving': 'Menyimpan...',
    'home.hello': 'Halo, {name} !',
    'home.continue': 'Yuk lanjutkan belajarmu',
    'menu.materi': 'Materi',
    'menu.materi.sub': 'Pelajari konsep\nmatematika',
    'menu.quiz': 'Quiz Game',
    'menu.quiz.sub': 'Uji kemampuanmu\ndengan seru',
    'menu.progress': 'Progress',
    'menu.progress.sub': 'Pantau perkembangan\nbelajarmu',
    'menu.ai': 'Tanya AI',
    'menu.ai.sub': 'Tanya soal matematika\n& main game seru',
    'nav.home': 'Home',
    'nav.materi': 'Materi',
    'nav.petunjuk': 'Petunjuk',
    'nav.profil': 'Profil',
    'guide.title': 'Petunjuk',
    'guide.nav': 'Panduan Navigasi',
    'guide.nav.sub': 'Kenali menu dan cara\nmemakai aplikasi',
    'guide.parent': 'Panduan Untuk Orang\nTua',
    'guide.parent.sub': 'Tips mendampingi anak\nbelajar',
    'parent.title': 'Panduan Orang Tua',
    'parent.data': 'Lengkapi Data',
    'parent.data.sub': 'Isi data anak dan orang tua di\nprofil',
    'parent.accompany': 'Dampingi Anak',
    'parent.accompany.sub': 'Temani anak saat belajar dan\nbermain',
    'parent.monitor': 'Pantau Perkembangan',
    'parent.monitor.sub': 'Lihat level, skor, dan hari\nberuntun',
    'parent.time': 'Mengatur Waktu Belajar',
    'parent.time.sub': 'Biasakan belajar sedikit tiap\nhari',
    'navguide.title': 'Panduan Navigasi',
    'navguide.home.sub': 'Halaman utama untuk memulai\nbelajar',
    'navguide.materi.sub': 'Belajar materi matematika\ndengan mudah',
    'navguide.quiz': 'Quiz',
    'navguide.quiz.sub': 'Uji kemampuan lewat kuis dan\ngame',
    'navguide.profil.sub': 'Lihat data, skor, dan\npengaturan',
    'profile.class': 'siswa kelas  {n}',
    'profile.level': 'level selesai',
    'profile.score': 'total skor',
    'profile.streak': '{n} hari berturut\nturut',
    'profile.edit': 'Edit profil',
    'profile.edit.sub': 'Ubah data diri kamu',
    'profile.settings': 'Pengaturan',
    'profile.settings.sub': 'Atur preferensi aplikasi',
    'profile.about': 'Tentang Mathventure',
    'profile.about.sub': 'Versi 1.0.0',
    'about.title': 'Tentang MathVenture',
    'about.body':
        'MathVenture adalah aplikasi belajar matematika yang seru untuk siswa SD.\n\nVersi 1.0.0',
    'edit.info': 'Informasi Anak',
    'edit.name': 'Nama Lengkap:',
    'edit.class': 'Kelas:',
    'edit.required': 'Nama dan kelas wajib diisi.',
    'edit.class.pill': 'Siswa kelas  {n}',
    'edit.saved': 'Profil berhasil disimpan.',
    'edit.savedLocal': 'Profil disimpan di aplikasi, tetapi server tidak dapat dihubungi.',
    'complete.title': 'Lengkapi Data Yuk !',
    'complete.body':
        'Isi data kamu dan orang tua/\nwali agar pengalaman\nbelajar di Mathventure lebih\nlengkap',
    'complete.child': 'Data Anak',
    'complete.child.sub': 'Isi data diri kamu\nsebagai siswa.',
    'complete.edit': 'Edit',
    'settings.title': 'Pengaturan',
    'settings.language': 'Bahasa',
    'settings.language.sub': 'Pilih bahasa aplikasi',
    'settings.lang.id': 'Indonesia',
    'settings.lang.en': 'English',
    'settings.music': 'Musik Latar',
    'settings.music.sub': 'Putar musik saat belajar',
    'settings.music.on': 'ON',
    'settings.music.off': 'OFF',
    'settings.guide': 'Petunjuk Penggunaan',
    'settings.guide.sub': 'Cara memakai aplikasi',
    'settings.server': 'Server Backend',
    'settings.server.sub': 'Alamat server untuk data belajar',
    'settings.server.hint':
        'Emulator: http://10.0.2.2:4000\nKomputer/Web: http://localhost:4000\nHP Fisik: http://IP-KOMPUTER:4000',
    'settings.server.test': 'Tes Koneksi',
    'settings.server.checking': 'Mengecek koneksi...',
    'settings.server.ok': 'Terhubung: {msg}',
    'settings.server.fail': 'Koneksi gagal: {msg}',
    'settings.server.saved': 'Alamat server disimpan.',
  },
  'en': {
    'common.close': 'Close',
    'common.save': 'Save',
    'common.saving': 'Saving...',
    'home.hello': 'Hello, {name} !',
    'home.continue': "Let's keep learning!",
    'menu.materi': 'Lessons',
    'menu.materi.sub': 'Learn math\nconcepts',
    'menu.quiz': 'Quiz Game',
    'menu.quiz.sub': 'Test your skills\nin a fun way',
    'menu.progress': 'Progress',
    'menu.progress.sub': 'Track your\nlearning progress',
    'menu.ai': 'Ask AI',
    'menu.ai.sub': 'Ask math questions\n& play fun games',
    'nav.home': 'Home',
    'nav.materi': 'Lessons',
    'nav.petunjuk': 'Guide',
    'nav.profil': 'Profile',
    'guide.title': 'Guide',
    'guide.nav': 'Navigation Guide',
    'guide.nav.sub': 'Learn the menus and\nhow to use the app',
    'guide.parent': 'Guide for\nParents',
    'guide.parent.sub': 'Tips to accompany your\nchild while learning',
    'parent.title': 'Parents Guide',
    'parent.data': 'Complete Data',
    'parent.data.sub': 'Fill in the child and parent\ninfo in the profile',
    'parent.accompany': 'Accompany Your Child',
    'parent.accompany.sub': 'Stay with your child while\nlearning and playing',
    'parent.monitor': 'Monitor Progress',
    'parent.monitor.sub': 'See levels, score, and\nlearning streak',
    'parent.time': 'Set Study Time',
    'parent.time.sub': 'Build the habit of studying\na little every day',
    'navguide.title': 'Navigation Guide',
    'navguide.home.sub': 'Main page to start\nlearning',
    'navguide.materi.sub': 'Learn math lessons\neasily',
    'navguide.quiz': 'Quiz',
    'navguide.quiz.sub': 'Test your skills with quizzes\nand games',
    'navguide.profil.sub': 'See your data, score, and\nsettings',
    'profile.class': 'grade {n} student',
    'profile.level': 'levels completed',
    'profile.score': 'total score',
    'profile.streak': '{n} day\nstreak',
    'profile.edit': 'Edit profile',
    'profile.edit.sub': 'Change your personal info',
    'profile.settings': 'Settings',
    'profile.settings.sub': 'Adjust app preferences',
    'profile.about': 'About Mathventure',
    'profile.about.sub': 'Version 1.0.0',
    'about.title': 'About MathVenture',
    'about.body':
        'MathVenture is a fun math learning app for elementary school students.\n\nVersion 1.0.0',
    'edit.info': 'Child Information',
    'edit.name': 'Full Name:',
    'edit.class': 'Class:',
    'edit.required': 'Name and class are required.',
    'edit.class.pill': 'Grade {n} student',
    'edit.saved': 'Profile saved.',
    'edit.savedLocal': 'Profile saved in the app, but the server could not be reached.',
    'complete.title': "Let's Complete Your Data!",
    'complete.body':
        'Fill in your details and your\nparent/guardian so learning\nin Mathventure is more\ncomplete',
    'complete.child': 'Child Data',
    'complete.child.sub': 'Fill in your details\nas a student.',
    'complete.edit': 'Edit',
    'settings.title': 'Settings',
    'settings.language': 'Language',
    'settings.language.sub': 'Choose the app language',
    'settings.lang.id': 'Indonesia',
    'settings.lang.en': 'English',
    'settings.music': 'Background Music',
    'settings.music.sub': 'Play music while you learn',
    'settings.music.on': 'ON',
    'settings.music.off': 'OFF',
    'settings.guide': 'User Guide',
    'settings.guide.sub': 'How to use the app',
    'settings.server': 'Backend Server',
    'settings.server.sub': 'Server address for learning data',
    'settings.server.hint':
        'Emulator: http://10.0.2.2:4000\nComputer/Web: http://localhost:4000\nPhone: http://COMPUTER-IP:4000',
    'settings.server.test': 'Test Connection',
    'settings.server.checking': 'Checking connection...',
    'settings.server.ok': 'Connected: {msg}',
    'settings.server.fail': 'Connection failed: {msg}',
    'settings.server.saved': 'Server address saved.',
  },
};

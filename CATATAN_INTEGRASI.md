# Catatan Integrasi MathVenture

## Cara menjalankan (PowerShell)
Terminal 1 - backend (butuh MySQL/XAMPP aktif dan database `mathventure` dari `database.sql`):
    cd D:\mathventure_tim\backend-mathventure
    copy .env.example .env
    npm install
    npm run dev

Terminal 2 - aplikasi:
    cd D:\mathventure_tim\mathventure-mobile
    flutter pub get
    flutter analyze
    flutter run -d chrome

Login demo: nama `Eca` (sudah ada di seed database).

## Fitur baru
- Pengaturan (Profil > Pengaturan, atau ikon gear di Home): bahasa ID/EN, musik ON/OFF, petunjuk, alamat server.
- Musik latar `assets/audio/backsound.wav` (loop). Musik mulai pada sentuhan pertama (aturan autoplay browser).
- Bottom navigation bersama (`lib/widgets/app_bottom_nav.dart`) di Home, Petunjuk, Profil, Pengaturan.
- Edit profil menyimpan ke backend (PUT /api/users/:id).
- Progress (level selesai, total skor, hari berturut-turut) disimpan lokal per siswa.

## Struktur baru
lib/app_palette.dart, app_routes.dart, app_session.dart, app_settings.dart,
app_strings.dart, progress_store.dart, settings_screen.dart, widgets/

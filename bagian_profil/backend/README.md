# Mathventure Backend - bagian Profil, Pengaturan, Tentang (Express + MySQL + JWT)

## Cara menjalankan
1. Jalankan `schema.sql` di MySQL Workbench (membuat database `mathventure` dan tabel `users`, `progress`).
2. Salin `.env.example` menjadi `.env`, isi `DB_PASSWORD` dan `JWT_SECRET`.
3. Di folder ini: `npm install` lalu `node server.js`
4. Buka http://localhost:3000 -> "Backend Mathventure Berjalan".

## Endpoint (semua kecuali /, /about, /auth/* butuh header `Authorization: Bearer <token>`)
| Method | Path | Layar | Keterangan |
| --- | --- | --- | --- |
| POST | /auth/register | - | nama, email, password, kelas (opsional 1-6) |
| POST | /auth/login | - | email, password -> token JWT |
| GET | /profile | Profil, Home | nama, kelas, foto + statistik (level selesai, total skor, hari beruntun) |
| PUT | /profile | Edit Profil | nama, kelas |
| POST | /profile/avatar | Edit Profil (ikon kamera) | multipart, field `foto`, maks 2 MB (JPG/PNG/WEBP) |
| GET | /settings | Pengaturan | bahasa, suara, musik |
| PUT | /settings | Pengaturan (Simpan) | bahasa 'id'/'en', suara true/false, musik true/false |
| GET | /about | Tentang | versi + deskripsi |
| POST | /progress | (dipakai kuis/materi) | topik, level, skor -> mengisi statistik profil |

Layar Petunjuk (Panduan Navigasi dan Panduan Orang Tua) isinya statis, jadi tidak perlu backend.

## Cara hitung statistik
- Level selesai = jumlah kombinasi (topik, level) berbeda di tabel `progress`
- Total skor = jumlah semua skor
- Hari beruntun = hari berturut-turut belajar sampai hari ini (jika hari ini belum belajar, dihitung sampai kemarin), zona waktu WIB

## Uji di Postman (urutan)
1. POST /auth/register  { "nama": "Lala", "email": "lala@mail.com", "password": "rahasia123", "kelas": 2 }
2. POST /progress  { "topik": "penjumlahan", "level": 1, "skor": 20 }  (ulangi dengan level lain)
3. GET /profile  -> cek statistik
4. PUT /profile  { "nama": "Lala Putri", "kelas": 3 }
5. POST /profile/avatar  (Body: form-data, key `foto` bertipe File)
6. PUT /settings  { "bahasa": "id", "suara": true, "musik": false }

## Alamat backend dari Flutter
- Chrome: http://localhost:3000 | Emulator Android: http://10.0.2.2:3000 | HP fisik: http://IP-KOMPUTER:3000

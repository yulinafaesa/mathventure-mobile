CREATE DATABASE IF NOT EXISTS mathventure CHARACTER SET utf8mb4;
USE mathventure;

-- Data akun + profil anak + preferensi aplikasi (layar Profil, Edit Profil, Pengaturan)
CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nama VARCHAR(100) NOT NULL,
  email VARCHAR(150) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  kelas TINYINT NULL,                         -- 1-6 (SD)
  avatar VARCHAR(255) NULL,                   -- contoh: /uploads/u1-1731750000000.png
  bahasa VARCHAR(5) NOT NULL DEFAULT 'id',    -- 'id' / 'en'
  suara BOOLEAN NOT NULL DEFAULT TRUE,
  musik BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Diisi oleh fitur kuis/materi (bagian teman). Dipakai di sini untuk statistik profil.
CREATE TABLE IF NOT EXISTS progress (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  topik VARCHAR(50) NOT NULL,
  level INT NOT NULL,
  skor INT NOT NULL DEFAULT 0,
  tanggal DATE NOT NULL,                      -- tanggal (WIB) untuk hitung hari beruntun
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

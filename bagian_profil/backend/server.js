require('dotenv').config();
const express = require('express');
const cors = require('cors');
const path = require('path');

const app = express();
app.use(cors());          // perlu agar flutter run -d chrome bisa mengakses API
app.use(express.json());
app.use('/uploads', express.static(path.join(__dirname, 'uploads'))); // foto profil

app.get('/', (req, res) => {
  res.json({ status: 'success', message: 'Backend Mathventure Berjalan' });
});

// Layar "Tentang Mathventure" (opsional, supaya versi tidak hardcode di aplikasi)
app.get('/about', (req, res) => {
  res.json({
    status: 'success',
    versi: '1.0.0',
    deskripsi:
      'Mathventure adalah aplikasi belajar matematika yang seru untuk siswa SD, dengan materi, kuis, dan permainan yang bikin anak semangat belajar.',
  });
});

app.use('/auth', require('./routes/auth'));
app.use('/profile', require('./routes/profile'));
app.use('/settings', require('./routes/settings'));
app.use('/progress', require('./routes/progress'));

app.use((req, res) => res.status(404).json({ status: 'error', message: 'Endpoint tidak ditemukan' }));
app.use((err, req, res, next) => {
  console.error(err);
  res.status(500).json({ status: 'error', message: 'Kesalahan server' });
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, '0.0.0.0', () => console.log(`Server berjalan di port ${PORT}`));

const router = require('express').Router();
const db = require('../db');
const auth = require('../middleware/auth');
const { hariIni } = require('../utils');

router.use(auth);

// POST /progress { topik, level, skor }
// Dipanggil fitur kuis/materi saat anak menyelesaikan satu level.
// Juga berguna untuk menguji statistik profil di Postman.
router.post('/', async (req, res) => {
  try {
    const { topik, level, skor } = req.body;
    if (!topik || !Number.isInteger(level) || !Number.isInteger(skor) || skor < 0) {
      return res.status(400).json({ status: 'error', message: 'topik, level (angka), dan skor (angka >= 0) wajib diisi' });
    }
    await db.query(
      'INSERT INTO progress (user_id, topik, level, skor, tanggal) VALUES (?, ?, ?, ?, ?)',
      [req.user.id, topik, level, skor, hariIni()]
    );
    res.status(201).json({ status: 'success', message: 'Progress tersimpan' });
  } catch (e) {
    console.error(e);
    res.status(500).json({ status: 'error', message: 'Kesalahan server' });
  }
});

module.exports = router;

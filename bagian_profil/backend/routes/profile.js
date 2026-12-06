const router = require('express').Router();
const path = require('path');
const fs = require('fs');
const multer = require('multer');
const db = require('../db');
const auth = require('../middleware/auth');
const { hitungStreak } = require('../utils');

router.use(auth);

// ---------- Upload foto (ikon kamera di layar Edit Profil) ----------
const folder = path.join(__dirname, '..', 'uploads');
fs.mkdirSync(folder, { recursive: true });

const upload = multer({
  storage: multer.diskStorage({
    destination: folder,
    filename: (req, file, cb) =>
      cb(null, `u${req.user.id}-${Date.now()}${path.extname(file.originalname).toLowerCase()}`),
  }),
  limits: { fileSize: 2 * 1024 * 1024 }, // 2 MB
  fileFilter: (req, file, cb) =>
    /^image\/(jpeg|png|webp)$/.test(file.mimetype)
      ? cb(null, true)
      : cb(new Error('Format foto harus JPG, PNG, atau WEBP')),
});

// ---------- GET /profile : data profil + statistik (layar Profil & sapaan Home) ----------
router.get('/', async (req, res) => {
  try {
    const [rows] = await db.query(
      'SELECT id, nama, email, kelas, avatar, bahasa, suara, musik FROM users WHERE id = ?',
      [req.user.id]
    );
    if (!rows.length) return res.status(404).json({ status: 'error', message: 'User tidak ditemukan' });

    const [[s]] = await db.query(
      `SELECT COUNT(DISTINCT topik, level) AS level_selesai,
              COALESCE(SUM(skor), 0) AS total_skor
       FROM progress WHERE user_id = ?`,
      [req.user.id]
    );
    const [hari] = await db.query(
      `SELECT DISTINCT DATE_FORMAT(tanggal, '%Y-%m-%d') AS d
       FROM progress WHERE user_id = ? ORDER BY d DESC`,
      [req.user.id]
    );

    const u = rows[0];
    res.json({
      status: 'success',
      user: { id: u.id, nama: u.nama, email: u.email, kelas: u.kelas, avatar: u.avatar },
      statistik: {
        level_selesai: Number(s.level_selesai),
        total_skor: Number(s.total_skor),
        hari_beruntun: hitungStreak(hari.map((h) => h.d)),
      },
    });
  } catch (e) {
    console.error(e);
    res.status(500).json({ status: 'error', message: 'Kesalahan server' });
  }
});

// ---------- PUT /profile : Edit Profil { nama?, kelas? } ----------
router.put('/', async (req, res) => {
  try {
    const { nama, kelas } = req.body;
    if (nama !== undefined && !String(nama).trim()) {
      return res.status(400).json({ status: 'error', message: 'Nama tidak boleh kosong' });
    }
    if (kelas !== undefined && !(Number.isInteger(kelas) && kelas >= 1 && kelas <= 6)) {
      return res.status(400).json({ status: 'error', message: 'Kelas harus angka 1-6' });
    }
    if (nama !== undefined) await db.query('UPDATE users SET nama = ? WHERE id = ?', [String(nama).trim(), req.user.id]);
    if (kelas !== undefined) await db.query('UPDATE users SET kelas = ? WHERE id = ?', [kelas, req.user.id]);
    res.json({ status: 'success', message: 'Profil diperbarui' });
  } catch (e) {
    console.error(e);
    res.status(500).json({ status: 'error', message: 'Kesalahan server' });
  }
});

// ---------- POST /profile/avatar : multipart, field "foto" ----------
router.post('/avatar', (req, res) => {
  upload.single('foto')(req, res, async (err) => {
    if (err) return res.status(400).json({ status: 'error', message: err.message });
    if (!req.file) return res.status(400).json({ status: 'error', message: 'File foto belum dikirim' });
    try {
      const [[lama]] = await db.query('SELECT avatar FROM users WHERE id = ?', [req.user.id]);
      const avatar = `/uploads/${req.file.filename}`;
      await db.query('UPDATE users SET avatar = ? WHERE id = ?', [avatar, req.user.id]);
      if (lama && lama.avatar) fs.unlink(path.join(__dirname, '..', lama.avatar), () => {});
      res.json({ status: 'success', avatar });
    } catch (e) {
      console.error(e);
      res.status(500).json({ status: 'error', message: 'Kesalahan server' });
    }
  });
});

module.exports = router;

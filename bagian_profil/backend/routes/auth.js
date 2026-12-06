const router = require('express').Router();
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const db = require('../db');

const buatToken = (u) =>
  jwt.sign({ id: u.id, email: u.email }, process.env.JWT_SECRET, {
    expiresIn: process.env.JWT_EXPIRES || '7d',
  });

// POST /auth/register  { nama, email, password, kelas? }
router.post('/register', async (req, res) => {
  try {
    const { nama, email, password, kelas } = req.body;
    if (!nama || !email || !password) {
      return res.status(400).json({ status: 'error', message: 'Nama, email, dan password wajib diisi' });
    }
    if (password.length < 6) {
      return res.status(400).json({ status: 'error', message: 'Password minimal 6 karakter' });
    }
    if (kelas !== undefined && !(Number.isInteger(kelas) && kelas >= 1 && kelas <= 6)) {
      return res.status(400).json({ status: 'error', message: 'Kelas harus angka 1-6' });
    }
    const [ada] = await db.query('SELECT id FROM users WHERE email = ?', [email]);
    if (ada.length) {
      return res.status(409).json({ status: 'error', message: 'Email sudah terdaftar' });
    }
    const hash = await bcrypt.hash(password, 10);
    const [r] = await db.query(
      'INSERT INTO users (nama, email, password_hash, kelas) VALUES (?, ?, ?, ?)',
      [nama.trim(), email, hash, kelas ?? null]
    );
    const user = { id: r.insertId, nama: nama.trim(), email, kelas: kelas ?? null };
    res.status(201).json({ status: 'success', token: buatToken(user), user });
  } catch (e) {
    console.error(e);
    res.status(500).json({ status: 'error', message: 'Kesalahan server' });
  }
});

// POST /auth/login  { email, password }
router.post('/login', async (req, res) => {
  try {
    const { email, password } = req.body;
    const [rows] = await db.query('SELECT * FROM users WHERE email = ?', [email]);
    const u = rows[0];
    if (!u || !(await bcrypt.compare(password || '', u.password_hash))) {
      return res.status(401).json({ status: 'error', message: 'Email atau password salah' });
    }
    res.json({
      status: 'success',
      token: buatToken(u),
      user: { id: u.id, nama: u.nama, email: u.email, kelas: u.kelas, avatar: u.avatar },
    });
  } catch (e) {
    console.error(e);
    res.status(500).json({ status: 'error', message: 'Kesalahan server' });
  }
});

module.exports = router;

const router = require('express').Router();
const db = require('../db');
const auth = require('../middleware/auth');

router.use(auth);

// GET /settings -> { bahasa, suara, musik }
router.get('/', async (req, res) => {
  const [rows] = await db.query('SELECT bahasa, suara, musik FROM users WHERE id = ?', [req.user.id]);
  if (!rows.length) return res.status(404).json({ status: 'error', message: 'User tidak ditemukan' });
  const { bahasa, suara, musik } = rows[0];
  res.json({ status: 'success', pengaturan: { bahasa, suara: !!suara, musik: !!musik } });
});

// PUT /settings  { bahasa?: 'id'|'en', suara?: bool, musik?: bool }  (tombol Simpan)
router.put('/', async (req, res) => {
  try {
    const { bahasa, suara, musik } = req.body;
    if (bahasa !== undefined && !['id', 'en'].includes(bahasa)) {
      return res.status(400).json({ status: 'error', message: "Bahasa harus 'id' atau 'en'" });
    }
    for (const [k, v] of Object.entries({ suara, musik })) {
      if (v !== undefined && typeof v !== 'boolean') {
        return res.status(400).json({ status: 'error', message: `${k} harus true/false` });
      }
    }
    if (bahasa !== undefined) await db.query('UPDATE users SET bahasa = ? WHERE id = ?', [bahasa, req.user.id]);
    if (suara !== undefined) await db.query('UPDATE users SET suara = ? WHERE id = ?', [suara, req.user.id]);
    if (musik !== undefined) await db.query('UPDATE users SET musik = ? WHERE id = ?', [musik, req.user.id]);
    res.json({ status: 'success', message: 'Pengaturan disimpan' });
  } catch (e) {
    console.error(e);
    res.status(500).json({ status: 'error', message: 'Kesalahan server' });
  }
});

module.exports = router;

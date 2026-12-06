const jwt = require('jsonwebtoken');

// Pasang di route yang butuh login. Header: Authorization: Bearer <token>
module.exports = function auth(req, res, next) {
  const header = req.headers.authorization || '';
  const token = header.startsWith('Bearer ') ? header.slice(7) : null;
  if (!token) {
    return res.status(401).json({ status: 'error', message: 'Token tidak ada' });
  }
  try {
    req.user = jwt.verify(token, process.env.JWT_SECRET); // { id, email }
    next();
  } catch (e) {
    res.status(401).json({ status: 'error', message: 'Token tidak valid atau kedaluwarsa' });
  }
};

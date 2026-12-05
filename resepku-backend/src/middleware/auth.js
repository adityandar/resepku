const jwt = require('jsonwebtoken');

const JWT_SECRET = process.env.JWT_SECRET || 'resepku_weekend_secret_key_2026';

function extractUser(req) {
  const authHeader = req.headers.authorization;
  if (!authHeader || !authHeader.startsWith('Bearer ')) return null;
  const token = authHeader.slice(7);
  try {
    return jwt.verify(token, JWT_SECRET);
  } catch {
    return null;
  }
}

function optionalAuth(req, _res, next) {
  req.user = extractUser(req);
  next();
}

function requireAuth(req, res, next) {
  const user = extractUser(req);
  if (!user) {
    return res.status(401).json({ error: 'Unauthorized: Token tidak valid atau tidak ditemukan' });
  }
  req.user = user;
  next();
}

module.exports = { optionalAuth, requireAuth, JWT_SECRET };

const { verifyToken } = require('../utils/jwt');
const db = require('../config/db');

module.exports = async function auth(req, res, next) {
  const header = req.headers.authorization || '';
  const token = header.startsWith('Bearer ')
    ? header.slice(7)
    : null;

  if (!token) {
    return res.status(401).json({ error: 'No token provided' });
  }

  try {
    const payload = verifyToken(token);
    console.log(payload);
    const [rows] = await db.query(
      `SELECT
         u.id,
         u.tenant_id,
         u.role_id,
         u.email,
         u.name,
         fy.id AS default_financial_year_id
       FROM users u
       LEFT JOIN financial_years fy
         ON fy.tenant_id = u.tenant_id
        AND fy.is_default = 1
        AND fy.status = 1
       WHERE u.id = ?
       LIMIT 1`,
      [payload.user_id || payload.userId]
    );

    if (rows.length === 0) {
      return res.status(401).json({ error: 'User not found' });
    }

    req.user = payload; // 👈 attached to request
    req.financial_year_id = rows[0].default_financial_year_id || null;
    next();

  } catch (err) {
    console.error('auth error', err.message);
    return res.status(401).json({ error: 'Invalid token' });
  }
};

const pool = require('../config/database');

let cachedResult = null;
let cachedAt = 0;
const CACHE_TTL = 60 * 1000;

async function hasArticleVisibilityColumn() {
  const now = Date.now();
  if (cachedResult !== null && now - cachedAt < CACHE_TTL) {
    return cachedResult;
  }

  const [rows] = await pool.query(
    `
    SELECT 1
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'articles'
      AND COLUMN_NAME = 'is_visible'
    LIMIT 1
    `,
  );

  cachedResult = rows.length > 0;
  cachedAt = now;
  return cachedResult;
}

function clearArticleVisibilityColumnCache() {
  cachedResult = null;
  cachedAt = 0;
}

module.exports = {
  hasArticleVisibilityColumn,
  clearArticleVisibilityColumnCache,
};

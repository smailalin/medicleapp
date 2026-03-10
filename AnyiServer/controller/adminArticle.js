const pool = require('../config/database');
const { joinImgPath } = require('../utils/imgjoin');
const {
  hasArticleVisibilityColumn,
  clearArticleVisibilityColumnCache,
} = require('../utils/articleVisibility');

const hasAdminRole = (req) => req?.auth?.role === 'admin';

const toPositiveInt = (value, fallback) => {
  const parsed = Number(value);
  return Number.isInteger(parsed) && parsed > 0 ? parsed : fallback;
};

const trimText = (value) => {
  if (typeof value !== 'string') return '';
  return value.replace(/\s+/g, ' ').trim();
};

const toExcerpt = (value, length = 80) => {
  const content = trimText(value);
  if (!content) return '-';
  return content.length > length ? `${content.slice(0, length)}...` : content;
};

const normalizeListRows = (rows) =>
  rows.map((row) => ({
    id: Number(row.id),
    title: row.title || '-',
    keyword: row.keyword || '',
    excerpt: toExcerpt(row.content),
    type_id: row.type_id === null ? null : Number(row.type_id),
    category_name: row.category_name || 'Uncategorized',
    author_user_id: row.author_user_id,
    author_name: row.author_name || row.author_user_id || '-',
    avatar: row.avatar ? joinImgPath(row.avatar) : '',
    cover_image: row.cover_image ? joinImgPath(row.cover_image) : '',
    image_count: Number(row.image_count || 0),
    view_count: Number(row.view_count || 0),
    like_count: Number(row.like_count || 0),
    commont_count: Number(row.commont_count || 0),
    is_visible: Number(row.is_visible || 0),
    created_at: row.created_at,
    updated_at: row.updated_at,
  }));

const getVisibilityFieldMessage = () =>
  'articles table is missing is_visible column, please run the provided SQL first';

exports.getSummary = async (req, res) => {
  if (!hasAdminRole(req)) {
    return res.status(403).send({ code: 403, message: 'Admin only' });
  }

  try {
    const visibilitySupported = await hasArticleVisibilityColumn();
    const [rows] = await pool.query(
      `
      SELECT
        COUNT(*) AS total_count,
        ${
          visibilitySupported
            ? 'SUM(CASE WHEN is_visible = 1 THEN 1 ELSE 0 END)'
            : 'COUNT(*)'
        } AS visible_count,
        ${
          visibilitySupported
            ? 'SUM(CASE WHEN is_visible = 0 THEN 1 ELSE 0 END)'
            : '0'
        } AS hidden_count,
        SUM(CASE WHEN DATE(created_at) = CURDATE() THEN 1 ELSE 0 END) AS today_count
      FROM articles
      `,
    );

    const summary = rows[0] || {};
    return res.send({
      code: 200,
      message: 'Get article summary success',
      data: {
        totalCount: Number(summary.total_count || 0),
        visibleCount: Number(summary.visible_count || 0),
        hiddenCount: Number(summary.hidden_count || 0),
        todayCount: Number(summary.today_count || 0),
        visibilitySupported,
      },
    });
  } catch (err) {
    console.error('getAdminArticleSummary Error:', err);
    return res.status(500).send({ code: 500, message: 'Get article summary failed' });
  }
};

exports.getList = async (req, res) => {
  if (!hasAdminRole(req)) {
    return res.status(403).send({ code: 403, message: 'Admin only' });
  }

  const page = toPositiveInt(req.query.page, 1);
  const pageSize = Math.min(toPositiveInt(req.query.pageSize, 10), 100);
  const offset = (page - 1) * pageSize;
  const keyword = trimText(req.query.keyword);
  const author = trimText(req.query.author);
  const visibility =
    req.query.isVisible === undefined || req.query.isVisible === null || req.query.isVisible === ''
      ? null
      : Number(req.query.isVisible);

  try {
    const visibilitySupported = await hasArticleVisibilityColumn();
    const whereSql = ['WHERE 1 = 1'];
    const whereParams = [];

    if (keyword) {
      whereSql.push('AND (a.title LIKE ? OR a.keyword LIKE ? OR a.content LIKE ?)');
      whereParams.push(`%${keyword}%`, `%${keyword}%`, `%${keyword}%`);
    }

    if (author) {
      whereSql.push('AND (u.username LIKE ? OR u.real_name LIKE ? OR a.user_id LIKE ?)');
      whereParams.push(`%${author}%`, `%${author}%`, `%${author}%`);
    }

    if (visibility !== null && [0, 1].includes(visibility) && visibilitySupported) {
      whereSql.push('AND a.is_visible = ?');
      whereParams.push(visibility);
    }

    const whereClause = whereSql.join(' ');

    const [countRows] = await pool.query(
      `
      SELECT COUNT(*) AS total
      FROM articles a
      LEFT JOIN users u ON a.user_id = u.user_id
      ${whereClause}
      `,
      whereParams,
    );

    const [rows] = await pool.query(
      `
      SELECT
        a.id,
        a.user_id AS author_user_id,
        a.title,
        a.keyword,
        a.content,
        a.type_id,
        a.view_count,
        a.like_count,
        a.commont_count,
        ${visibilitySupported ? 'a.is_visible' : '1'} AS is_visible,
        DATE_FORMAT(a.created_at, '%Y-%m-%d %H:%i:%s') AS created_at,
        DATE_FORMAT(a.updated_at, '%Y-%m-%d %H:%i:%s') AS updated_at,
        COALESCE(NULLIF(u.username, ''), NULLIF(u.real_name, ''), a.user_id) AS author_name,
        u.avatar,
        c.name AS category_name,
        COALESCE(ai.cover_image, '') AS cover_image,
        COALESCE(ai.image_count, 0) AS image_count
      FROM articles a
      LEFT JOIN users u ON a.user_id = u.user_id
      LEFT JOIN article_categories c ON a.type_id = c.id
      LEFT JOIN (
        SELECT
          article_id,
          SUBSTRING_INDEX(GROUP_CONCAT(url ORDER BY id ASC SEPARATOR ','), ',', 1) AS cover_image,
          COUNT(*) AS image_count
        FROM articles_image
        GROUP BY article_id
      ) ai ON ai.article_id = a.id
      ${whereClause}
      ORDER BY a.created_at DESC, a.id DESC
      LIMIT ? OFFSET ?
      `,
      [...whereParams, pageSize, offset],
    );

    return res.send({
      code: 200,
      message: 'Get article list success',
      data: {
        total: Number(countRows[0]?.total || 0),
        page,
        pageSize,
        visibilitySupported,
        rows: normalizeListRows(rows),
      },
    });
  } catch (err) {
    console.error('getAdminArticleList Error:', err);
    return res.status(500).send({ code: 500, message: 'Get article list failed' });
  }
};

exports.updateVisibility = async (req, res) => {
  if (!hasAdminRole(req)) {
    return res.status(403).send({ code: 403, message: 'Admin only' });
  }

  const articleId = Number(req.body.articleId);
  const isVisible = Number(req.body.isVisible);

  if (!Number.isInteger(articleId) || articleId <= 0) {
    return res.status(400).send({ code: 400, message: 'Invalid articleId' });
  }

  if (![0, 1].includes(isVisible)) {
    return res.status(400).send({ code: 400, message: 'isVisible must be 0 or 1' });
  }

  const visibilitySupported = await hasArticleVisibilityColumn();
  if (!visibilitySupported) {
    return res.status(500).send({ code: 500, message: getVisibilityFieldMessage() });
  }

  const connection = await pool.getConnection();
  let inTransaction = false;

  try {
    await connection.beginTransaction();
    inTransaction = true;

    const [rows] = await connection.query(
      `
      SELECT id, title, is_visible
      FROM articles
      WHERE id = ?
      FOR UPDATE
      `,
      [articleId],
    );

    if (!rows.length) {
      await connection.rollback();
      inTransaction = false;
      return res.status(404).send({ code: 404, message: 'Article not found' });
    }

    const article = rows[0];
    const currentVisibility = Number(article.is_visible || 0);

    if (currentVisibility !== isVisible) {
      await connection.query(
        `
        UPDATE articles
        SET is_visible = ?, updated_at = NOW()
        WHERE id = ?
        `,
        [isVisible, articleId],
      );
    }

    await connection.commit();
    inTransaction = false;
    clearArticleVisibilityColumnCache();

    return res.send({
      code: 200,
      message: isVisible === 1 ? 'Article is now visible' : 'Article is now hidden',
      data: {
        articleId,
        title: article.title,
        isVisible,
      },
    });
  } catch (err) {
    if (inTransaction) {
      await connection.rollback();
    }
    console.error('updateAdminArticleVisibility Error:', err);
    return res.status(500).send({ code: 500, message: 'Update article visibility failed' });
  } finally {
    connection.release();
  }
};

const pool = require('../config/database.js');
const { joinImgPath } = require('../utils/imgjoin.js');
const jwt = require('jsonwebtoken');
const { hasArticleVisibilityColumn } = require('../utils/articleVisibility');

function parseOptionalUserId(req) {
  if (req.auth?.user_id) {
    return req.auth.user_id;
  }

  if (!req.headers.authorization) {
    return null;
  }

  try {
    const token = req.headers.authorization.split(' ')[1];
    if (!token) {
      return null;
    }
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    return decoded.user_id || null;
  } catch (error) {
    console.log('Token verification failed (optional auth):', error.message);
    return null;
  }
}

function normalizeArticleListRows(rows) {
  rows.forEach((row) => {
    if (row.image_urls) {
      const urls = row.image_urls.split('|||').filter((url) => url);
      row.image_urls = urls.map((url) => joinImgPath(url.trim()));
    } else {
      row.image_urls = [];
    }

    if (row.avatar) {
      row.avatar = joinImgPath(row.avatar);
    }

    row.is_followed = Boolean(row.is_followed);
  });
}

function getPaginationParams(page, pageSize) {
  const safePage = Math.max(parseInt(page, 10) || 1, 1);
  const safePageSize = Math.min(Math.max(parseInt(pageSize, 10) || 10, 1), 50);
  const offset = (safePage - 1) * safePageSize;

  return {
    safePage,
    safePageSize,
    offset,
  };
}

async function fetchPaginatedArticles({
  currentUserId,
  page,
  pageSize,
  whereClauses = [],
  whereParams = [],
  listOrderBy = 'a.created_at DESC',
  listExtraParams = [],
}) {
  const { safePageSize, offset } = getPaginationParams(page, pageSize);

  const visibilitySupported = await hasArticleVisibilityColumn();
  if (visibilitySupported) {
    whereClauses.push('a.is_visible = 1');
  }

  const whereSql = whereClauses.length ? `WHERE ${whereClauses.join(' AND ')}` : '';

  const countSql = `
    SELECT COUNT(DISTINCT a.id) AS total
    FROM articles a
    ${whereSql}
  `;
  const [countRows] = await pool.query(countSql, whereParams);
  const total = countRows[0]?.total || 0;

  const listSql = `
    SELECT
      a.id,
      a.user_id AS author_user_id,
      a.title,
      a.content,
      a.keyword,
      a.type_id,
      a.view_count,
      a.like_count,
      a.commont_count,
      DATE_FORMAT(a.created_at, '%Y-%m-%d %H:%i:%s') AS created_at,
      DATE_FORMAT(a.updated_at, '%Y-%m-%d %H:%i:%s') AS updated_at,
      u.username,
      u.avatar,
      GROUP_CONCAT(ai.url ORDER BY ai.id DESC SEPARATOR '|||') AS image_urls,
      CASE
        WHEN ? IS NOT NULL AND EXISTS (
          SELECT 1
          FROM user_follow uf
          WHERE uf.follower_id = ? AND uf.followed_id = a.user_id
        ) THEN 1
        ELSE 0
      END AS is_followed
    FROM articles a
    LEFT JOIN users u ON a.user_id = u.user_id
    LEFT JOIN articles_image ai ON a.id = ai.article_id
    ${whereSql}
    GROUP BY a.id
    ORDER BY ${listOrderBy}
    LIMIT ? OFFSET ?
  `;

  const listParams = [
    currentUserId,
    currentUserId,
    ...whereParams,
    ...listExtraParams,
    safePageSize,
    offset,
  ];

  const [rows] = await pool.query(listSql, listParams);
  normalizeArticleListRows(rows);

  return {
    total,
    list: rows,
  };
}

exports.addarticle = async (req, res) => {
  const { user_id } = req.auth;
  if (!user_id) {
    return res.send({
      code: 401,
      message: 'Please login first',
    });
  }

  const { title, keyword, content, type_id } = req.body;
  const files = req.files;

  const parsedTypeId = parseInt(type_id, 10);
  const articleTypeId = Number.isNaN(parsedTypeId) ? null : parsedTypeId;

  const connection = await pool.getConnection();
  try {
    await connection.beginTransaction();

    const articleSql =
      'INSERT INTO articles (user_id, title, content, keyword, type_id) VALUES (?, ?, ?, ?, ?)';
    const [articleResult] = await connection.query(articleSql, [
      user_id,
      title,
      content,
      keyword,
      articleTypeId,
    ]);
    const articleId = articleResult.insertId;

    if (files && files.length > 0) {
      const imageSql = 'INSERT INTO articles_image (article_id, url) VALUES ?';
      const values = files.map((file) => [articleId, file.filename]);
      await connection.query(imageSql, [values]);
    }

    await connection.commit();
    res.send({
      code: 200,
      message: 'Publish article success',
      data: { id: articleId },
    });
  } catch (err) {
    await connection.rollback();
    console.error('Publish article failed:', err);
    res.send({
      code: 500,
      message: 'Publish article failed',
    });
  } finally {
    connection.release();
  }
};

exports.getcategories = async (req, res) => {
  try {
    const sql = `
      SELECT
        id,
        name,
        slug,
        sort,
        is_active,
        DATE_FORMAT(created_at, '%Y-%m-%d %H:%i:%s') AS created_at,
        DATE_FORMAT(updated_at, '%Y-%m-%d %H:%i:%s') AS updated_at
      FROM article_categories
      WHERE is_active = 1
      ORDER BY sort ASC, id ASC
    `;

    const [rows] = await pool.query(sql);
    res.send({ code: 200, message: 'Get categories success', data: rows });
  } catch (err) {
    console.error(err);
    res.send({ code: 500, message: 'Get categories failed, please run SQL first' });
  }
};

exports.addview = async (req, res) => {
  const { id } = req.query;
  const sql = 'UPDATE articles SET view_count = view_count + 1 WHERE id = ?';

  try {
    await pool.query(sql, [id]);
    res.send({
      code: 200,
      message: 'Add view success',
    });
  } catch (err) {
    console.log(err);
    res.send({
      code: 500,
      message: 'Add view failed',
    });
  }
};

exports.getarticles = async (req, res) => {
  const { page, pageSize, type_id } = req.query;
  const currentUserId = parseOptionalUserId(req);

  const parsedTypeId = parseInt(type_id, 10);
  const articleTypeId = Number.isNaN(parsedTypeId) || parsedTypeId <= 0 ? null : parsedTypeId;

  const whereClauses = [];
  const whereParams = [];

  if (articleTypeId !== null) {
    whereClauses.push('a.type_id = ?');
    whereParams.push(articleTypeId);
  }

  try {
    const data = await fetchPaginatedArticles({
      currentUserId,
      page,
      pageSize,
      whereClauses,
      whereParams,
    });

    res.send({ code: 200, message: 'Get article list success', data });
  } catch (err) {
    console.error(err);
    res.send({ code: 500, message: 'Get article list failed' });
  }
};

exports.getarticlesByCategory = async (req, res) => {
  const { type_id, page, pageSize } = req.query;
  const parsedTypeId = parseInt(type_id, 10);

  if (Number.isNaN(parsedTypeId) || parsedTypeId <= 0) {
    return res.send({ code: 400, message: 'Please provide valid type_id' });
  }

  const currentUserId = parseOptionalUserId(req);

  try {
    const data = await fetchPaginatedArticles({
      currentUserId,
      page,
      pageSize,
      whereClauses: ['a.type_id = ?'],
      whereParams: [parsedTypeId],
    });

    res.send({ code: 200, message: 'Get category articles success', data });
  } catch (err) {
    console.error(err);
    res.send({ code: 500, message: 'Get category articles failed' });
  }
};

exports.searcharticles = async (req, res) => {
  const { keyword = '', page, pageSize, type_id } = req.query;
  const searchKeyword = String(keyword).trim();

  if (!searchKeyword) {
    return res.send({
      code: 200,
      message: 'Search success',
      data: { total: 0, list: [] },
    });
  }

  const likeKeyword = `%${searchKeyword}%`;
  const currentUserId = parseOptionalUserId(req);

  const whereClauses = ['(a.title LIKE ? OR a.content LIKE ? OR a.keyword LIKE ?)'];
  const whereParams = [likeKeyword, likeKeyword, likeKeyword];

  const parsedTypeId = parseInt(type_id, 10);
  if (!Number.isNaN(parsedTypeId) && parsedTypeId > 0) {
    whereClauses.push('a.type_id = ?');
    whereParams.push(parsedTypeId);
  }

  try {
    const data = await fetchPaginatedArticles({
      currentUserId,
      page,
      pageSize,
      whereClauses,
      whereParams,
      listOrderBy: 'CASE WHEN a.title LIKE ? THEN 0 ELSE 1 END, a.created_at DESC',
      listExtraParams: [likeKeyword],
    });

    res.send({ code: 200, message: 'Search success', data });
  } catch (err) {
    console.error(err);
    res.send({ code: 500, message: 'Search failed' });
  }
};

exports.getarticleDetail = async (req, res) => {
  const { id } = req.query;
  const currentUserId = parseOptionalUserId(req);

  try {
    const visibilitySupported = await hasArticleVisibilityColumn();
    let visibilityWhere = '';
    if (visibilitySupported) {
      visibilityWhere = 'AND a.is_visible = 1';
    }

    const sql = `
      SELECT
        a.id,
        a.title,
        a.content,
        a.keyword,
        a.type_id,
        a.view_count,
        a.like_count,
        a.commont_count,
        DATE_FORMAT(a.created_at, '%Y-%m-%d %H:%i:%s') AS created_at,
        u.username,
        u.avatar,
        GROUP_CONCAT(ai.url ORDER BY ai.id DESC SEPARATOR '|||') AS image_urls,
        CASE
          WHEN ? IS NOT NULL AND EXISTS (
            SELECT 1 FROM user_follow uf
            WHERE uf.follower_id = ? AND uf.followed_id = a.user_id
          ) THEN 1
          ELSE 0
        END AS is_followed,
        CASE
          WHEN ? IS NOT NULL AND EXISTS (
            SELECT 1 FROM article_like al
            WHERE al.article_id = a.id AND al.user_id = ?
          ) THEN 1
          ELSE 0
        END AS is_liked,
        CASE
          WHEN ? IS NOT NULL AND EXISTS (
            SELECT 1 FROM article_collect ac
            WHERE ac.article_id = a.id AND ac.user_id = ?
          ) THEN 1
          ELSE 0
        END AS is_collected
      FROM articles a
      LEFT JOIN articles_image ai ON ai.article_id = a.id
      LEFT JOIN users u ON a.user_id = u.user_id
      WHERE a.id = ? ${visibilityWhere}
    `;

    const [rows] = await pool.query(sql, [
      currentUserId,
      currentUserId,
      currentUserId,
      currentUserId,
      currentUserId,
      currentUserId,
      id,
    ]);

    if (!rows.length) {
      return res.send({ code: 404, message: 'Article not found' });
    }

    if (rows[0].image_urls) {
      const urls = rows[0].image_urls.split('|||').filter((url) => url);
      rows[0].image_urls = urls.map((url) => joinImgPath(url.trim()));
    } else {
      rows[0].image_urls = [];
    }

    if (rows[0].avatar) {
      rows[0].avatar = joinImgPath(rows[0].avatar);
    }

    rows[0].is_liked = Boolean(rows[0].is_liked);
    rows[0].is_collected = Boolean(rows[0].is_collected);
    rows[0].is_followed = Boolean(rows[0].is_followed);

    res.send({ code: 200, message: 'Get article detail success', data: rows[0] });
  } catch (err) {
    console.log(err);
    res.send({ code: 500, message: 'Get article detail failed' });
  }
};
exports.getarticleComment = async (req, res) => {
  const { id, comment, commentSize } = req.query;

  try {
    const countSql = 'SELECT COUNT(*) AS total FROM articles_comment WHERE article_id = ?';
    const [countRows] = await pool.query(countSql, [id]);
    const total = countRows[0].total;

    const sql = `
      SELECT
        c.id,
        c.content,
        DATE_FORMAT(c.created_at, '%Y-%m-%d %H:%i:%s') AS created_at,
        u.username,
        u.avatar
      FROM articles_comment c
      LEFT JOIN users u ON c.user_id = u.user_id
      WHERE c.article_id = ?
      GROUP BY c.id
      LIMIT ? OFFSET ?
    `;

    const size = parseInt(commentSize, 10) || 10;
    const current = Math.max(parseInt(comment, 10) || 1, 1);
    const offset = (current - 1) * size;
    const [rows] = await pool.query(sql, [id, size, offset]);

    rows.forEach((item) => {
      if (item.avatar) {
        item.avatar = joinImgPath(item.avatar);
      }
    });

    res.send({ code: 200, message: 'Get article comments success', data: { list: rows, total } });
  } catch (err) {
    console.log(err);
    res.send({ code: 500, message: 'Get article comments failed' });
  }
};

exports.addarticleComment = async (req, res) => {
  const { user_id } = req.auth;
  const { article_id, content } = req.body;

  try {
    const sql = 'INSERT INTO articles_comment (user_id, article_id, content) VALUES (?, ?, ?)';
    await pool.query(sql, [user_id, article_id, content]);
    res.send({ code: 200, message: 'Add comment success' });
  } catch (err) {
    console.log(err);
    res.send({ code: 500, message: 'Add comment failed' });
  }
};

exports.articlelike = async (req, res) => {
  const { user_id } = req.auth;
  const { article_id } = req.body;

  try {
    const getLikeSql =
      'SELECT user_id, article_id FROM article_like WHERE user_id = ? AND article_id = ?';
    const [row] = await pool.query(getLikeSql, [user_id, article_id]);

    if (row.length > 0) {
      const deleteSql = 'DELETE FROM article_like WHERE user_id = ? AND article_id = ?';
      await pool.query(deleteSql, [user_id, article_id]);

      const decreaseSql = 'UPDATE articles SET like_count = GREATEST(like_count - 1, 0) WHERE id = ?';
      await pool.query(decreaseSql, [article_id]);

      return res.send({ code: 200, message: 'Unlike success' });
    }

    const insertSql = 'INSERT INTO article_like (user_id, article_id) VALUE (?, ?)';
    await pool.query(insertSql, [user_id, article_id]);

    const increaseSql = 'UPDATE articles SET like_count = like_count + 1 WHERE id = ?';
    await pool.query(increaseSql, [article_id]);

    res.send({ code: 200, message: 'Like success' });
  } catch (err) {
    console.log(err);
    res.send({ code: 500, message: 'Like failed' });
  }
};

exports.getarticlelike = async (req, res) => {
  const { user_id } = req.auth;

  try {
    const sql = `
      SELECT
        a.id,
        a.user_id AS author_user_id,
        a.title,
        a.content,
        a.keyword,
        a.type_id,
        a.view_count,
        a.like_count,
        a.commont_count,
        DATE_FORMAT(a.created_at, '%Y-%m-%d %H:%i:%s') AS created_at,
        u.username,
        u.avatar,
        GROUP_CONCAT(ai.url SEPARATOR '|||') AS image_urls
      FROM article_like al
      JOIN articles a ON al.article_id = a.id
      LEFT JOIN users u ON a.user_id = u.user_id
      LEFT JOIN articles_image ai ON ai.article_id = a.id
      WHERE al.user_id = ?
      GROUP BY a.id
    `;

    const [rows] = await pool.query(sql, [user_id]);

    rows.forEach((row) => {
      if (row.image_urls) {
        const urls = row.image_urls.split('|||').filter((url) => url);
        row.image_urls = urls.map((url) => joinImgPath(url.trim()));
      } else {
        row.image_urls = [];
      }

      if (row.avatar) {
        row.avatar = joinImgPath(row.avatar);
      }
    });

    res.send({ code: 200, message: 'Get liked articles success', data: rows });
  } catch (err) {
    console.error(err);
    res.send({ code: 500, message: 'Get liked articles failed' });
  }
};

exports.articlecollect = async (req, res) => {
  const { user_id } = req.auth;
  const { article_id } = req.body;

  try {
    const getCollectSql =
      'SELECT user_id, article_id FROM article_collect WHERE user_id = ? AND article_id = ?';
    const [row] = await pool.query(getCollectSql, [user_id, article_id]);

    if (row.length > 0) {
      const deleteSql = 'DELETE FROM article_collect WHERE user_id = ? AND article_id = ?';
      await pool.query(deleteSql, [user_id, article_id]);

      return res.send({ code: 200, message: 'Uncollect success' });
    }

    const insertSql = 'INSERT INTO article_collect (user_id, article_id) VALUE (?, ?)';
    await pool.query(insertSql, [user_id, article_id]);

    res.send({ code: 200, message: 'Collect success' });
  } catch (err) {
    console.log(err);
    res.send({ code: 500, message: 'Collect failed' });
  }
};

exports.getarticlecollect = async (req, res) => {
  const { user_id } = req.auth;

  try {
    const sql = `
      SELECT
        a.id,
        a.user_id AS author_user_id,
        a.title,
        a.content,
        a.keyword,
        a.type_id,
        a.view_count,
        a.like_count,
        a.commont_count,
        DATE_FORMAT(a.created_at, '%Y-%m-%d %H:%i:%s') AS created_at,
        u.username,
        u.avatar,
        GROUP_CONCAT(ai.url SEPARATOR '|||') AS image_urls
      FROM article_collect ac
      JOIN articles a ON ac.article_id = a.id
      LEFT JOIN users u ON a.user_id = u.user_id
      LEFT JOIN articles_image ai ON ai.article_id = a.id
      WHERE ac.user_id = ?
      GROUP BY a.id
      ORDER BY MAX(ac.created_at) DESC
    `;

    const [rows] = await pool.query(sql, [user_id]);

    rows.forEach((row) => {
      if (row.image_urls) {
        const urls = row.image_urls.split('|||').filter((url) => url);
        row.image_urls = urls.map((url) => joinImgPath(url.trim()));
      } else {
        row.image_urls = [];
      }

      if (row.avatar) {
        row.avatar = joinImgPath(row.avatar);
      }
    });

    res.send({ code: 200, message: 'Get collected articles success', data: rows });
  } catch (err) {
    console.error(err);
    res.send({ code: 500, message: 'Get collected articles failed' });
  }
};

exports.getfollowdoctorarticle = async (req, res) => {
  const { user_id } = req.auth;
  const current = parseInt(req.query.current, 10) || 1;
  const pageSize = parseInt(req.query.pageSize, 10) || 10;
  const offset = (current - 1) * pageSize;

  try {
    const articleSql = `
      SELECT
        a.id,
        a.user_id AS author_user_id,
        a.title,
        a.content,
        a.keyword,
        a.type_id,
        a.view_count,
        a.like_count,
        a.commont_count,
        DATE_FORMAT(a.created_at, '%Y-%m-%d %H:%i:%s') AS created_at,
        DATE_FORMAT(a.updated_at, '%Y-%m-%d %H:%i:%s') AS updated_at,
        u.username,
        u.avatar,
        u.title AS doctor_title,
        u.hospital_name,
        GROUP_CONCAT(ai.url ORDER BY ai.id DESC SEPARATOR '|||') AS image_urls
      FROM articles a
      JOIN user_follow uf ON a.user_id = uf.followed_id
      JOIN users u ON a.user_id = u.user_id
      LEFT JOIN articles_image ai ON a.id = ai.article_id
      WHERE uf.follower_id = ?
      GROUP BY a.id
      ORDER BY a.created_at DESC
      LIMIT ? OFFSET ?
    `;

    const [articles] = await pool.query(articleSql, [user_id, pageSize, offset]);

    articles.forEach((item) => {
      if (item.avatar) {
        item.avatar = joinImgPath(item.avatar);
      }
      if (item.image_urls) {
        const urls = item.image_urls.split('|||').filter((url) => url);
        item.image_urls = urls.map((url) => joinImgPath(url.trim()));
      } else {
        item.image_urls = [];
      }
      item.is_followed = true;
    });

    res.send({
      code: 200,
      message: 'Get followed doctor articles success',
      data: articles,
    });
  } catch (err) {
    console.log(err);
    res.send({
      code: 500,
      message: 'Get followed doctor articles failed',
      error: err.message,
    });
  }
};


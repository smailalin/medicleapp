const pool = require('../config/database.js');
const { joinImgPath } = require('../utils/imgjoin.js');
const { fetchPaginatedArticles } = require('./article');

exports.getHomeArticles = async (req, res) => {
  const { page = 1, pageSize = 5, type = 'recommend' } = req.query;
  const currentUserId = req.auth?.user_id || null;

  try {
    if (type === 'recommend') {
      // 推荐列表：直接复用 fetchPaginatedArticles 查全部文章
      const data = await fetchPaginatedArticles({
        currentUserId,
        page,
        pageSize,
      });
      return res.send({ code: 200, message: 'Get recommend articles success', data });
    }

    // 分类列表（diet/food 等）：通过 article_home_tab_articles 关联查询
    const { safePage, safePageSize, offset } = getPaginationParams(page, pageSize);

    const countSql = `
      SELECT COUNT(DISTINCT a.id) AS total
      FROM articles a
      JOIN article_home_tab_articles hta ON a.id = hta.article_id
      JOIN article_home_tabs ht ON hta.tab_id = ht.id
      WHERE ht.tab_key = ? AND ht.is_active = 1
    `;
    const [countRows] = await pool.query(countSql, [type]);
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
        u.title AS doctor_title,
        u.hospital_name,
        GROUP_CONCAT(ai.url ORDER BY ai.id DESC SEPARATOR '|||') AS image_urls,
        CASE
          WHEN ? IS NOT NULL AND EXISTS (
            SELECT 1 FROM user_follow uf
            WHERE uf.follower_id = ? AND uf.followed_id = a.user_id
          ) THEN 1
          ELSE 0
        END AS is_followed
      FROM articles a
      JOIN article_home_tab_articles hta ON a.id = hta.article_id
      JOIN article_home_tabs ht ON hta.tab_id = ht.id
      LEFT JOIN users u ON a.user_id = u.user_id
      LEFT JOIN articles_image ai ON a.id = ai.article_id
      WHERE ht.tab_key = ? AND ht.is_active = 1
      GROUP BY a.id
      ORDER BY hta.sort ASC, a.created_at DESC
      LIMIT ? OFFSET ?
    `;

    const [rows] = await pool.query(listSql, [currentUserId, currentUserId, type, safePageSize, offset]);

    // 统一处理图片和头像路径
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

    res.send({ code: 200, message: 'Get home tab articles success', data: { total, list: rows } });
  } catch (err) {
    console.error(err);
    res.send({ code: 500, message: 'Get home articles failed' });
  }
};

function getPaginationParams(page, pageSize) {
  const safePage = Math.max(parseInt(page, 10) || 1, 1);
  const safePageSize = Math.min(Math.max(parseInt(pageSize, 10) || 10, 1), 50);
  const offset = (safePage - 1) * safePageSize;
  return { safePage, safePageSize, offset };
}

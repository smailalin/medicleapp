const pool = require('../config/database');
const { joinImgPath } = require('../utils/imgjoin.js');

/**
 * 管理端获取医生列表
 */
exports.getAdminDoctorList = async (req, res) => {
  const { username, status } = req.query;
  
  try {
    let sql = 'SELECT id, user_id, account, username, real_name, avatar, mobile, gender, status, role, title, hospital_name, created_at FROM users WHERE role = 1';
    const params = [];

    if (username) {
      sql += ' AND (username LIKE ? OR real_name LIKE ?)';
      params.push(`%${username}%`, `%${username}%`);
    }

    if (status !== undefined && status !== '') {
      sql += ' AND status = ?';
      params.push(status);
    }

    sql += ' ORDER BY created_at DESC';

    const [rows] = await pool.query(sql, params);
    
    rows.forEach(item => {
      item.avatar = joinImgPath(item.avatar);
    });

    return res.send({ code: 200, data: rows });
  } catch (err) {
    console.error('Get Admin Doctor List Error:', err);
    return res.status(500).send({ code: 500, message: '获取医生列表失败' });
  }
};

/**
 * 管理端更新医生状态 (启用/禁用)
 */
exports.updateDoctorStatus = async (req, res) => {
  const { user_id, status } = req.body;

  if (!user_id || status === undefined) {
    return res.status(400).send({ code: 400, message: '缺少必要参数' });
  }

  try {
    const sql = 'UPDATE users SET status = ? WHERE user_id = ? AND role = 1';
    await pool.query(sql, [status, user_id]);

    return res.send({ code: 200, message: '状态更新成功' });
  } catch (err) {
    console.error('Update Doctor Status Error:', err);
    return res.status(500).send({ code: 500, message: '更新状态失败' });
  }
};

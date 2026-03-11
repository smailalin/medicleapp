const pool = require('../config/database');
const path = require('path');
const fs = require('fs');

/**
 * 用户提交医生认证申请
 */
exports.submitAuth = async (req, res) => {
  const { user_id } = req.auth;
  const { real_name, hospital_name, department, title } = req.body;
  
  if (!req.file) {
    return res.status(400).send({ code: 400, message: '请上传资格证书图片' });
  }

  const certificate_image = req.file.filename;

  try {
    // 检查是否已经有申请
    const [existing] = await pool.query('SELECT status FROM doctor_auth WHERE user_id = ? AND status = 0', [user_id]);
    if (existing.length > 0) {
      return res.status(400).send({ code: 400, message: '您已有待审核的申请，请勿重复提交' });
    }

    const sql = 'INSERT INTO doctor_auth (user_id, real_name, hospital_name, department, title, certificate_image) VALUES (?, ?, ?, ?, ?, ?)';
    await pool.query(sql, [user_id, real_name, hospital_name, department, title, certificate_image]);

    return res.send({ code: 200, message: '申请提交成功，请等待管理员审核' });
  } catch (err) {
    console.error('Submit Doctor Auth Error:', err);
    return res.status(500).send({ code: 500, message: '系统错误，提交申请失败' });
  }
};

/**
 * 用户获取自己的认证状态
 */
exports.getAuthStatus = async (req, res) => {
  const { user_id } = req.auth;

  try {
    const [results] = await pool.query('SELECT * FROM doctor_auth WHERE user_id = ? ORDER BY created_at DESC LIMIT 1', [user_id]);
    if (results.length === 0) {
      return res.send({ code: 200, data: null });
    }

    const auth = results[0];
    auth.certificate_image_url = `http://${process.env.DB_HOST}:${process.env.PORT}/uploads/${auth.certificate_image}`;
    
    return res.send({ code: 200, data: auth });
  } catch (err) {
    console.error('Get Auth Status Error:', err);
    return res.status(500).send({ code: 500, message: '获取认证状态失败' });
  }
};

/**
 * 管理员获取待审核列表
 */
exports.getAdminAuthList = async (req, res) => {
  const { status } = req.query; // 可选过滤状态
  
  try {
    let sql = 'SELECT d.*, u.username, u.mobile FROM doctor_auth d LEFT JOIN users u ON d.user_id = u.user_id';
    const params = [];
    if (status !== undefined) {
      sql += ' WHERE d.status = ?';
      params.push(status);
    }
    sql += ' ORDER BY d.created_at DESC';

    const [results] = await pool.query(sql, params);
    results.forEach(item => {
      item.certificate_image_url = `http://${process.env.DB_HOST}:${process.env.PORT}/uploads/${item.certificate_image}`;
    });

    return res.send({ code: 200, data: results });
  } catch (err) {
    console.error('Get Admin Auth List Error:', err);
    return res.status(500).send({ code: 500, message: '获取申请列表失败' });
  }
};

/**
 * 管理员审核申请
 */
exports.reviewAuth = async (req, res) => {
  const { id, status, admin_reason } = req.body; // status: 1-通过, 2-不通过
  
  if (!id || !status) {
    return res.status(400).send({ code: 400, message: '缺少必要参数' });
  }

  try {
    const [auths] = await pool.query('SELECT * FROM doctor_auth WHERE id = ?', [id]);
    if (auths.length === 0) {
      return res.status(404).send({ code: 404, message: '申请记录不存在' });
    }

    const auth = auths[0];

    // 开启事务
    const conn = await pool.getConnection();
    await conn.beginTransaction();

    try {
      // 更新申请状态
      await conn.query('UPDATE doctor_auth SET status = ?, admin_reason = ? WHERE id = ?', [status, admin_reason || null, id]);

      // 如果审核通过，更新用户信息
      if (status == 1) {
        await conn.query('UPDATE users SET role = 1, real_name = ?, hospital_name = ?, title = ? WHERE user_id = ?', 
          [auth.real_name, auth.hospital_name, auth.title, auth.user_id]);
      }

      await conn.commit();
      return res.send({ code: 200, message: '审核操作成功' });
    } catch (err) {
      await conn.rollback();
      throw err;
    } finally {
      conn.release();
    }
  } catch (err) {
    console.error('Review Doctor Auth Error:', err);
    return res.status(500).send({ code: 500, message: '系统错误，审核失败' });
  }
};

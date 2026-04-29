const bcrypt = require('bcryptjs');
const pool = require('../config/database');
const { sign, verify } = require('../utils/jwt');

/**
 * 管理员注册
 */
exports.register = async (req, res) => {
  const { username, password, real_name } = req.body;
  if (!username || !password) {
    return res.status(400).send({ code: 400, message: '用户名和密码不能为空' });
  }

  try {
    // 检查用户名是否已存在
    const [existing] = await pool.query('SELECT id FROM admin_users WHERE username = ?', [username]);
    if (existing.length > 0) {
      return res.status(400).send({ code: 400, message: '用户名已存在' });
    }

    // 密码加密
    const hashedPassword = await bcrypt.hash(password, 10);

    const sql = 'INSERT INTO admin_users (username, password, real_name) VALUES (?, ?, ?)';
    await pool.query(sql, [username, hashedPassword, real_name || username]);

    return res.send({ code: 200, message: '管理员注册成功' });
  } catch (err) {
    console.error('Admin Registration Error:', err);
    return res.status(500).send({ code: 500, message: '系统错误，注册失败' });
  }
};

/**
 * 管理员登录
 */
exports.login = async (req, res) => {
  const { username, password } = req.body;
  if (!username || !password) {
    return res.status(400).send({ code: 400, message: '请输入用户名和密码' });
  }

  try {
    const [results] = await pool.query('SELECT * FROM admin_users WHERE username = ?', [username]);
    if (results.length === 0) {
      return res.status(400).send({ code: 400, message: '账号或密码错误' });
    }

    const admin = results[0];
    if (admin.status === 0) {
      return res.status(403).send({ code: 403, message: '账号已被禁用' });
    }

    // 验证密码
    const isMatch = await bcrypt.compare(password, admin.password);
    if (!isMatch) {
      return res.status(400).send({ code: 400, message: '账号或密码错误' });
    }

    // 生成 Token (注意：管理端可以使用不同的 Payload 或者在 Payload 中标记角色)
    const token = sign({ 
      id: admin.id, 
      username: admin.username, 
      role: 'admin' 
    });

    return res.send({
      code: 200,
      message: '登录成功',
      data: {
        token,
        userInfo: {
          id: admin.id,
          username: admin.username,
          real_name: admin.real_name,
          avatar: admin.avatar ? `http://${process.env.DB_HOST}:${process.env.PORT}/uploads/${admin.avatar}` : null,
          role: 'admin'
        }
      }
    });
  } catch (err) {
    console.error('Admin Login Error:', err);
    return res.status(500).send({ code: 500, message: '系统错误，登录失败' });
  }
};

/**
 * 验证管理员 Token 有效性
 */
exports.verifyToken = async (req, res) => {
  try {
    // express-jwt 验证通过后，payload 挂载在 req.auth 上
    const { id, username, role } = req.auth;

    if (role !== 'admin') {
      return res.status(403).send({ code: 403, message: '非管理员身份' });
    }

    // 查询管理员是否仍然有效
    const [results] = await pool.query('SELECT id, username, real_name, avatar, status FROM admin_users WHERE id = ?', [id]);
    if (results.length === 0) {
      return res.status(401).send({ code: 401, message: '用户不存在' });
    }

    const admin = results[0];
    if (admin.status === 0) {
      return res.status(403).send({ code: 403, message: '账号已被禁用' });
    }

    return res.send({
      code: 200,
      message: 'Token 有效',
      data: {
        userInfo: {
          id: admin.id,
          username: admin.username,
          real_name: admin.real_name,
          avatar: admin.avatar ? `http://${process.env.DB_HOST}:${process.env.PORT}/uploads/${admin.avatar}` : null,
          role: 'admin'
        }
      }
    });
  } catch (err) {
    console.error('Admin Verify Token Error:', err);
    return res.status(500).send({ code: 500, message: '系统错误，验证失败' });
  }
};

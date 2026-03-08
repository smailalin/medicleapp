const pool = require('../config/database');
const { getIO } = require('../utils/socketHandler');
const crypto = require('crypto');

// 发起问诊 (HTTP 接口版本，也可以通过 WebSocket)
exports.createConsultation = async (req, res) => {
  try {
    const { user_id } = req.auth;
    const { chief_complaint } = req.body;

    if (!chief_complaint) {
      return res.status(400).send({ code: 400, message: '请填写主诉' });
    }

    const consultationId = crypto.randomUUID();

    const sql = 'INSERT INTO consultations (consultation_id, patient_id, chief_complaint, status) VALUES (?, ?, ?, ?)';
    await pool.query(sql, [consultationId, user_id, chief_complaint, 'pending']);

    return res.send({
      code: 200,
      message: '问诊创建成功',
      data: {
        consultation_id: consultationId,
        status: 'pending'
      }
    });
  } catch (err) {
    console.error('Create consultation error:', err);
    return res.status(500).send({ code: 500, message: '创建问诊失败' });
  }
};

// 获取等待队列（医生端）
exports.getPendingConsultations = async (req, res) => {
  try {
    const { user_id } = req.auth;

    // 验证是否为医生
    const [userResult] = await pool.query('SELECT role FROM users WHERE user_id = ?', [user_id]);
    if (userResult.length === 0 || userResult[0].role !== 'doctor') {
      return res.status(403).send({ code: 403, message: '无权限访问' });
    }

    // 查询所有 pending 状态的问诊
    const sql = `
      SELECT 
        c.consultation_id,
        c.patient_id,
        c.chief_complaint,
        c.created_at,
        u.username as patient_name,
        u.account as patient_account,
        u.avatar as patient_avatar
      FROM consultations c
      LEFT JOIN users u ON c.patient_id = u.user_id
      WHERE c.status = 'pending'
      ORDER BY c.created_at ASC
    `;
    
    const [consultations] = await pool.query(sql);

    // 处理头像 URL
    consultations.forEach(item => {
      if (item.patient_avatar) {
        item.patient_avatar = `http://${process.env.DB_HOST}:${process.env.PORT}/uploads/${item.patient_avatar}`;
      }
    });

    return res.send({
      code: 200,
      message: '获取成功',
      data: consultations
    });
  } catch (err) {
    console.error('Get pending consultations error:', err);
    return res.status(500).send({ code: 500, message: '获取等待队列失败' });
  }
};

// 医生接单
exports.acceptConsultation = async (req, res) => {
  try {
    const { user_id } = req.auth;
    const { consultation_id } = req.body;

    if (!consultation_id) {
      return res.status(400).send({ code: 400, message: '缺少问诊ID' });
    }

    // 验证是否为医生
    const [userResult] = await pool.query('SELECT role FROM users WHERE user_id = ?', [user_id]);
    if (userResult.length === 0 || userResult[0].role !== 'doctor') {
      return res.status(403).send({ code: 403, message: '无权限操作' });
    }

    // 检查问诊是否存在且状态为 pending
    const [consultation] = await pool.query(
      'SELECT * FROM consultations WHERE consultation_id = ? AND status = ?',
      [consultation_id, 'pending']
    );

    if (consultation.length === 0) {
      return res.status(400).send({ code: 400, message: '问诊不存在或已被接单' });
    }

    // 更新问诊状态
    await pool.query(
      'UPDATE consultations SET doctor_id = ?, status = ?, updated_at = NOW() WHERE consultation_id = ?',
      [user_id, 'active', consultation_id]
    );

    return res.send({
      code: 200,
      message: '接单成功',
      data: {
        consultation_id,
        status: 'active'
      }
    });
  } catch (err) {
    console.error('Accept consultation error:', err);
    return res.status(500).send({ code: 500, message: '接单失败' });
  }
};

// 获取我的问诊列表
exports.getMyConsultations = async (req, res) => {
  try {
    const { user_id } = req.auth;
    const { status } = req.query; // 可选：筛选状态

    // 检查用户角色
    const [userResult] = await pool.query('SELECT role FROM users WHERE user_id = ?', [user_id]);
    const isDoctor = userResult.length > 0 && userResult[0].role === 'doctor';

    let sql;
    let params;

    if (isDoctor) {
      // 医生：查看自己接单的问诊
      sql = `
        SELECT 
          c.*,
          u.username as patient_name,
          u.account as patient_account,
          u.avatar as patient_avatar,
          u.mobile as patient_mobile
        FROM consultations c
        LEFT JOIN users u ON c.patient_id = u.user_id
        WHERE c.doctor_id = ?
      `;
      params = [user_id];
    } else {
      // 患者：查看自己发起的问诊
      sql = `
        SELECT 
          c.*,
          u.username as doctor_name,
          u.account as doctor_account,
          u.avatar as doctor_avatar
        FROM consultations c
        LEFT JOIN users u ON c.doctor_id = u.user_id
        WHERE c.patient_id = ?
      `;
      params = [user_id];
    }

    // 如果指定了状态，添加状态筛选
    if (status) {
      sql += ' AND c.status = ?';
      params.push(status);
    }

    sql += ' ORDER BY c.created_at DESC';

    const [consultations] = await pool.query(sql, params);

    // 处理头像 URL
    consultations.forEach(item => {
      if (isDoctor && item.patient_avatar) {
        item.patient_avatar = `http://${process.env.DB_HOST}:${process.env.PORT}/uploads/${item.patient_avatar}`;
      } else if (!isDoctor && item.doctor_avatar) {
        item.doctor_avatar = `http://${process.env.DB_HOST}:${process.env.PORT}/uploads/${item.doctor_avatar}`;
      }
    });

    return res.send({
      code: 200,
      message: '获取成功',
      data: consultations
    });
  } catch (err) {
    console.error('Get my consultations error:', err);
    return res.status(500).send({ code: 500, message: '获取问诊列表失败' });
  }
};

// 获取问诊详情
exports.getConsultationDetail = async (req, res) => {
  try {
    const { user_id } = req.auth;
    const { consultation_id } = req.params;

    // 查询问诊详情
    const sql = `
      SELECT 
        c.*,
        p.username as patient_name,
        p.account as patient_account,
        p.avatar as patient_avatar,
        d.username as doctor_name,
        d.account as doctor_account,
        d.avatar as doctor_avatar
      FROM consultations c
      LEFT JOIN users p ON c.patient_id = p.user_id
      LEFT JOIN users d ON c.doctor_id = d.user_id
      WHERE c.consultation_id = ?
    `;

    const [consultation] = await pool.query(sql, [consultation_id]);

    if (consultation.length === 0) {
      return res.status(404).send({ code: 404, message: '问诊不存在' });
    }

    const consultationData = consultation[0];

    // 验证权限：只有参与者可以查看
    if (consultationData.patient_id !== user_id && consultationData.doctor_id !== user_id) {
      return res.status(403).send({ code: 403, message: '无权限查看' });
    }

    // 处理头像 URL
    if (consultationData.patient_avatar) {
      consultationData.patient_avatar = `http://${process.env.DB_HOST}:${process.env.PORT}/uploads/${consultationData.patient_avatar}`;
    }
    if (consultationData.doctor_avatar) {
      consultationData.doctor_avatar = `http://${process.env.DB_HOST}:${process.env.PORT}/uploads/${consultationData.doctor_avatar}`;
    }

    return res.send({
      code: 200,
      message: '获取成功',
      data: consultationData
    });
  } catch (err) {
    console.error('Get consultation detail error:', err);
    return res.status(500).send({ code: 500, message: '获取问诊详情失败' });
  }
};

// 获取问诊历史消息
exports.getConsultationMessages = async (req, res) => {
  try {
    const { user_id } = req.auth;
    const { consultation_id } = req.params;
    const { limit = 50, offset = 0 } = req.query;

    // 验证用户是否参与该问诊
    const [consultation] = await pool.query(
      'SELECT * FROM consultations WHERE consultation_id = ? AND (patient_id = ? OR doctor_id = ?)',
      [consultation_id, user_id, user_id]
    );

    if (consultation.length === 0) {
      return res.status(403).send({ code: 403, message: '无权限查看' });
    }

    // 查询消息
    const sql = `
      SELECT 
        m.*,
        u.username as sender_name,
        u.account as sender_account,
        u.avatar as sender_avatar
      FROM messages m
      LEFT JOIN users u ON m.sender_id = u.user_id
      WHERE m.consultation_id = ?
      ORDER BY m.created_at ASC
      LIMIT ? OFFSET ?
    `;

    const [messages] = await pool.query(sql, [consultation_id, parseInt(limit), parseInt(offset)]);

    // 处理头像 URL
    messages.forEach(msg => {
      if (msg.sender_avatar) {
        msg.sender_avatar = `http://${process.env.DB_HOST}:${process.env.PORT}/uploads/${msg.sender_avatar}`;
      }
    });

    return res.send({
      code: 200,
      message: '获取成功',
      data: messages
    });
  } catch (err) {
    console.error('Get consultation messages error:', err);
    return res.status(500).send({ code: 500, message: '获取消息失败' });
  }
};

// 结束问诊
exports.endConsultation = async (req, res) => {
  try {
    const { user_id } = req.auth;
    const { consultation_id } = req.params;

    // 验证用户是否参与该问诊
    const [consultation] = await pool.query(
      'SELECT * FROM consultations WHERE consultation_id = ? AND (patient_id = ? OR doctor_id = ?)',
      [consultation_id, user_id, user_id]
    );

    if (consultation.length === 0) {
      return res.status(403).send({ code: 403, message: '无权限操作' });
    }

    if (consultation[0].status === 'completed') {
      return res.status(400).send({ code: 400, message: '问诊已结束' });
    }

    // 更新问诊状态
    await pool.query(
      'UPDATE consultations SET status = ?, updated_at = NOW() WHERE consultation_id = ?',
      ['completed', consultation_id]
    );

    return res.send({
      code: 200,
      message: '问诊已结束',
      data: {
        consultation_id,
        status: 'completed'
      }
    });
  } catch (err) {
    console.error('End consultation error:', err);
    return res.status(500).send({ code: 500, message: '结束问诊失败' });
  }
};

// 取消问诊（患者在未接单前可取消）
exports.cancelConsultation = async (req, res) => {
  try {
    const { user_id } = req.auth;
    const { consultation_id } = req.params;

    // 验证是否为患者本人且问诊状态为 pending
    const [consultation] = await pool.query(
      'SELECT * FROM consultations WHERE consultation_id = ? AND patient_id = ? AND status = ?',
      [consultation_id, user_id, 'pending']
    );

    if (consultation.length === 0) {
      return res.status(400).send({ code: 400, message: '无法取消该问诊' });
    }

    // 更新问诊状态
    await pool.query(
      'UPDATE consultations SET status = ?, updated_at = NOW() WHERE consultation_id = ?',
      ['cancelled', consultation_id]
    );

    return res.send({
      code: 200,
      message: '问诊已取消',
      data: {
        consultation_id,
        status: 'cancelled'
      }
    });
  } catch (err) {
    console.error('Cancel consultation error:', err);
    return res.status(500).send({ code: 500, message: '取消问诊失败' });
  }
};


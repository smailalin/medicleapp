const pool = require('../config/database');
const { getIO, onlineUsers } = require('../utils/socketHandler');

/**
 * 获取相关工单列表 (待处理 + 我正在处理的)
 */
exports.getWaitingTickets = async (req, res) => {
  const adminId = req.auth.id;
  try {
    const sql = `
      SELECT t.*, u.username as user_name, u.avatar as user_avatar 
      FROM customer_service_tickets t
      JOIN users u ON t.user_id = u.user_id
      WHERE t.status = '待处理' 
      OR (t.status = '处理中' AND t.assigned_admin_id = ?)
      ORDER BY t.status DESC, t.created_at ASC
    `;
    const [results] = await pool.query(sql, [adminId]);
    return res.send({ code: 200, message: '获取成功', data: results });
  } catch (err) {
    console.error('Get Tickets Error:', err);
    return res.status(500).send({ code: 500, message: '获取工单列表失败' });
  }
};

/**
 * 接入工单
 */
exports.accessTicket = async (req, res) => {
  const { ticketId } = req.body;
  const adminId = req.auth.id; // 从管理员 token 中获取 ID

  if (!ticketId) {
    return res.status(400).send({ code: 400, message: '工单ID不能为空' });
  }

  try {
    const updateSql = 'UPDATE customer_service_tickets SET status = "处理中", assigned_admin_id = ? WHERE id = ? AND status = "待处理"';
    const [result] = await pool.query(updateSql, [adminId, ticketId]);

    if (result.affectedRows === 0) {
      return res.status(400).send({ code: 400, message: '接入失败，可能已被接手或工单不存在' });
    }

    return res.send({ code: 200, message: '接入成功' });
  } catch (err) {
    console.error('Access Ticket Error:', err);
    return res.status(500).send({ code: 500, message: '系统错误' });
  }
};

/**
 * 分页获取聊天记录
 * query: ticketId, offset, limit
 */
exports.getTicketMessages = async (req, res) => {
  const { ticketId, offset = 0, limit = 10 } = req.query;

  if (!ticketId) {
    return res.status(400).send({ code: 400, message: '工单ID不能为空' });
  }

  try {
    // 按时间倒序获取，实现“加载更多”是从旧到新
    const sql = `
      SELECT * FROM ticket_messages 
      WHERE ticket_id = ? 
      ORDER BY created_at DESC 
      LIMIT ? OFFSET ?
    `;
    const [results] = await pool.query(sql, [Number(ticketId), Number(limit), Number(offset)]);
    
    // 返回前反转一下，让前端渲染时是正序
    return res.send({ code: 200, message: '获取成功', data: results.reverse() });
  } catch (err) {
    console.error('Get Ticket Messages Error:', err);
    return res.status(500).send({ code: 500, message: '获取聊天记录失败' });
  }
};

/**
 * 发送消息
 */
exports.sendMessage = async (req, res) => {
  const { ticketId, content } = req.body;
  const adminId = req.auth.id;

  if (!ticketId || !content) {
    return res.status(400).send({ code: 400, message: '参数不完整' });
  }

  try {
    // 1. 存入数据库
    const insertSql = 'INSERT INTO ticket_messages (ticket_id, sender_id, sender_type, content) VALUES (?, ?, "ADMIN", ?)';
    await pool.query(insertSql, [ticketId, adminId, content]);

    // 2. 通过 Socket 实时推送
    // 获取工单对应的用户ID
    const [ticket] = await pool.query('SELECT user_id FROM customer_service_tickets WHERE id = ?', [ticketId]);
    if (ticket.length > 0) {
      const userId = ticket[0].user_id;
      const io = getIO();
      
      // 推送给该房间 (ticket_ID)
      const roomName = `ticket_${ticketId}`;
      io.to(roomName).emit('receiveTicketMessage', {
        ticketId,
        sender_id: adminId,
        sender_type: 'ADMIN',
        content,
        created_at: new Date()
      });
    }

    return res.send({ code: 200, message: '发送成功' });
  } catch (err) {
    console.error('Send Message Error:', err);
    return res.status(500).send({ code: 500, message: '发送失败' });
  }
};

/**
 * 结束会话 (解决工单)
 */
exports.resolveTicket = async (req, res) => {
  const { ticketId } = req.body;
  const adminId = req.auth.id;

  if (!ticketId) {
    return res.status(400).send({ code: 400, message: '工单ID不能为空' });
  }

  try {
    const sql = 'UPDATE customer_service_tickets SET status = "已解决" WHERE id = ? AND assigned_admin_id = ?';
    const [result] = await pool.query(sql, [ticketId, adminId]);

    if (result.affectedRows === 0) {
      return res.status(400).send({ code: 400, message: '结束会话失败，工单不存在或由他人处理' });
    }

    // 可选：发送一条系统消息告知用户会话已结束
    const systemMsgSql = 'INSERT INTO ticket_messages (ticket_id, sender_id, sender_type, content) VALUES (?, 0, "ADMIN", "本次会话已结束，感谢您的咨询。")';
    await pool.query(systemMsgSql, [ticketId]);

    // 通知 Socket 房间
    const io = getIO();
    io.to(`ticket_${ticketId}`).emit('ticketResolved', { ticketId });

    return res.send({ code: 200, message: '会话已结束' });
  } catch (err) {
    console.error('Resolve Ticket Error:', err);
    return res.status(500).send({ code: 500, message: '系统错误' });
  }
};

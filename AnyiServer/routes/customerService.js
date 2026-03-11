const express = require('express');
const router = express.Router();
const pool = require('../config/database');
const { getIO } = require('../utils/socketHandler');
const { TICKET_STATUS } = require('../controller/customerService');

router.post('/create-ticket', async (req, res) => {
  const userId = req.auth.user_id;
  const { type = '咨询', title = '用户咨询', content = '' } = req.body;

  if (!userId) {
    return res.status(401).send({ code: 401, message: '请先登录' });
  }

  try {
    const checkSql = 'SELECT id, status FROM customer_service_tickets WHERE user_id = ? AND status IN (?, ?)';
    const [existing] = await pool.query(checkSql, [userId, TICKET_STATUS.PENDING, TICKET_STATUS.PROCESSING]);
    
    if (existing.length > 0) {
      const [ticketInfo] = await pool.query(`
        SELECT t.*, u.username as user_name, u.avatar as user_avatar
        FROM customer_service_tickets t
        JOIN users u ON t.user_id = u.user_id
        WHERE t.id = ?
      `, [existing[0].id]);
      return res.send({ code: 200, message: '您已有正在处理中的客服工单', data: ticketInfo[0] });
    }

    const insertSql = `
      INSERT INTO customer_service_tickets (user_id, type, title, content, status)
      VALUES (?, ?, ?, ?, ?)
    `;
    const [result] = await pool.query(insertSql, [userId, type, title, content, TICKET_STATUS.PENDING]);

    const ticketId = result.insertId;

    const [ticket] = await pool.query(`
      SELECT t.*, u.username as user_name, u.avatar as user_avatar
      FROM customer_service_tickets t
      JOIN users u ON t.user_id = u.user_id
      WHERE t.id = ?
    `, [ticketId]);

    const io = getIO();
    io.emit('newTicketArrived', { ticketId, userId });

    return res.send({ code: 200, message: '工单创建成功', data: ticket[0] });
  } catch (err) {
    console.error('Create Ticket Error:', err);
    return res.status(500).send({ code: 500, message: '创建工单失败' });
  }
});

router.get('/current-ticket', async (req, res) => {
  const userId = req.auth.user_id;

  if (!userId) {
    return res.status(401).send({ code: 401, message: '请先登录' });
  }

  try {
    const sql = `
      SELECT t.*, u.username as user_name, u.avatar as user_avatar
      FROM customer_service_tickets t
      JOIN users u ON t.user_id = u.user_id
      WHERE t.user_id = ? AND t.status IN (?, ?)
      ORDER BY t.created_at DESC
      LIMIT 1
    `;
    const [results] = await pool.query(sql, [userId, TICKET_STATUS.PENDING, TICKET_STATUS.PROCESSING]);

    if (results.length === 0) {
      return res.send({ code: 200, message: '暂无进行中的工单', data: null });
    }

    return res.send({ code: 200, message: '获取成功', data: results[0] });
  } catch (err) {
    console.error('Get Current Ticket Error:', err);
    return res.status(500).send({ code: 500, message: '获取工单失败' });
  }
});

router.get('/messages', async (req, res) => {
  const { ticketId, offset = 0, limit = 20 } = req.query;
  const userId = req.auth.user_id;

  if (!ticketId) {
    return res.status(400).send({ code: 400, message: '工单 ID 不能为空' });
  }

  try {
    const [ticketCheck] = await pool.query(
      'SELECT * FROM customer_service_tickets WHERE id = ? AND user_id = ?',
      [ticketId, userId]
    );

    if (ticketCheck.length === 0) {
      return res.status(403).send({ code: 403, message: '无权访问此工单' });
    }

    const sql = `
      SELECT * FROM ticket_messages 
      WHERE ticket_id = ? 
      ORDER BY created_at DESC 
      LIMIT ? OFFSET ?
    `;
    const [results] = await pool.query(sql, [Number(ticketId), Number(limit), Number(offset)]);
    
    return res.send({ code: 200, message: '获取成功', data: results.reverse() });
  } catch (err) {
    console.error('Get Ticket Messages Error:', err);
    return res.status(500).send({ code: 500, message: '获取聊天记录失败' });
  }
});

router.post('/send-message', async (req, res) => {
  const { ticketId, content } = req.body;
  const userId = req.auth.user_id;

  if (!ticketId || !content) {
    return res.status(400).send({ code: 400, message: '参数不完整' });
  }

  try {
    const [ticket] = await pool.query(
      'SELECT * FROM customer_service_tickets WHERE id = ? AND user_id = ?',
      [ticketId, userId]
    );

    if (ticket.length === 0) {
      return res.status(403).send({ code: 403, message: '无权访问此工单' });
    }

    if (ticket[0].status !== TICKET_STATUS.PROCESSING) {
      return res.status(400).send({ code: 400, message: '客服尚未接入，请等待人工客服接入' });
    }

    const insertSql = 'INSERT INTO ticket_messages (ticket_id, sender_id, sender_type, content) VALUES (?, ?, "USER", ?)';
    await pool.query(insertSql, [ticketId, userId, content]);

    const io = getIO();
    const roomName = `ticket_${ticketId}`;
    io.to(roomName).emit('receiveTicketMessage', {
      ticketId,
      sender_id: userId,
      sender_type: 'USER',
      content,
      created_at: new Date()
    });

    return res.send({ code: 200, message: '发送成功' });
  } catch (err) {
    console.error('Send Message Error:', err);
    return res.status(500).send({ code: 500, message: '发送失败' });
  }
});

router.get('/my-tickets', async (req, res) => {
  const userId = req.auth.user_id;

  try {
    const sql = `
      SELECT t.*, u.username as user_name, u.avatar as user_avatar
      FROM customer_service_tickets t
      JOIN users u ON t.user_id = u.user_id
      WHERE t.user_id = ?
      ORDER BY t.created_at DESC
    `;
    const [results] = await pool.query(sql, [userId]);

    return res.send({ code: 200, message: '获取成功', data: results });
  } catch (err) {
    console.error('Get My Tickets Error:', err);
    return res.status(500).send({ code: 500, message: '获取工单列表失败' });
  }
});

router.get('/status', async (req, res) => {
  const userId = req.auth.user_id;

  try {
    const sql = `
      SELECT id as ticketId, status 
      FROM customer_service_tickets 
      WHERE user_id = ? AND status IN (?, ?)
      LIMIT 1
    `;
    const [rows] = await pool.query(sql, [userId, TICKET_STATUS.PENDING, TICKET_STATUS.PROCESSING]);
    
    if (rows.length > 0) {
      return res.send({ code: 200, data: rows[0] });
    }
    return res.send({ code: 200, data: null });
  } catch (err) {
    console.error('Get user active ticket error:', err);
    return res.status(500).send({ code: 500, message: '获取状态失败' });
  }
});

module.exports = router;

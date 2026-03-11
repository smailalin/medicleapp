const pool = require('../config/database');
const { redisClient } = require('../config/redis');
const { getIO } = require('../utils/socketHandler');

const TICKET_STATUS = Object.freeze({
  PENDING: '待处理',
  PROCESSING: '处理中',
  RESOLVED: '已解决',
  CLOSED: '已关闭',
});

// 导出常量供其他控制器使用
exports.TICKET_STATUS = TICKET_STATUS;

const MESSAGE_CACHE_SIZE = 20;
const MESSAGE_CACHE_TTL_SECONDS = 24 * 60 * 60;

const getMessageCacheKey = (ticketId) => `customer_service:ticket:${ticketId}:recent_messages`;
const isRedisReady = () => Boolean(redisClient?.isOpen);

const readRecentMessagesCache = async (ticketId) => {
  if (!isRedisReady()) return null;

  try {
    const raw = await redisClient.get(getMessageCacheKey(ticketId));
    if (!raw) return null;

    const parsed = JSON.parse(raw);
    return Array.isArray(parsed) ? parsed : null;
  } catch (err) {
    console.error('Read message cache error:', err);
    return null;
  }
};

const writeRecentMessagesCache = async (ticketId, messages) => {
  if (!isRedisReady()) return;

  try {
    await redisClient.set(
      getMessageCacheKey(ticketId),
      JSON.stringify(messages),
      { EX: MESSAGE_CACHE_TTL_SECONDS }
    );
  } catch (err) {
    console.error('Write message cache error:', err);
  }
};

const refreshRecentMessagesCacheFromDB = async (ticketId) => {
  const sql = `
    SELECT * FROM ticket_messages
    WHERE ticket_id = ?
    ORDER BY id DESC
    LIMIT ?
  `;

  const [rows] = await pool.query(sql, [Number(ticketId), MESSAGE_CACHE_SIZE]);
  const recentMessages = rows.reverse();
  await writeRecentMessagesCache(ticketId, recentMessages);

  return recentMessages;
};

const getTicketAccess = async (ticketId, adminId) => {
  const [tickets] = await pool.query(
    'SELECT id, status, assigned_admin_id FROM customer_service_tickets WHERE id = ?',
    [ticketId]
  );

  if (tickets.length === 0) {
    return { exists: false, canAccess: false, ticket: null };
  }

  const ticket = tickets[0];
  const assignedAdminId =
    ticket.assigned_admin_id === null ? null : Number(ticket.assigned_admin_id);

  const canAccess =
    ticket.status === TICKET_STATUS.PENDING ||
    assignedAdminId === Number(adminId);

  return { exists: true, canAccess, ticket };
};

/**
 * 申请人工客服
 */
exports.applyForHumanService = async (req, res) => {
  const { user_id } = req.auth;
  const { title = '人工客服申请', content = '用户申请转人工服务' } = req.body;

  try {
    // 检查是否有未结束的工单
    const checkSql = 'SELECT id FROM customer_service_tickets WHERE user_id = ? AND status IN (?, ?)';
    const [existing] = await pool.query(checkSql, [user_id, TICKET_STATUS.PENDING, TICKET_STATUS.PROCESSING]);
    
    if (existing.length > 0) {
      return res.send({ code: 200, message: '您已有正在处理中的客服申请', data: { ticketId: existing[0].id } });
    }

    // 创建新工单
    const insertSql = 'INSERT INTO customer_service_tickets (user_id, title, content, type, status) VALUES (?, ?, ?, "人工客服", ?)';
    const [result] = await pool.query(insertSql, [user_id, title, content, TICKET_STATUS.PENDING]);
    const ticketId = result.insertId;

    // 通知管理端（如果有 Socket.io 全局通知逻辑可以在这里触发）
    const io = getIO();
    io.emit('newTicketArrived', { ticketId, user_id });

    return res.send({ code: 200, message: '申请成功，请耐心等待客服接入', data: { ticketId } });
  } catch (err) {
    console.error('Apply for human service error:', err);
    return res.status(500).send({ code: 500, message: '申请失败，请稍后重试' });
  }
};

/**
 * 用户发送消息给客服
 */
exports.userSendMessage = async (req, res) => {
  const { user_id } = req.auth;
  const { ticketId, content } = req.body;

  if (!ticketId || !content) {
    return res.status(400).send({ code: 400, message: '参数不完整' });
  }

  try {
    const [tickets] = await pool.query(
      'SELECT id, status FROM customer_service_tickets WHERE id = ? AND user_id = ?',
      [ticketId, user_id]
    );

    if (tickets.length === 0) {
      return res.status(404).send({ code: 404, message: '工单不存在' });
    }

    if (tickets[0].status !== TICKET_STATUS.PROCESSING) {
      return res.status(400).send({ code: 400, message: '客服尚未接入或已结束会话' });
    }

    const insertSql = 'INSERT INTO ticket_messages (ticket_id, sender_id, sender_type, content) VALUES (?, ?, "USER", ?)';
    await pool.query(insertSql, [ticketId, user_id, content]);

    await refreshRecentMessagesCacheFromDB(ticketId);

    const io = getIO();
    io.to(`ticket_${ticketId}`).emit('receiveTicketMessage', {
      ticketId,
      sender_id: user_id,
      sender_type: 'USER',
      content,
      created_at: new Date(),
    });

    return res.send({ code: 200, message: '发送成功' });
  } catch (err) {
    console.error('User send message error:', err);
    return res.status(500).send({ code: 500, message: '发送失败' });
  }
};

/**
 * 获取用户的活跃工单状态 (待处理或处理中)
 */
exports.getUserActiveTicket = async (req, res) => {
  const { user_id } = req.auth;
  try {
    const sql = `
      SELECT id as ticketId, status 
      FROM customer_service_tickets 
      WHERE user_id = ? AND status IN (?, ?)
      LIMIT 1
    `;
    const [rows] = await pool.query(sql, [user_id, TICKET_STATUS.PENDING, TICKET_STATUS.PROCESSING]);
    
    if (rows.length > 0) {
      return res.send({ code: 200, data: rows[0] });
    }
    return res.send({ code: 200, data: null });
  } catch (err) {
    console.error('Get user active ticket error:', err);
    return res.status(500).send({ code: 500, message: '获取状态失败' });
  }
};

/**
 * 获取相关工单列表（待处理 + 当前客服负责的处理中/已解决/已关闭）
 */
exports.getWaitingTickets = async (req, res) => {
  const adminId = req.auth.id;

  try {
    const sql = `
      SELECT t.*, u.username as user_name, u.avatar as user_avatar
      FROM customer_service_tickets t
      JOIN users u ON t.user_id = u.user_id
      WHERE t.status = ?
      OR (t.assigned_admin_id = ? AND t.status IN (?, ?, ?))
      ORDER BY
        CASE t.status
          WHEN ? THEN 1
          WHEN ? THEN 2
          WHEN ? THEN 3
          WHEN ? THEN 4
          ELSE 5
        END,
        COALESCE(t.updated_at, t.created_at) DESC
    `;

    const [results] = await pool.query(sql, [
      TICKET_STATUS.PENDING,
      adminId,
      TICKET_STATUS.PROCESSING,
      TICKET_STATUS.RESOLVED,
      TICKET_STATUS.CLOSED,
      TICKET_STATUS.PENDING,
      TICKET_STATUS.PROCESSING,
      TICKET_STATUS.RESOLVED,
      TICKET_STATUS.CLOSED,
    ]);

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
  const adminId = req.auth.id;
  const ticketIdNum = Number(ticketId);

  if (!ticketIdNum) {
    return res.status(400).send({ code: 400, message: '工单ID不能为空' });
  }

  try {
    const updateSql = 'UPDATE customer_service_tickets SET status = ?, assigned_admin_id = ? WHERE id = ? AND status = ?';
    const [result] = await pool.query(updateSql, [
      TICKET_STATUS.PROCESSING,
      adminId,
      ticketIdNum,
      TICKET_STATUS.PENDING,
    ]);

    if (result.affectedRows === 0) {
      return res.status(400).send({ code: 400, message: '接入失败，可能已被接手或工单不存在' });
    }

    const io = getIO();
    io.emit('ticketAccessed', { ticketId: ticketIdNum, adminId });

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
  const { ticketId, offset = 0, limit = MESSAGE_CACHE_SIZE } = req.query;
  const adminId = req.auth ? req.auth.id : null;
  const userIdFromToken = req.auth ? req.auth.user_id : null;

  const ticketIdNum = Number(ticketId);
  const parsedOffset = Math.max(Number(offset) || 0, 0);
  const parsedLimit = Math.min(Math.max(Number(limit) || MESSAGE_CACHE_SIZE, 1), 100);

  if (!ticketIdNum) {
    return res.status(400).send({ code: 400, message: '工单ID不能为空' });
  }

  try {
    // 获取工单基本信息用于权限检查
    const [tickets] = await pool.query(
      'SELECT id, user_id, status, assigned_admin_id FROM customer_service_tickets WHERE id = ?',
      [ticketIdNum]
    );

    if (tickets.length === 0) {
      return res.status(404).send({ code: 404, message: '工单不存在' });
    }

    const ticket = tickets[0];

    // 权限检查：如果是管理员，必须是 assigned_admin_id 或者是待处理状态；如果是普通用户，必须是 user_id 匹配
    let hasPermission = false;
    if (adminId) {
      // 管理员权限逻辑
      hasPermission = ticket.status === TICKET_STATUS.PENDING || Number(ticket.assigned_admin_id) === Number(adminId);
    } else if (userIdFromToken) {
      // 用户端权限逻辑
      hasPermission = ticket.user_id === userIdFromToken;
    }

    if (!hasPermission) {
      return res.status(403).send({ code: 403, message: '无权限查看该工单消息' });
    }

    if (parsedOffset === 0) {
      const cached = await readRecentMessagesCache(ticketIdNum);
      if (cached) {
        const data =
          parsedLimit >= cached.length
            ? cached
            : cached.slice(cached.length - parsedLimit);
        return res.send({ code: 200, message: '获取成功', data });
      }
    }

    const sql = `
      SELECT * FROM ticket_messages
      WHERE ticket_id = ?
      ORDER BY id DESC
      LIMIT ? OFFSET ?
    `;
    const [rows] = await pool.query(sql, [ticketIdNum, parsedLimit, parsedOffset]);
    const orderedResults = rows.reverse();

    if (parsedOffset === 0) {
      if (parsedLimit === MESSAGE_CACHE_SIZE) {
        await writeRecentMessagesCache(ticketIdNum, orderedResults);
      } else {
        await refreshRecentMessagesCacheFromDB(ticketIdNum);
      }
    }

    return res.send({ code: 200, message: '获取成功', data: orderedResults });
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

  const ticketIdNum = Number(ticketId);
  const messageContent = String(content || '').trim();

  if (!ticketIdNum || !messageContent) {
    return res.status(400).send({ code: 400, message: '参数不完整' });
  }

  try {
    const ticketAccess = await getTicketAccess(ticketIdNum, adminId);
    if (!ticketAccess.exists) {
      return res.status(404).send({ code: 404, message: '工单不存在' });
    }

    if (
      !ticketAccess.canAccess ||
      ticketAccess.ticket.status !== TICKET_STATUS.PROCESSING
    ) {
      return res.status(400).send({ code: 400, message: '当前工单不可发送消息' });
    }

    const insertSql = 'INSERT INTO ticket_messages (ticket_id, sender_id, sender_type, content) VALUES (?, ?, "ADMIN", ?)';
    const [insertResult] = await pool.query(insertSql, [ticketIdNum, adminId, messageContent]);
    const [insertedRows] = await pool.query('SELECT * FROM ticket_messages WHERE id = ?', [insertResult.insertId]);
    const insertedMessage = insertedRows[0];

    await refreshRecentMessagesCacheFromDB(ticketIdNum);

    const io = getIO();
    io.to(`ticket_${ticketIdNum}`).emit('receiveTicketMessage', {
      ticketId: ticketIdNum,
      sender_id: insertedMessage?.sender_id || String(adminId),
      sender_type: insertedMessage?.sender_type || 'ADMIN',
      content: insertedMessage?.content || messageContent,
      created_at: insertedMessage?.created_at || new Date(),
    });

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
  const ticketIdNum = Number(ticketId);

  if (!ticketIdNum) {
    return res.status(400).send({ code: 400, message: '工单ID不能为空' });
  }

  try {
    const sql = 'UPDATE customer_service_tickets SET status = ?, updated_at = NOW() WHERE id = ? AND assigned_admin_id = ? AND status = ?';
    const [result] = await pool.query(sql, [
      TICKET_STATUS.RESOLVED,
      ticketIdNum,
      adminId,
      TICKET_STATUS.PROCESSING,
    ]);

    if (result.affectedRows === 0) {
      return res.status(400).send({ code: 400, message: '结束会话失败，工单不存在或由他人处理' });
    }

    const systemMsgSql = 'INSERT INTO ticket_messages (ticket_id, sender_id, sender_type, content) VALUES (?, 0, "ADMIN", "本次会话已结束，感谢您的咨询。")';
    const [insertResult] = await pool.query(systemMsgSql, [ticketIdNum]);
    const [systemRows] = await pool.query('SELECT * FROM ticket_messages WHERE id = ?', [insertResult.insertId]);
    const systemMessage = systemRows[0];

    await refreshRecentMessagesCacheFromDB(ticketIdNum);

    const io = getIO();
    io.to(`ticket_${ticketIdNum}`).emit('receiveTicketMessage', {
      ticketId: ticketIdNum,
      sender_id: systemMessage?.sender_id || '0',
      sender_type: systemMessage?.sender_type || 'ADMIN',
      content: systemMessage?.content || '本次会话已结束，感谢您的咨询。',
      created_at: systemMessage?.created_at || new Date(),
    });
    io.to(`ticket_${ticketIdNum}`).emit('ticketResolved', { ticketId: ticketIdNum });

    return res.send({ code: 200, message: '会话已结束' });
  } catch (err) {
    console.error('Resolve Ticket Error:', err);
    return res.status(500).send({ code: 500, message: '系统错误' });
  }
};

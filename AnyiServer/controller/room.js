const pool = require('../config/database');

const {joinImgPath,joinImgPaths} = require('../utils/imgjoin.js');
const { getIO, onlineUsers } = require('../utils/socketHandler')
exports.getconsultationinfo = async(req,res) =>{
    // 根据订单id获取到详细的问诊信息
    const {order_no,user_id} = req.body;
    // const {user_id} = req.auth;

    try {
        // 查询consultation_info表并关联chat_sessions获取session_id，以及关联users获取患者和医生信息
        const [rows] = await pool.query(
            `SELECT 
                ci.*, 
                cs.id as session_id,
                cs.doctor_id,
                u.avatar,
                du.username as doctor_name,
                du.avatar as doctor_avatar,
                du.title as doctor_title
             FROM consultation_info ci
             LEFT JOIN chat_sessions cs ON ci.order_no = cs.order_no
             LEFT JOIN users u ON u.user_id = ci.user_id
             LEFT JOIN users du ON du.user_id = cs.doctor_id
             WHERE ci.order_no = ? AND ci.user_id = ?`,
            [order_no, user_id]
        );

        if (rows[0]) {
            if (rows[0].avatar) rows[0].avatar = joinImgPath(rows[0].avatar, req);
            if (rows[0].doctor_avatar) rows[0].doctor_avatar = joinImgPath(rows[0].doctor_avatar, req);
        }

        res.send({code:200,message:'查询成功',data:rows[0]})
    }catch(err) {
        console.log(err);
        res.send({code:500,message:'服务器错误'})
    }
}

exports.chatSessions = async(req,res) =>{
    const {user_id} = req.auth;
    const {order_no} = req.body;
    try {
      // 首先检查chat_sessions表是否存在user_id和order_no等于我传进来的数据，有就是存在不需要插入，没有则插入数据
      const [rows] = await pool.query(
        'SELECT * FROM chat_sessions WHERE user_id = ? AND order_no = ?',
        [user_id, order_no]
      );
      if (rows.length > 0) {
        res.send({code:200,message:'查询成功',data:rows[0]})
      }else {
        // 如果不存在则插入数据
        const [result] = await pool.query(
          'INSERT INTO chat_sessions (user_id, order_no) VALUES (?, ?)',
          [user_id, order_no]
        );
        res.send({code:200,message:'创建成功',data:result})
      }
    }catch(err) {
        console.log(err);
        res.send({code:500,message:'服务器错误'})
    }
}

exports.getUserSessions = async (req, res) => {
    const { user_id } = req.auth

    try {
        const [rows] = await pool.query(
            `SELECT
               cs.id,
               cs.id as session_id,
               cs.order_no,
               cs.user_id,
               cs.doctor_id,
               cs.status,
               DATE_FORMAT(cs.created_at, '%Y-%m-%d %H:%i:%s') as created_at,
               u.avatar   AS doctor_avatar,
               u.username AS doctor_username,
               u.title,
               u.hospital_name
             FROM chat_sessions cs
             LEFT JOIN users u
               ON u.user_id = cs.doctor_id
             WHERE cs.user_id = ?`,
            [user_id]
        )

        rows.forEach(row => {
            if (row.doctor_avatar) {
                row.doctor_avatar = joinImgPath(row.doctor_avatar, req)
            }
        })

        res.send({ code: 200, message: '查询问诊咨询列表成功', data: rows })
    } catch (err) {
        console.log(err)
        res.send({ code: 500, message: '服务器错误' })
    }
}






// 获取所有待接入的问诊会话（医生端）
exports.getPendingSessions = async (req, res) => {
  try {
    const [rows] = await pool.query(
      `SELECT
         cs.*,                                 -- 会话基础信息
         ci.real_name,
         ci.gender,
         ci.birthday,
         ci.illness,
         ci.medical_history,
         ci.allergies,
         ci.attachments,
         ci.contact_phone,
         DATE_FORMAT(ci.created_at, '%Y-%m-%d %H:%i:%s') as consultation_created_at,
         co.price,
         co.service_type,
         co.service_name,
         co.order_status,
         co.pay_time,
         DATE_FORMAT(co.created_at, '%Y-%m-%d %H:%i:%s') as order_created_at,
         u.avatar,
         u.user_id
       FROM chat_sessions cs
       LEFT JOIN consultation_orders co
         ON cs.order_no = co.order_no
       LEFT JOIN consultation_info ci
         ON ci.order_no = cs.order_no
       LEFT JOIN users u
         ON u.user_id = cs.user_id
       WHERE cs.status = '待接入'
       ORDER BY cs.created_at DESC`
    );

    // 处理图片链接和头像
        rows.forEach(row => {
            if (row.avatar) {
                row.avatar = joinImgPath(row.avatar, req);
            }
        });
    res.send({ code: 200, message: '查询成功', data: rows });
  } catch (err) {
    console.log(err);
    res.send({ code: 500, message: '服务器错误' });
  }
};

// 医生接诊
exports.acceptSession = async (req, res) => {

  const { order_no } = req.body
  const { user_id } = req.auth
  const doctor_id = user_id

  try {
    const [result] = await pool.query(
      "UPDATE chat_sessions SET status = '接诊中', doctor_id = ? WHERE order_no = ?",
      [doctor_id, order_no]
    )

    if (result.affectedRows > 0) {
      const io = getIO()

      io.to(order_no).emit('sessionAccepted', {
        order_no,
        doctor_id,
      })

      // 发射通用的状态变更事件
      io.to(order_no).emit('statusChange', {
        order_no,
        status: '接诊中'
      })

      const [rows] = await pool.query(
        'SELECT user_id FROM chat_sessions WHERE order_no = ?',
        [order_no]
      )
      const patientId = rows[0] && rows[0].user_id
      const patientSocket = onlineUsers.get(patientId)
      if (patientSocket) {
        patientSocket.emit('sessionAccepted', {
          order_no,
          doctor_id,
        })
        patientSocket.emit('statusChange', {
          order_no,
          status: '接诊中'
        })
      }

      res.send({ code: 200, message: '已成功接诊' })
    } else {
      res.send({ code: 400, message: '接诊失败，订单可能不存在' })
    }
  } catch (err) {
    console.log(err)
    res.send({ code: 500, message: '服务器错误' })
  }
}


// 根据医生user_id获取医生自己的接诊列表
exports.getAcceptSessions = async (req, res) => {
  const { user_id } = req.auth
  try {
    const [rows] = await pool.query(
      `SELECT
         cs.id as session_id,
         cs.*,                                 -- 会话基础信息
         ci.real_name,
         ci.gender,
         ci.birthday,
         ci.illness,
         ci.medical_history,
         ci.allergies,
         ci.attachments,
         ci.contact_phone,
         DATE_FORMAT(ci.created_at, '%Y-%m-%d %H:%i:%s') as consultation_created_at,
         co.price,
         co.service_type,
         co.service_name,
         co.order_status,
         co.pay_time,
         DATE_FORMAT(co.created_at, '%Y-%m-%d %H:%i:%s') as order_created_at,
         u.avatar,
         u.user_id
       FROM chat_sessions cs
       LEFT JOIN consultation_orders co
         ON cs.order_no = co.order_no
       LEFT JOIN consultation_info ci
         ON ci.order_no = cs.order_no
       LEFT JOIN users u
         ON u.user_id = cs.user_id
       WHERE cs.status = '接诊中' AND cs.doctor_id = ?
       ORDER BY cs.created_at DESC`,
       [user_id]
    );

    // 处理图片链接和头像
        rows.forEach(row => {
            if (row.avatar) {
                row.avatar = joinImgPath(row.avatar, req);
            }
        });
    res.send({ code: 200, message: '查询接诊用户成功', data: rows });
  } catch (err) {
    console.log(err);
    res.send({ code: 500, message: '服务器错误' });
  }
};


// 发送消息
exports.sendMessage = async (req, res) => {
  const { session_id, sender_type, sender_id, message_type, content } = req.body

  // 基本参数校验
  if (!session_id || !sender_type || !sender_id || !content) {
    return res.send({ code: 400, message: '缺少必要参数' })
  }

  try {
    // 校验会话是否存在
    const [sessionRows] = await pool.query('SELECT * FROM chat_sessions WHERE id = ?', [
      session_id,
    ])

    if (!sessionRows.length) {
      return res.send({ code: 404, message: '会话不存在' })
    }

    const session = sessionRows[0]
    // 自动时长校验：如果已接诊，判断是否超过 30 分钟
    if (session.status === '接诊中' && session.start_time) {
      const TOTAL_TIME = 30 * 60
      const elapsed = (Date.now() - new Date(session.start_time).getTime()) / 1000
      if (elapsed >= TOTAL_TIME) {
        // 自动更新状态为结束
        await pool.query(
          "UPDATE chat_sessions SET status = '接诊结束', ended_at = NOW() WHERE id = ?",
          [session_id]
        )
        return res.send({ code: 403, message: '问诊已超过 30 分钟，会话已自动结束' })
      }
    } else if (session.status === '接诊结束') {
      return res.send({ code: 403, message: '问诊已结束，无法发送消息' })
    }

    const msgType = message_type || 'TEXT' // 默认 TEXT

    // 插入消息记录
    const [result] = await pool.query(
      'INSERT INTO chat_messages (session_id, sender_id, sender_type, message_type, content) VALUES (?, ?, ?, ?, ?)',
      [session_id, sender_id, sender_type, msgType, content]
    )

    const insertId = result.insertId

    // 查询插入后的完整消息数据返回给前端
    const [rows] = await pool.query(
      'SELECT message_id, session_id, sender_id, sender_type, message_type, content, created_at, is_read FROM chat_messages WHERE message_id = ?',
      [insertId]
    )

    const messageData = rows[0]
    // 如果是图片或视频消息，拼接完整路径后再推送
    if ((messageData.message_type === 'IMAGE' || messageData.message_type === 'VIDEO') && messageData.content) {
      messageData.content = joinImgPath(messageData.content, req)
    }

    // 通过 Socket.IO 实时推送消息
    try {
      const io = getIO()
      const order_no = String(sessionRows[0].order_no).trim()
      console.log(`[Socket] 准备向房间 ${order_no} 推送消息:`, messageData.content)
      // 使用 io.to(order_no).emit 会发送给包括发送者在内的房间内所有人
      io.to(order_no).emit('receiveMessage', messageData)
    } catch (socketErr) {
      console.error('Socket.IO 推送失败:', socketErr.message)
    }

    res.send({ code: 200, message: '发送成功', data: messageData })
  } catch (err) {
    console.log(err)
    res.send({ code: 500, message: '服务器错误' })
  }
}

const path = require('path');
const fs = require('fs');

// 获取会话所有消息
exports.getChatMessages = async (req, res) => {
  const { session_id } = req.params

  try {
    const [rows] = await pool.query(
      "SELECT message_id, session_id, sender_id, sender_type, message_type, content, DATE_FORMAT(created_at, '%Y-%m-%d %H:%i:%s') as created_at, is_read FROM chat_messages WHERE session_id = ? ORDER BY created_at ASC",
      [session_id]
    )
    
    // 处理图片或视频类型的消息内容，拼接完整 URL
    rows.forEach(row => {
      if ((row.message_type === 'IMAGE' || row.message_type === 'VIDEO') && row.content) {
        row.content = joinImgPath(row.content, req);
      }
    });

    res.send({ code: 200, message: '获取成功', data: rows })
  } catch (err) {
    console.log(err)
    res.send({ code: 500, message: '服务器错误' })
  }
}

// 文件上传（图片/视频）
exports.uploadImage = async (req, res) => {
    if (!req.file) {
        return res.send({ code: 400, message: '请上传文件' });
    }

    const filename = req.file.filename;
    const fileUrl = joinImgPath(filename, req);

    res.send({
        code: 200,
        message: '上传成功',
        data: {
            filename: filename,
            url: fileUrl
        }
    });
};

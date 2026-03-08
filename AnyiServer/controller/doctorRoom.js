const pool = require('../config/database');
const { joinImgPath } = require('../utils/imgjoin.js');
const { getIO, onlineUsers } = require('../utils/socketHandler');

// 自动结诊检查并更新
const checkAndCloseSession = async (session) => {
    if (session.status === '接诊中' && session.start_time) {
        const TOTAL_TIME = 30 * 60; 
        const start = new Date(session.start_time).getTime();
        const now = Date.now();
        const elapsed = (now - start) / 1000;
        
        if (elapsed >= TOTAL_TIME) {
            await pool.query(
                "UPDATE chat_sessions SET status = '接诊结束', ended_at = NOW() WHERE id = ?",
                [session.id || session.session_id]
            );
            return true;
        }
    }
    return false;
};

// 计算剩余倒计时（秒）
const calculateCountdown = (startTime) => {
    if (!startTime) return 0;
    const TOTAL_TIME = 30 * 60; // 30分钟
    const start = new Date(startTime).getTime();
    const now = Date.now();
    const elapsed = Math.floor((now - start) / 1000);
    return Math.max(0, TOTAL_TIME - elapsed);
};

// 获取待接入列表
exports.getPendingSessions = async (req, res) => {
    try {
        const [rows] = await pool.query(
            `SELECT
         cs.*,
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
       LEFT JOIN consultation_orders co ON cs.order_no = co.order_no
       LEFT JOIN consultation_info ci ON ci.order_no = cs.order_no
       LEFT JOIN users u ON u.user_id = cs.user_id
       WHERE cs.status = '待接入'
       ORDER BY cs.created_at DESC`
        );

        rows.forEach(row => {
            if (row.avatar) row.avatar = joinImgPath(row.avatar);
        });
        res.send({ code: 200, message: '查询成功', data: rows });
    } catch (err) {
        console.error(err);
        res.send({ code: 500, message: '服务器错误' });
    }
};

// 医生接诊
exports.acceptSession = async (req, res) => {
    const { order_no } = req.body;
    const { user_id } = req.auth;
    const doctor_id = user_id;

    try {
        // 更新状态并存入开始时间
        const [result] = await pool.query(
            "UPDATE chat_sessions SET status = '接诊中', doctor_id = ?, start_time = NOW() WHERE order_no = ?",
            [doctor_id, order_no]
        );

        if (result.affectedRows > 0) {
            const io = getIO();
            // 通知房间所有人状态变更
            io.to(order_no).emit('statusChange', {
                order_no,
                status: '接诊中',
                start_time: new Date()
            });

            res.send({ code: 200, message: '已成功接诊' });
        } else {
            res.send({ code: 400, message: '接诊失败，订单可能不存在' });
        }
    } catch (err) {
        console.error(err);
        res.send({ code: 500, message: '服务器错误' });
    }
};

// 获取接诊列表（包含进行中和已结束）
exports.getAcceptSessions = async (req, res) => {
    const { user_id } = req.auth;
    try {
        const [rows] = await pool.query(
            `SELECT
          cs.id as session_id,
          cs.*,
          ci.real_name,
          ci.gender,
          ci.birthday,
          ci.illness,
          u.avatar,
          u.user_id
        FROM chat_sessions cs
        LEFT JOIN consultation_info ci ON ci.order_no = cs.order_no
        LEFT JOIN users u ON u.user_id = cs.user_id
       WHERE cs.doctor_id = ? AND (cs.status = '接诊中' OR cs.status = '接诊结束')
       ORDER BY cs.created_at DESC`,
            [user_id]
        );

        for (const row of rows) {
            // 自动结诊检查
            const isClosed = await checkAndCloseSession(row);
            if (isClosed) row.status = '接诊结束';

            if (row.avatar) row.avatar = joinImgPath(row.avatar);
            // 计算倒计时
            if (row.status === '接诊中') {
                row.countdown = calculateCountdown(row.start_time);
            } else {
                row.countdown = 0;
            }
        }
        res.send({ code: 200, message: '查询接诊用户成功', data: rows });
    } catch (err) {
        console.error(err);
        res.send({ code: 500, message: '服务器错误' });
    }
};

const pool = require('../config/database');
const { joinImgPath } = require('../utils/imgjoin.js');

// 自动结诊检查并更新
const checkAndCloseSession = async (session) => {
    if (session.status === '接诊中' && session.start_time) {
        const TOTAL_TIME = 300 * 60; 
        const start = new Date(session.start_time).getTime();
        const now = Date.now();
        const elapsed = (now - start) / 1000;
        
        if (elapsed >= TOTAL_TIME) {
            // 已超时，更新数据库
            await pool.query(
                "UPDATE chat_sessions SET status = '接诊结束', ended_at = NOW() WHERE id = ?",
                [session.id || session.session_id]
            );
            return true; // 已结诊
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




// 获取当前问诊的信息
exports.getconsultationinfo = async (req, res) => {
    const { order_no, user_id } = req.body;
    try {
        const [rows] = await pool.query(
            `SELECT 
                ci.*, 
                DATE_FORMAT(ci.birthday, '%Y-%m-%d') as birthday,
                cs.id as session_id,
                cs.doctor_id,
                cs.status as status,
                cs.start_time,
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
            // 进行自动结诊检查
            const isClosed = await checkAndCloseSession(rows[0]);
            if (isClosed) {
                rows[0].status = '接诊结束';
            }

            if (rows[0].avatar) rows[0].avatar = joinImgPath(rows[0].avatar);
            if (rows[0].doctor_avatar) rows[0].doctor_avatar = joinImgPath(rows[0].doctor_avatar);
            
            // 计算由于医生接诊产生的真实倒计时
            if (rows[0].status === '接诊中') {
                rows[0].countdown = calculateCountdown(rows[0].start_time);
            } else {
                rows[0].countdown = 0;
            }
        }

        res.send({ code: 200, message: '查询成功', data: rows[0] });
    } catch (err) {
        console.error(err);
        res.send({ code: 500, message: '服务器错误' });
    }
};

// 创建/获取会话展示
exports.chatSessions = async (req, res) => {
    const { user_id } = req.auth;
    const { order_no } = req.body;
    try {
        const [rows] = await pool.query(
            'SELECT * FROM chat_sessions WHERE user_id = ? AND order_no = ?',
            [user_id, order_no]
        );
        if (rows.length > 0) {
            res.send({ code: 200, message: '查询成功', data: rows[0] });
        } else {
            const [result] = await pool.query(
                'INSERT INTO chat_sessions (user_id, order_no) VALUES (?, ?)',
                [user_id, order_no]
            );
            res.send({ code: 200, message: '创建成功', data: result });
        }
    } catch (err) {
        console.error(err);
        res.send({ code: 500, message: '服务器错误' });
    }
};

// 获取用户的问诊列表
exports.getUserSessions = async (req, res) => {
    const { user_id } = req.auth;
    try {
        const [rows] = await pool.query(
            `SELECT
               cs.id,
               cs.id as session_id,
               cs.order_no,
               cs.user_id,
               cs.doctor_id,
               cs.status,
               cs.start_time,
               DATE_FORMAT(cs.created_at, '%Y-%m-%d %H:%i:%s') as created_at,
               u.avatar AS doctor_avatar,
               u.username AS doctor_username,
               u.title,
               u.hospital_name
             FROM chat_sessions cs
             LEFT JOIN users u ON u.user_id = cs.doctor_id
             WHERE cs.user_id = ?
             ORDER BY cs.created_at DESC`,
            [user_id]
        );

        for (const row of rows) {
            if (row.doctor_avatar) row.doctor_avatar = joinImgPath(row.doctor_avatar);
        }

        res.send({ code: 200, message: '查询问诊咨询列表成功', data: rows });
    } catch (err) {
        console.error(err);
        res.send({ code: 500, message: '服务器错误' });
    }
};

// 获取消息及其他工具逻辑可在此继续补充，或保持 getChatMessages 在主逻辑

const OrderGenerator = require('../utils/orderGenerator')
const pool = require('../config/database');
// 1. 引入模块
const { createAlipayUrl } = require('../utils/alipay');

exports.createOrder = async (req, res) => {
    // --- 1. 数据提取 ---
    // 从认证信息中获取用户 ID
    const userId = req.auth.user_id;

    // 从请求体中解构订单和咨询相关信息
    const {
        inquiryCategory, // 用于确定价格
        real_name,
        gender,
        birthday,
        age,
        id_card,       // 注意：身份证号存储需考虑安全性，建议加密存储
        illness,
        illnessFlag,
        illnessTime,
        pic            // 假设这是附件的路径或标识符数组
    } = req.body;


    // 参数校验
    if (!real_name || !gender || !illness) {
        return res.status(400).send({
            code: 400,
            message: '缺少必要的订单信息(就诊人姓名、性别或病情描述)',
            data: null
        });
    }

    // 根据咨询类别确定价格
    let price = 0; // 默认价格为 0 或者可以设置一个基础价格
    if (inquiryCategory) {
        price = 39; // 假设这是一个固定的初级咨询价格
    }
    let service_name = null;
    if (inquiryCategory === '1') {
        service_name = '图文问诊'
    } else {
        service_name = '在线咨询'
    }
    // 生成唯一订单号
    const orderNumber = OrderGenerator(); // 确保 OrderGenerator 是同步函数或返回 Promise

    // 定义初始订单状态 (pending_payment: 待支付，paid支付成功)
    const initialOrderStatus = 'pending_payment';

    // --- 2. 获取数据库连接并开启事务 ---
    let connection;
    
    try {
        // 从连接池获取一个连接
        connection = await pool.getConnection();
        
        // 开启事务
        await connection.beginTransaction();

        // 插入用户咨询详情到 consultation_info 表
        const insertIllnessInfoSql = `
            INSERT INTO consultation_info 
            (user_id,order_no, real_name, gender, birthday, age, id_card_hash, illness, illnessFlag, illnessTime, attachments) 
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        `;
        // 注意：id_card 存储时应确保是哈希值或加密后的形式
        const [illnessResult] = await connection.query(insertIllnessInfoSql, [
            userId, orderNumber, real_name, gender, birthday, age, id_card,
            illness, illnessFlag, illnessTime, JSON.stringify(pic) // 如果 pic 是对象/数组，存入数据库前序列化
        ]);

        const consultationInfoId = illnessResult.insertId;

        // 插入订单信息到 consultation_orders 表
        const insertOrderSql = `
            INSERT INTO consultation_orders 
            (order_no, user_id, price, order_status, service_name, consultation_info_id) 
            VALUES (?, ?, ?, ?, ?, ?)
        `;
        await connection.query(insertOrderSql, [
            orderNumber, userId, price, initialOrderStatus, service_name, consultationInfoId
        ]);

        // --- 3. 提交事务 ---
        await connection.commit();


        // 2. 在订单创建成功后调用
        // ⚠️ 临时注释：等获取到正确的支付宝 AppID 后再启用
        amount = price.toFixed(2).toString()
        const paymentUrl = await createAlipayUrl({
            outTradeNo: orderNumber,
            amount,
            subject: service_name
        });
        

        // --- 4. 成功响应 ---
        return res.status(200).send({
            code: 200,
            message: '订单生成成功',
            data: {
                orderNumber: orderNumber,
                paymentUrl: paymentUrl  // 前端用这个跳转到支付
            }
        });

    } catch (error) {
        // --- 5. 错误处理：回滚事务 ---
        if (connection) {
            try {
                await connection.rollback();
                console.log('事务已回滚');
            } catch (rollbackError) {
                console.error('回滚事务时发生错误:', rollbackError);
            }
        }
        
        console.error("创建订单过程中发生错误:", error);
        // 可以根据 error.code 或 error.message 进一步区分是哪种错误（如重复键、外键约束等）
        return res.status(500).send({
            code: 500,
            message: '订单生成失败',
            errorDetails: error.message || '未知错误'
        });
        
    } finally {
        // --- 6. 释放连接回连接池 ---
        if (connection) {
            connection.release();
        }
    }
};

// 支付宝异步通知处理
exports.alipayNotify = async (req, res) => {
    const params = req.body;
    console.log('支付宝异步通知参数:', params);
    try {
        console.log('收到支付宝异步通知:', req.body);
        
        const {
            out_trade_no,      // 商户订单号
            trade_no,          // 支付宝交易号
            trade_status,      // 交易状态
            amount,      // 订单金额
            buyer_id,          // 买家支付宝用户号
            gmt_payment        // 支付时间
        } = req.body;

        // TODO: 验证签名（重要！生产环境必须验证）
        // 使用 alipay-sdk 的 checkNotifySign 方法验证签名
        
        // 只处理支付成功的通知
        if (trade_status === 'TRADE_SUCCESS' || trade_status === 'TRADE_FINISHED') {
            // 更新订单状态
           const updateSql = `
                UPDATE consultation_orders 
                SET order_status = 'paid', 
                    pay_time = NOW(),
                    payment_transaction_id = ?
                WHERE order_no = ? AND order_status = 'pending_payment'
            `;
            
            const [result] = await pool.query(updateSql, [trade_no, out_trade_no]);
            
            if (result.affectedRows > 0) {
                console.log(`订单 ${out_trade_no} 支付成功，已更新状态`);
            } else {
                console.log(`订单 ${out_trade_no} 状态未更新，可能已处理过`);
            }
            
            // 必须返回 success 字符串，否则支付宝会持续重发通知
            return res.send('success');
        }
        
        // 其他状态也返回 success，避免重复通知
        return res.send('success');
        
    } catch (error) {
        console.error('处理支付宝通知时发生错误:', error);
        // 返回 fail 会导致支付宝重发通知
        return res.send('fail');
    }
};



// 查询订单状态
exports.getOrderStatus = async (req, res) => {
    const { orderNo } = req.query;
    
    try {
        const sql = `
            SELECT order_status, order_no, price 
            FROM consultation_orders 
            WHERE order_no = ?
        `;
        
        const [result] = await pool.query(sql, [orderNo]);
        
        if (result.length === 0) {
            return res.status(404).send({
                code: 404,
                message: '订单不存在'
            });
        }
        
        return res.status(200).send({
            code: 200,
            message: '查询成功',
            data: {
                orderStatus: result[0].order_status,
                orderNo: result[0].order_no,
                price: result[0].price
            }
        });
    } catch (error) {
        console.error('查询订单状态失败:', error);
        return res.status(500).send({
            code: 500,
            message: '查询失败'
        });
    }
};
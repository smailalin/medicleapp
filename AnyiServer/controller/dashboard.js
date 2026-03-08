const pool = require('../config/database');

/**
 * 获取仪表盘核心指标
 */
exports.getMetrics = async (req, res) => {
  const { date } = req.query; // 格式: YYYY-MM-DD
  if (!date) {
    return res.status(400).send({ code: 400, message: '请提供查询日期' });
  }

  try {
    // 1. 今日总流水 (已支付订单)
    // 问诊订单 (consultation_orders)
    const [consultationRevenue] = await pool.query(
      `SELECT SUM(price) as revenue FROM consultation_orders 
       WHERE order_status = 'paid' AND DATE(pay_time) = ?`,
      [date]
    );

    // 药品订单 (drugOrder)
    const [drugRevenue] = await pool.query(
      `SELECT SUM(total_price) as revenue FROM drugOrder 
       WHERE status IN (1, 2, 3) AND DATE(order_time) = ?`,
      [date]
    );

    const totalRevenue = (Number(consultationRevenue[0].revenue) || 0) + (Number(drugRevenue[0].revenue) || 0);

    // 2. 今日成交单数
    const [consultationCount] = await pool.query(
      `SELECT COUNT(*) as count FROM consultation_orders 
       WHERE order_status = 'paid' AND DATE(pay_time) = ?`,
      [date]
    );

    const [drugCount] = await pool.query(
      `SELECT COUNT(*) as count FROM drugOrder 
       WHERE status IN (1, 2, 3) AND DATE(order_time) = ?`,
      [date]
    );

    const totalOrders = (Number(consultationCount[0].count) || 0) + (Number(drugCount[0].count) || 0);

    // 3. DAU (活跃用户计算: AI对话、下单、问诊)
    const [dauResult] = await pool.query(
      `SELECT COUNT(DISTINCT user_id) as dau FROM (
        SELECT user_id FROM ai_conversations WHERE DATE(timestamp_created) = ?
        UNION
        SELECT user_id FROM drugOrder WHERE DATE(order_time) = ?
        UNION
        SELECT user_id FROM consultation_orders WHERE DATE(created_at) = ?
      ) as activity`,
      [date, date, date]
    );

    const dau = dauResult[0].dau || 0;

    // 4. 退款率 (估算: 已取消订单 / 总订单)
    const [cancelledDrugOrders] = await pool.query(
      `SELECT COUNT(*) as count FROM drugOrder 
       WHERE status = -1 AND DATE(order_time) = ?`,
      [date]
    );
    
    // 也可以考虑客服工单中的退款纠纷
    const [refundTickets] = await pool.query(
      `SELECT COUNT(*) as count FROM customer_service_tickets 
       WHERE type = '纠纷' AND DATE(created_at) = ?`,
      [date]
    );

    const totalCancelled = (Number(cancelledDrugOrders[0].count) || 0) + (Number(refundTickets[0].count) || 0);
    const refundRate = totalOrders > 0 ? ((totalCancelled / (totalOrders + totalCancelled)) * 100).toFixed(2) : "0.00";

    return res.send({
      code: 200,
      message: '获取成功',
      data: {
        totalRevenue,
        totalOrders,
        dau,
        refundRate: refundRate + "%"
      }
    });
  } catch (err) {
    console.error('Get Dashboard Metrics Error:', err);
    return res.status(500).send({ code: 500, message: '获取仪表盘数据失败' });
  }
};

const pool = require('../config/database');

const isValidDate = (date) => /^\d{4}-\d{2}-\d{2}$/.test(String(date || ''));
const toNumber = (value) => Number(value) || 0;

const formatTime = (value) => {
  if (!value) return '00:00';

  const date = value instanceof Date ? value : new Date(value);
  if (Number.isNaN(date.getTime())) {
    const text = String(value);
    return text.length >= 16 ? text.slice(11, 16) : '00:00';
  }

  const hh = String(date.getHours()).padStart(2, '0');
  const mm = String(date.getMinutes()).padStart(2, '0');
  return `${hh}:${mm}`;
};

/**
 * 获取仪表盘核心指标
 */
exports.getMetrics = async (req, res) => {
  const { date } = req.query;
  if (!isValidDate(date)) {
    return res.status(400).send({ code: 400, message: '请提供有效日期，格式 YYYY-MM-DD' });
  }

  try {
    // 1) 当日总流水（支付成功订单）
    const [consultationRevenue] = await pool.query(
      `SELECT SUM(price) AS revenue
       FROM consultation_orders
       WHERE order_status = 'paid' AND DATE(pay_time) = ?`,
      [date]
    );

    const [drugRevenue] = await pool.query(
      `SELECT SUM(total_price) AS revenue
       FROM drugOrder
       WHERE status IN (1, 2, 3) AND DATE(order_time) = ?`,
      [date]
    );

    const totalRevenue = toNumber(consultationRevenue[0]?.revenue) + toNumber(drugRevenue[0]?.revenue);

    // 2) 当日成交单数
    const [consultationCount] = await pool.query(
      `SELECT COUNT(*) AS count
       FROM consultation_orders
       WHERE order_status = 'paid' AND DATE(pay_time) = ?`,
      [date]
    );

    const [drugCount] = await pool.query(
      `SELECT COUNT(*) AS count
       FROM drugOrder
       WHERE status IN (1, 2, 3) AND DATE(order_time) = ?`,
      [date]
    );

    const totalOrders = toNumber(consultationCount[0]?.count) + toNumber(drugCount[0]?.count);

    // 3) DAU（修复不同表 user_id collation 不一致导致的 UNION 报错）
    const [dauResult] = await pool.query(
      `SELECT COUNT(DISTINCT user_id) AS dau
       FROM (
         SELECT CONVERT(user_id USING utf8mb4) COLLATE utf8mb4_unicode_ci AS user_id
         FROM ai_conversations
         WHERE DATE(timestamp_created) = ?
         UNION
         SELECT CONVERT(user_id USING utf8mb4) COLLATE utf8mb4_unicode_ci AS user_id
         FROM drugOrder
         WHERE DATE(order_time) = ?
         UNION
         SELECT CONVERT(user_id USING utf8mb4) COLLATE utf8mb4_unicode_ci AS user_id
         FROM consultation_orders
         WHERE DATE(created_at) = ?
       ) AS activity`,
      [date, date, date]
    );

    const dau = toNumber(dauResult[0]?.dau);

    // 4) 退款率（按药品取消订单估算）
    const [cancelledDrugOrders] = await pool.query(
      `SELECT COUNT(*) AS count
       FROM drugOrder
       WHERE status = -1 AND DATE(order_time) = ?`,
      [date]
    );

    const totalCancelled = toNumber(cancelledDrugOrders[0]?.count);
    const denominator = totalOrders + totalCancelled;
    const refundRate = denominator > 0 ? ((totalCancelled / denominator) * 100).toFixed(2) : '0.00';

    return res.send({
      code: 200,
      message: '获取成功',
      data: {
        totalRevenue,
        totalOrders,
        dau,
        refundRate: `${refundRate}%`
      }
    });
  } catch (err) {
    console.error('Get Dashboard Metrics Error:', err);
    return res.status(500).send({ code: 500, message: '获取仪表盘数据失败' });
  }
};

/**
 * 获取“图二”板块数据：类目销售 Top10 + 异常监控告警
 */
exports.getPanels = async (req, res) => {
  const { date } = req.query;
  if (!isValidDate(date)) {
    return res.status(400).send({ code: 400, message: '请提供有效日期，格式 YYYY-MM-DD' });
  }

  try {
    const [drugSalesRows] = await pool.query(
      `SELECT
         m.name AS name,
         doi.drug_code AS drug_code,
         SUM(doi.num) AS sale_count,
         SUM(doi.num * doi.unit_price) AS sale_amount
       FROM drugOrder_info doi
       JOIN drugOrder d ON d.order_no = doi.order_no
       LEFT JOIN medicines m ON m.id = CAST(doi.drug_code AS UNSIGNED)
       WHERE d.status IN (1, 2, 3) AND DATE(d.order_time) = ?
       GROUP BY m.name, doi.drug_code`,
      [date]
    );

    const [serviceSalesRows] = await pool.query(
      `SELECT
         service_name AS name,
         COUNT(*) AS sale_count,
         SUM(price) AS sale_amount
       FROM consultation_orders
       WHERE order_status = 'paid' AND DATE(pay_time) = ?
       GROUP BY service_name`,
      [date]
    );

    const drugSales = drugSalesRows.map((row) => ({
      name: row.name || `药品#${row.drug_code}`,
      type: '药品',
      count: toNumber(row.sale_count),
      amount: toNumber(row.sale_amount)
    }));

    const serviceSales = serviceSalesRows.map((row) => ({
      name: row.name || '问诊服务',
      type: '服务',
      count: toNumber(row.sale_count),
      amount: toNumber(row.sale_amount)
    }));

    const topSales = [...drugSales, ...serviceSales]
      .sort((a, b) => b.amount - a.amount || b.count - a.count)
      .slice(0, 10);

    const [cancelledRow] = await pool.query(
      `SELECT COUNT(*) AS count, MAX(updated_at) AS latest_time
       FROM drugOrder
       WHERE status = -1 AND DATE(order_time) = ?`,
      [date]
    );

    const [pendingDrugRow] = await pool.query(
      `SELECT COUNT(*) AS count, MAX(order_time) AS latest_time
       FROM drugOrder
       WHERE status = 0 AND DATE(order_time) = ?`,
      [date]
    );

    const [pendingConsultRow] = await pool.query(
      `SELECT COUNT(*) AS count, MAX(created_at) AS latest_time
       FROM consultation_orders
       WHERE order_status = 'pending_payment' AND DATE(created_at) = ?`,
      [date]
    );

    const [ticketRow] = await pool.query(
      `SELECT COUNT(*) AS count, MAX(created_at) AS latest_time
       FROM customer_service_tickets
       WHERE DATE(created_at) = ?`,
      [date]
    );

    const [aiRow] = await pool.query(
      `SELECT COUNT(*) AS count, MAX(timestamp_created) AS latest_time
       FROM ai_conversations
       WHERE DATE(timestamp_created) = ?`,
      [date]
    );

    const cancelledCount = toNumber(cancelledRow[0]?.count);
    const pendingDrugCount = toNumber(pendingDrugRow[0]?.count);
    const pendingConsultCount = toNumber(pendingConsultRow[0]?.count);
    const pendingTotal = pendingDrugCount + pendingConsultCount;
    const ticketCount = toNumber(ticketRow[0]?.count);
    const aiCount = toNumber(aiRow[0]?.count);

    const alertCandidates = [];

    if (cancelledCount > 0) {
      alertCandidates.push({
        rawTime: cancelledRow[0]?.latest_time,
        time: formatTime(cancelledRow[0]?.latest_time),
        type: 'danger',
        content: `当日取消订单 ${cancelledCount} 单`
      });
    }

    if (pendingTotal > 0) {
      const pendingTime =
        pendingConsultRow[0]?.latest_time && pendingDrugRow[0]?.latest_time
          ? (new Date(pendingConsultRow[0].latest_time) > new Date(pendingDrugRow[0].latest_time)
            ? pendingConsultRow[0].latest_time
            : pendingDrugRow[0].latest_time)
          : (pendingConsultRow[0]?.latest_time || pendingDrugRow[0]?.latest_time);

      alertCandidates.push({
        rawTime: pendingTime,
        time: formatTime(pendingTime),
        type: 'warning',
        content: `当日待支付/待处理订单 ${pendingTotal} 单`
      });
    }

    if (ticketCount > 0) {
      alertCandidates.push({
        rawTime: ticketRow[0]?.latest_time,
        time: formatTime(ticketRow[0]?.latest_time),
        type: 'primary',
        content: `当日新增客服工单 ${ticketCount} 条`
      });
    }

    if (aiCount === 0) {
      alertCandidates.push({
        rawTime: `${date} 00:00:00`,
        time: '00:00',
        type: 'info',
        content: '当日 AI 会话活跃为 0，建议关注拉新转化'
      });
    } else {
      alertCandidates.push({
        rawTime: aiRow[0]?.latest_time,
        time: formatTime(aiRow[0]?.latest_time),
        type: 'success',
        content: `当日 AI 会话 ${aiCount} 次`
      });
    }

    const alerts = alertCandidates
      .sort((a, b) => new Date(b.rawTime || 0).getTime() - new Date(a.rawTime || 0).getTime())
      .slice(0, 6)
      .map(({ rawTime, ...item }) => item);

    return res.send({
      code: 200,
      message: '获取成功',
      data: {
        topSales,
        alerts
      }
    });
  } catch (err) {
    console.error('Get Dashboard Panels Error:', err);
    return res.status(500).send({ code: 500, message: '获取仪表盘扩展数据失败' });
  }
};

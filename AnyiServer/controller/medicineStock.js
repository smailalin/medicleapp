const pool = require('../config/database');

const STOCK_CHANGE_TYPES = new Set(['IN', 'OUT']);
const SOURCE_TYPES = new Set(['manual', 'purchase', 'return', 'dispense', 'damage', 'adjustment']);

const toPositiveInt = (value, fallback) => {
  const parsed = Number(value);
  return Number.isInteger(parsed) && parsed > 0 ? parsed : fallback;
};

const hasAdminRole = (req) => req?.auth?.role === 'admin';

const handleTableMissingError = (res, err) => {
  if (err?.code === 'ER_NO_SUCH_TABLE') {
    return res.status(500).send({
      code: 500,
      message: '缺少出入库流水表 medicine_stock_records，请先执行 SQL 初始化脚本',
    });
  }
  return null;
};

exports.getSummary = async (req, res) => {
  if (!hasAdminRole(req)) {
    return res.status(403).send({ code: 403, message: '仅管理员可访问' });
  }

  try {
    const [stockRows] = await pool.query(
      `
      SELECT
        COALESCE(SUM(ps.stock_quantity), 0) AS total_stock,
        COALESCE(SUM(CASE WHEN ps.stock_quantity <= COALESCE(ps.min_stock_threshold, 0) THEN 1 ELSE 0 END), 0) AS low_stock_count
      FROM medicine_prices_stocks ps
      `,
    );

    const [todayRows] = await pool.query(
      `
      SELECT
        COALESCE(SUM(CASE WHEN change_type = 'IN' THEN change_quantity ELSE 0 END), 0) AS today_in,
        COALESCE(SUM(CASE WHEN change_type = 'OUT' THEN change_quantity ELSE 0 END), 0) AS today_out
      FROM medicine_stock_records
      WHERE DATE(created_at) = CURDATE()
      `,
    );

    return res.send({
      code: 200,
      message: '获取库存统计成功',
      data: {
        totalStock: Number(stockRows[0]?.total_stock || 0),
        lowStockCount: Number(stockRows[0]?.low_stock_count || 0),
        todayIn: Number(todayRows[0]?.today_in || 0),
        todayOut: Number(todayRows[0]?.today_out || 0),
      },
    });
  } catch (err) {
    if (handleTableMissingError(res, err)) return;
    console.error('getSummary Error:', err);
    return res.status(500).send({ code: 500, message: '获取库存统计失败' });
  }
};

exports.getStockList = async (req, res) => {
  if (!hasAdminRole(req)) {
    return res.status(403).send({ code: 403, message: '仅管理员可访问' });
  }

  const page = toPositiveInt(req.query.page, 1);
  const pageSize = Math.min(toPositiveInt(req.query.pageSize, 10), 100);
  const offset = (page - 1) * pageSize;
  const name = typeof req.query.name === 'string' ? req.query.name.trim() : '';

  const whereSql = ['WHERE 1=1'];
  const whereParams = [];

  if (name) {
    whereSql.push('AND m.name LIKE ?');
    whereParams.push(`%${name}%`);
  }

  const whereClause = whereSql.join(' ');

  try {
    const [countRows] = await pool.query(
      `
      SELECT COUNT(*) AS total
      FROM medicines m
      LEFT JOIN medicine_prices_stocks ps ON ps.medicine_id = m.id
      ${whereClause}
      `,
      whereParams,
    );

    const [rows] = await pool.query(
      `
      SELECT
        m.id,
        m.name,
        m.specification,
        m.manufacturer,
        m.unit,
        m.status,
        COALESCE(ps.stock_quantity, 0) AS stock_quantity,
        COALESCE(ps.min_stock_threshold, 0) AS min_stock_threshold,
        ps.price,
        ps.updated_at,
        CASE WHEN ps.id IS NULL THEN 0 ELSE 1 END AS has_stock_profile
      FROM medicines m
      LEFT JOIN medicine_prices_stocks ps ON ps.medicine_id = m.id
      ${whereClause}
      ORDER BY m.id DESC
      LIMIT ? OFFSET ?
      `,
      [...whereParams, pageSize, offset],
    );

    return res.send({
      code: 200,
      message: '获取药品库存列表成功',
      data: {
        total: Number(countRows[0]?.total || 0),
        page,
        pageSize,
        rows,
      },
    });
  } catch (err) {
    console.error('getStockList Error:', err);
    return res.status(500).send({ code: 500, message: '获取药品库存列表失败' });
  }
};

exports.getStockRecords = async (req, res) => {
  if (!hasAdminRole(req)) {
    return res.status(403).send({ code: 403, message: '仅管理员可访问' });
  }

  const page = toPositiveInt(req.query.page, 1);
  const pageSize = Math.min(toPositiveInt(req.query.pageSize, 10), 100);
  const offset = (page - 1) * pageSize;

  const medicineId = req.query.medicineId;
  const name = typeof req.query.name === 'string' ? req.query.name.trim() : '';
  const changeType = typeof req.query.changeType === 'string' ? req.query.changeType.trim().toUpperCase() : '';
  const startDate = typeof req.query.startDate === 'string' ? req.query.startDate.trim() : '';
  const endDate = typeof req.query.endDate === 'string' ? req.query.endDate.trim() : '';

  const whereSql = ['WHERE 1=1'];
  const whereParams = [];

  if (medicineId && Number.isInteger(Number(medicineId))) {
    whereSql.push('AND r.medicine_id = ?');
    whereParams.push(Number(medicineId));
  }

  if (name) {
    whereSql.push('AND m.name LIKE ?');
    whereParams.push(`%${name}%`);
  }

  if (changeType && STOCK_CHANGE_TYPES.has(changeType)) {
    whereSql.push('AND r.change_type = ?');
    whereParams.push(changeType);
  }

  if (startDate) {
    whereSql.push('AND DATE(r.created_at) >= ?');
    whereParams.push(startDate);
  }

  if (endDate) {
    whereSql.push('AND DATE(r.created_at) <= ?');
    whereParams.push(endDate);
  }

  const whereClause = whereSql.join(' ');

  try {
    const [countRows] = await pool.query(
      `
      SELECT COUNT(*) AS total
      FROM medicine_stock_records r
      LEFT JOIN medicines m ON m.id = r.medicine_id
      ${whereClause}
      `,
      whereParams,
    );

    const [rows] = await pool.query(
      `
      SELECT
        r.id,
        r.medicine_id,
        m.name AS medicine_name,
        m.specification,
        r.change_type,
        r.change_quantity,
        r.before_stock,
        r.after_stock,
        r.source_type,
        r.biz_no,
        r.remark,
        r.operator_admin_id,
        COALESCE(au.real_name, au.username) AS operator_name,
        r.created_at
      FROM medicine_stock_records r
      LEFT JOIN medicines m ON m.id = r.medicine_id
      LEFT JOIN admin_users au ON au.id = r.operator_admin_id
      ${whereClause}
      ORDER BY r.id DESC
      LIMIT ? OFFSET ?
      `,
      [...whereParams, pageSize, offset],
    );

    return res.send({
      code: 200,
      message: '获取出入库流水成功',
      data: {
        total: Number(countRows[0]?.total || 0),
        page,
        pageSize,
        rows,
      },
    });
  } catch (err) {
    if (handleTableMissingError(res, err)) return;
    console.error('getStockRecords Error:', err);
    return res.status(500).send({ code: 500, message: '获取出入库流水失败' });
  }
};

exports.operateStock = async (req, res) => {
  if (!hasAdminRole(req)) {
    return res.status(403).send({ code: 403, message: '仅管理员可操作库存' });
  }

  const medicineId = Number(req.body.medicineId);
  const changeType = typeof req.body.changeType === 'string' ? req.body.changeType.trim().toUpperCase() : '';
  const changeQuantity = Number(req.body.changeQuantity);
  const sourceType = typeof req.body.sourceType === 'string' ? req.body.sourceType.trim().toLowerCase() : 'manual';
  const bizNo = typeof req.body.bizNo === 'string' ? req.body.bizNo.trim() : '';
  const remark = typeof req.body.remark === 'string' ? req.body.remark.trim() : '';

  if (!Number.isInteger(medicineId) || medicineId <= 0) {
    return res.status(400).send({ code: 400, message: '药品ID无效' });
  }

  if (!STOCK_CHANGE_TYPES.has(changeType)) {
    return res.status(400).send({ code: 400, message: '变更类型必须是 IN 或 OUT' });
  }

  if (!Number.isInteger(changeQuantity) || changeQuantity <= 0) {
    return res.status(400).send({ code: 400, message: '变更数量必须是正整数' });
  }

  if (!SOURCE_TYPES.has(sourceType)) {
    return res.status(400).send({ code: 400, message: '来源类型不合法' });
  }

  const conn = await pool.getConnection();
  let inTransaction = false;
  try {
    await conn.beginTransaction();
    inTransaction = true;

    const [medicineRows] = await conn.query(
      'SELECT id, name FROM medicines WHERE id = ? LIMIT 1',
      [medicineId],
    );
    if (!medicineRows.length) {
      if (inTransaction) {
        await conn.rollback();
      }
      return res.status(404).send({ code: 404, message: '药品不存在' });
    }

    const [stockRows] = await conn.query(
      `
      SELECT id, stock_quantity
      FROM medicine_prices_stocks
      WHERE medicine_id = ?
      FOR UPDATE
      `,
      [medicineId],
    );

    if (!stockRows.length) {
      if (inTransaction) {
        await conn.rollback();
      }
      return res.status(400).send({
        code: 400,
        message: '该药品尚未建立库存档案，请先在 medicine_prices_stocks 中新增记录',
      });
    }

    const beforeStock = Number(stockRows[0].stock_quantity || 0);
    if (changeType === 'OUT' && beforeStock < changeQuantity) {
      if (inTransaction) {
        await conn.rollback();
      }
      return res.status(400).send({ code: 400, message: '出库失败：当前库存不足' });
    }

    const afterStock = changeType === 'IN'
      ? beforeStock + changeQuantity
      : beforeStock - changeQuantity;

    await conn.query(
      `
      UPDATE medicine_prices_stocks
      SET stock_quantity = ?, updated_at = NOW()
      WHERE medicine_id = ?
      `,
      [afterStock, medicineId],
    );

    await conn.query(
      `
      INSERT INTO medicine_stock_records (
        medicine_id,
        change_type,
        change_quantity,
        before_stock,
        after_stock,
        source_type,
        biz_no,
        remark,
        operator_admin_id
      )
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
      `,
      [
        medicineId,
        changeType,
        changeQuantity,
        beforeStock,
        afterStock,
        sourceType,
        bizNo || null,
        remark || null,
        req.auth.id || null,
      ],
    );

    await conn.commit();
    inTransaction = false;

    return res.send({
      code: 200,
      message: '库存变更成功',
      data: {
        medicineId,
        medicineName: medicineRows[0].name,
        changeType,
        changeQuantity,
        beforeStock,
        afterStock,
      },
    });
  } catch (err) {
    if (inTransaction) {
      await conn.rollback();
    }
    if (handleTableMissingError(res, err)) return;
    console.error('operateStock Error:', err);
    return res.status(500).send({ code: 500, message: '库存变更失败' });
  } finally {
    conn.release();
  }
};

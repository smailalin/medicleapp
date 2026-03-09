const pool = require('../config/database');

const hasAdminRole = (req) => req?.auth?.role === 'admin';

const toPositiveInt = (value, fallback) => {
  const parsed = Number(value);
  return Number.isInteger(parsed) && parsed > 0 ? parsed : fallback;
};

const trimText = (value) => {
  if (typeof value !== 'string') return '';
  return value.replace(/\s+/g, ' ').trim();
};

const normalizeEffect = (row) => {
  const source = trimText(row.comment) || trimText(row.description);
  if (!source) return '-';
  return source.length > 38 ? `${source.slice(0, 38)}...` : source;
};

const handleSchemaError = (res, err) => {
  if (err?.code === 'ER_NO_SUCH_TABLE') {
    return res.status(500).send({
      code: 500,
      message: '缺少 medicines 或 medicine_prices_stocks 数据表，请先执行数据库初始化脚本',
    });
  }

  if (err?.code === 'ER_BAD_FIELD_ERROR') {
    return res.status(500).send({
      code: 500,
      message: 'medicines 表缺少 status / audit_status 字段，请按 SQL 补齐字段后重试',
    });
  }

  return null;
};

exports.getSummary = async (req, res) => {
  if (!hasAdminRole(req)) {
    return res.status(403).send({ code: 403, message: '仅管理员可访问' });
  }

  try {
    const [rows] = await pool.query(
      `
      SELECT
        (SELECT COUNT(*) FROM medicines WHERE status = 1) AS on_sale_count,
        (SELECT COUNT(*) FROM medicines WHERE audit_status = 0) AS pending_audit_count,
        (
          SELECT COUNT(*)
          FROM medicine_prices_stocks
          WHERE stock_quantity <= COALESCE(min_stock_threshold, 0)
        ) AS low_stock_count,
        (
          SELECT COUNT(*)
          FROM medicine_prices_stocks
          WHERE supplier_id IS NULL OR supplier_id <= 0
        ) AS supplier_sync_abnormal_count
      `,
    );

    const summary = rows[0] || {};
    return res.send({
      code: 200,
      message: '获取药品中心统计成功',
      data: {
        onSaleCount: Number(summary.on_sale_count || 0),
        pendingAuditCount: Number(summary.pending_audit_count || 0),
        lowStockCount: Number(summary.low_stock_count || 0),
        supplierSyncAbnormalCount: Number(summary.supplier_sync_abnormal_count || 0),
      },
    });
  } catch (err) {
    if (handleSchemaError(res, err)) return;
    console.error('getMedicineCenterSummary Error:', err);
    return res.status(500).send({ code: 500, message: '获取药品中心统计失败' });
  }
};

exports.getList = async (req, res) => {
  if (!hasAdminRole(req)) {
    return res.status(403).send({ code: 403, message: '仅管理员可访问' });
  }

  const page = toPositiveInt(req.query.page, 1);
  const pageSize = Math.min(toPositiveInt(req.query.pageSize, 10), 100);
  const offset = (page - 1) * pageSize;
  const name = typeof req.query.name === 'string' ? req.query.name.trim() : '';
  const status =
    req.query.status === undefined || req.query.status === null || req.query.status === ''
      ? null
      : Number(req.query.status);

  const whereSql = ['WHERE 1 = 1'];
  const whereParams = [];

  if (name) {
    whereSql.push('AND m.name LIKE ?');
    whereParams.push(`%${name}%`);
  }

  if (status !== null && [0, 1, 2].includes(status)) {
    whereSql.push('AND m.status = ?');
    whereParams.push(status);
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
        m.description,
        m.comment,
        m.status,
        m.audit_status,
        m.updated_at,
        COALESCE(ps.stock_quantity, 0) AS stock_quantity,
        COALESCE(ps.min_stock_threshold, 0) AS min_stock_threshold,
        ps.supplier_id,
        CASE
          WHEN ps.supplier_id IS NULL THEN '未配置'
          ELSE CONCAT('供应商#', ps.supplier_id)
        END AS supplier_name
      FROM medicines m
      LEFT JOIN medicine_prices_stocks ps ON ps.medicine_id = m.id
      ${whereClause}
      ORDER BY m.updated_at DESC, m.id DESC
      LIMIT ? OFFSET ?
      `,
      [...whereParams, pageSize, offset],
    );

    const resultRows = rows.map((row) => ({
      id: Number(row.id),
      name: row.name || '-',
      specification: row.specification || '-',
      effect: normalizeEffect(row),
      stock_quantity: Number(row.stock_quantity || 0),
      min_stock_threshold: Number(row.min_stock_threshold || 0),
      status: Number(row.status || 0),
      audit_status: Number(row.audit_status || 0),
      supplier_id: row.supplier_id === null ? null : Number(row.supplier_id),
      supplier_name: row.supplier_name || '未配置',
      updated_at: row.updated_at || null,
    }));

    return res.send({
      code: 200,
      message: '获取药品中心列表成功',
      data: {
        total: Number(countRows[0]?.total || 0),
        page,
        pageSize,
        rows: resultRows,
      },
    });
  } catch (err) {
    if (handleSchemaError(res, err)) return;
    console.error('getMedicineCenterList Error:', err);
    return res.status(500).send({ code: 500, message: '获取药品中心列表失败' });
  }
};

exports.updateShelfStatus = async (req, res) => {
  if (!hasAdminRole(req)) {
    return res.status(403).send({ code: 403, message: '仅管理员可操作' });
  }

  const medicineId = Number(req.body.medicineId);
  const targetStatus = Number(req.body.status);

  if (!Number.isInteger(medicineId) || medicineId <= 0) {
    return res.status(400).send({ code: 400, message: '药品ID无效' });
  }

  if (![0, 1].includes(targetStatus)) {
    return res.status(400).send({ code: 400, message: '仅支持上架(1)或下架(0)' });
  }

  const conn = await pool.getConnection();
  let inTransaction = false;

  try {
    await conn.beginTransaction();
    inTransaction = true;

    const [medicineRows] = await conn.query(
      `
      SELECT id, name, status, audit_status
      FROM medicines
      WHERE id = ?
      FOR UPDATE
      `,
      [medicineId],
    );

    if (!medicineRows.length) {
      await conn.rollback();
      inTransaction = false;
      return res.status(404).send({ code: 404, message: '药品不存在' });
    }

    const medicine = medicineRows[0];
    const currentStatus = Number(medicine.status || 0);
    const auditStatus = Number(medicine.audit_status || 0);

    if (targetStatus === 1 && auditStatus !== 1) {
      await conn.rollback();
      inTransaction = false;
      return res.status(400).send({ code: 400, message: '该药品未审核通过，暂不能上架' });
    }

    if (currentStatus !== targetStatus) {
      await conn.query(
        `
        UPDATE medicines
        SET status = ?, updated_at = NOW()
        WHERE id = ?
        `,
        [targetStatus, medicineId],
      );
    }

    await conn.commit();
    inTransaction = false;

    return res.send({
      code: 200,
      message: targetStatus === 1 ? '药品上架成功' : '药品下架成功',
      data: {
        medicineId,
        medicineName: medicine.name,
        status: targetStatus,
      },
    });
  } catch (err) {
    if (inTransaction) {
      await conn.rollback();
    }
    if (handleSchemaError(res, err)) return;
    console.error('updateMedicineShelfStatus Error:', err);
    return res.status(500).send({ code: 500, message: '修改药品上架状态失败' });
  } finally {
    conn.release();
  }
};

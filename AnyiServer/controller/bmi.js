const pool = require('../config/database');

const parseNumber = (value) => {
  const num = Number(value);
  return Number.isFinite(num) ? num : null;
};

exports.createRecord = async (req, res) => {
  try {
    if (!req.auth || !req.auth.user_id) {
      return res.status(401).send({ code: 401, message: '请先登录' });
    }

    const { height, weight, gender, ageGroup, status } = req.body;
    const heightNum = parseNumber(height);
    const weightNum = parseNumber(weight);

    if (heightNum === null || weightNum === null) {
      return res.status(400).send({ code: 400, message: '身高或体重无效' });
    }

    if (heightNum < 100 || heightNum > 250) {
      return res.status(400).send({ code: 400, message: '身高请控制在 100-250 cm' });
    }

    if (weightNum < 20 || weightNum > 300) {
      return res.status(400).send({ code: 400, message: '体重请控制在 20-300 kg' });
    }

    const h = heightNum / 100;
    const bmi = Number((weightNum / (h * h)).toFixed(2));

    const [result] = await pool.query(
      `INSERT INTO bmi_records
      (user_id, height_cm, weight_kg, bmi, gender, age_group, status)
      VALUES (?, ?, ?, ?, ?, ?, ?)`,
      [
        req.auth.user_id,
        heightNum,
        weightNum,
        bmi,
        gender || null,
        ageGroup || 'adult',
        status || null,
      ],
    );

    return res.send({
      code: 200,
      message: '记录成功',
      data: {
        id: result.insertId,
        bmi,
      },
    });
  } catch (err) {
    console.error('BMI record error:', err);
    return res.status(500).send({ code: 500, message: '服务器内部错误' });
  }
};

exports.getRecords = async (req, res) => {
  try {
    if (!req.auth || !req.auth.user_id) {
      return res.status(401).send({ code: 401, message: '请先登录' });
    }

    const limit = Math.max(1, Math.min(50, parseInt(req.query.limit, 10) || 10));

    const [rows] = await pool.query(
      `SELECT 
        id,
        height_cm AS height,
        weight_kg AS weight,
        bmi,
        gender,
        age_group AS ageGroup,
        status,
        created_at AS createdAt
      FROM bmi_records
      WHERE user_id = ?
      ORDER BY created_at DESC
      LIMIT ?`,
      [req.auth.user_id, limit],
    );

    return res.send({
      code: 200,
      message: '获取成功',
      data: rows,
    });
  } catch (err) {
    console.error('BMI history error:', err);
    return res.status(500).send({ code: 500, message: '服务器内部错误' });
  }
};

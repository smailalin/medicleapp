const pool = require('../config/database');
const OrderGenerator = require('../utils/orderGenerator');

exports.createPrescription = async (req, res) => {
    const { order_no, patient_id, doctor_id, medicines } = req.body;

    if (!order_no || !patient_id || !doctor_id || !medicines || !medicines.length) {
        return res.status(400).send({ code: 400, message: '请提供完整的处方信息' });
    }

    const connection = await pool.getConnection();
    try {
        await connection.beginTransaction();

        const prescription_no = 'PRE' + OrderGenerator();

        // 1. 创建处方
        const [result] = await connection.query(
            'INSERT INTO prescriptions (prescription_no, order_no, patient_id, doctor_id) VALUES (?, ?, ?, ?)',
            [prescription_no, order_no, patient_id, doctor_id]
        );
        const prescription_id = result.insertId;

        // 2. 添加药品明细
        const itemSql = 'INSERT INTO prescription_items (prescription_id, medicine_id, quantity, dosage, usage_method) VALUES (?, ?, ?, ?, ?)';
        for (const item of medicines) {
            await connection.query(itemSql, [
                prescription_id,
                item.id,
                item.quantity || 1,
                item.dosage || '',
                item.usage_method || ''
            ]);
        }

        await connection.commit();
        res.send({
            code: 200,
            message: '开药成功',
            data: {
                prescription_id,
                prescription_no
            }
        });
    } catch (err) {
        await connection.rollback();
        console.error('Create prescription error:', err);
        res.status(500).send({ code: 500, message: '开药失败' });
    } finally {
        connection.release();
    }
};

exports.getPrescription = async (req, res) => {
    const { id } = req.params;
    try {
        // 获取处方基础信息
        const [prescriptions] = await pool.query(
            `SELECT p.*, u.username as doctor_name 
             FROM prescriptions p 
             LEFT JOIN users u ON p.doctor_id = u.user_id 
             WHERE p.id = ?`,
            [id]
        );

        if (prescriptions.length === 0) {
            return res.status(404).send({ code: 404, message: '未找到处方信息' });
        }

        const prescription = prescriptions[0];

        // 获取药品明细
        const [items] = await pool.query(
            `SELECT pi.*, m.name, m.image_url, m.specs, ps.price 
             FROM prescription_items pi 
             LEFT JOIN medicines m ON pi.medicine_id = m.id 
             LEFT JOIN medicine_prices_stocks ps ON m.id = ps.medicine_id 
             WHERE pi.prescription_id = ?`,
            [id]
        );

        prescription.medicines = items;

        res.send({
            code: 200,
            message: '获取处方成功',
            data: prescription
        });
    } catch (err) {
        console.error('Get prescription error:', err);
        res.status(500).send({ code: 500, message: '获取处方失败' });
    }
};

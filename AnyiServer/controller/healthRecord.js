const pool = require('../config/database.js');

// --- Basic Health Info ---

// Get health record for a specific patient
exports.getHealthBasicInfo = async (req, res) => {
    const { patient_id } = req.params;
    try {
        const sql = 'SELECT * FROM health_basic_info WHERE patient_id = ?';
        const [results] = await pool.query(sql, [patient_id]);
        
        let data = results.length > 0 ? results[0] : null;
        
        // Add BMI and status logic
        if (data && data.height && data.weight) {
            const h = data.height / 100;
            const bmi = (data.weight / (h * h)).toFixed(2);
            data.bmi = parseFloat(bmi);
            
            // BMI status labels
            if (bmi < 18.5) {
                data.bmi_status = '偏瘦';
                data.bmi_tag = 'blue';
            } else if (bmi <= 23.9) {
                data.bmi_status = '正常';
                data.bmi_tag = 'green';
            } else if (bmi <= 27.9) {
                data.bmi_status = '超重';
                data.bmi_tag = 'red';
            } else {
                data.bmi_status = '肥胖';
                data.bmi_tag = 'red';
            }
        }

        // Blood Pressure alerts
        if (data && data.blood_pressure_sys >= 140 || (data && data.blood_pressure_dia >= 90)) {
            data.bp_status = '偏高';
            data.bp_tag = 'red';
        } else if (data) {
            data.bp_status = '正常';
            data.bp_tag = 'green';
        }

        // Blood Sugar alerts
        if (data && data.blood_sugar_fasting >= 7.0) {
            data.bs_status = '偏高';
            data.bs_tag = 'red';
        } else if (data) {
            data.bs_status = '正常';
            data.bs_tag = 'green';
        }

        return res.send({ code: 200, message: '获取成功', data });
    } catch (err) {
        console.error('Get health basic info error:', err);
        return res.status(500).send({ code: 500, message: '获取失败' });
    }
};

// Save or Update health basic info
exports.saveHealthBasicInfo = async (req, res) => {
    const { 
        patient_id, height, weight, blood_type, allergy_history, 
        past_medical_history, family_history, surgery_history,
        blood_pressure_sys, blood_pressure_dia, blood_sugar_fasting
    } = req.body;

    if (!patient_id) {
        return res.status(400).send({ code: 400, message: '请提供患者ID' });
    }

    try {
        // Check if exists
        const [existing] = await pool.query('SELECT id FROM health_basic_info WHERE patient_id = ?', [patient_id]);
        
        if (existing.length > 0) {
            // Update
            const sql = `
                UPDATE health_basic_info SET 
                height = ?, weight = ?, blood_type = ?, allergy_history = ?, 
                past_medical_history = ?, family_history = ?, surgery_history = ?,
                blood_pressure_sys = ?, blood_pressure_dia = ?, blood_sugar_fasting = ?
                WHERE patient_id = ?
            `;
            await pool.query(sql, [
                height, weight, blood_type, allergy_history, 
                past_medical_history, family_history, surgery_history,
                blood_pressure_sys, blood_pressure_dia, blood_sugar_fasting,
                patient_id
            ]);
            return res.send({ code: 200, message: '更新成功' });
        } else {
            // Insert
            const sql = `
                INSERT INTO health_basic_info 
                (patient_id, height, weight, blood_type, allergy_history, 
                past_medical_history, family_history, surgery_history,
                blood_pressure_sys, blood_pressure_dia, blood_sugar_fasting) 
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            `;
            await pool.query(sql, [
                patient_id, height, weight, blood_type, allergy_history, 
                past_medical_history, family_history, surgery_history,
                blood_pressure_sys, blood_pressure_dia, blood_sugar_fasting
            ]);
            return res.send({ code: 200, message: '保存成功' });
        }
    } catch (err) {
        console.error('Save health basic info error:', err);
        return res.status(500).send({ code: 500, message: '保存失败' });
    }
};

// --- Visit Records ---

exports.getVisitRecords = async (req, res) => {
    const { patient_id } = req.params;
    try {
        const sql = 'SELECT *, DATE_FORMAT(visit_date, "%Y-%m-%d") as visit_date FROM visit_records WHERE patient_id = ? ORDER BY visit_date DESC';
        const [results] = await pool.query(sql, [patient_id]);
        return res.send({ code: 200, message: '获取成功', data: results });
    } catch (err) {
        console.error('Get visit records error:', err);
        return res.status(500).send({ code: 500, message: '获取失败' });
    }
};

exports.addVisitRecord = async (req, res) => {
    const { patient_id, hospital, department, doctor, diagnosis, chief_complaint, visit_date } = req.body;
    try {
        const sql = 'INSERT INTO visit_records (patient_id, hospital, department, doctor, diagnosis, chief_complaint, visit_date) VALUES (?, ?, ?, ?, ?, ?, ?)';
        await pool.query(sql, [patient_id, hospital, department, doctor, diagnosis, chief_complaint, visit_date]);
        return res.send({ code: 200, message: '添加成功' });
    } catch (err) {
        console.error('Add visit record error:', err);
        return res.status(500).send({ code: 500, message: '添加失败' });
    }
};

// --- Medication Records ---

exports.getMedicationRecords = async (req, res) => {
    const { patient_id } = req.params;
    try {
        const sql = 'SELECT *, DATE_FORMAT(start_time, "%Y-%m-%d") as start_time, DATE_FORMAT(end_time, "%Y-%m-%d") as end_time FROM medication_records WHERE patient_id = ? ORDER BY start_time DESC';
        const [results] = await pool.query(sql, [patient_id]);
        return res.send({ code: 200, message: '获取成功', data: results });
    } catch (err) {
        console.error('Get medication records error:', err);
        return res.status(500).send({ code: 500, message: '获取失败' });
    }
};

exports.addMedicationRecord = async (req, res) => {
    const { patient_id, drug_name, dosage, usage_method, start_time, end_time, adverse_reactions } = req.body;
    try {
        const sql = 'INSERT INTO medication_records (patient_id, drug_name, dosage, usage_method, start_time, end_time, adverse_reactions) VALUES (?, ?, ?, ?, ?, ?, ?)';
        await pool.query(sql, [patient_id, drug_name, dosage, usage_method, start_time, end_time, adverse_reactions]);
        return res.send({ code: 200, message: '添加成功' });
    } catch (err) {
        console.error('Add medication record error:', err);
        return res.status(500).send({ code: 500, message: '添加失败' });
    }
};

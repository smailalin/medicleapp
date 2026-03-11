-- Health Basic Info Table
CREATE TABLE IF NOT EXISTS health_basic_info (
    id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL, -- Refers to the patient's id in the 'familyfiles' table
    height DECIMAL(5,2) COMMENT '身高(cm)',
    weight DECIMAL(5,2) COMMENT '体重(kg)',
    blood_type VARCHAR(10) COMMENT '血型',
    allergy_history TEXT COMMENT '过敏史',
    past_medical_history TEXT COMMENT '既往病史',
    family_history TEXT COMMENT '家族病史',
    surgery_history TEXT COMMENT '手术史',
    blood_pressure_sys INT COMMENT '收缩压(mmHg)',
    blood_pressure_dia INT COMMENT '舒张压(mmHg)',
    blood_sugar_fasting DECIMAL(5,2) COMMENT '空腹血糖(mmol/L)',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE INDEX idx_patient_id (patient_id),
    CONSTRAINT fk_patient_id FOREIGN KEY (patient_id) REFERENCES familyfiles(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='健康基本信息表';

-- Visit Records Table
CREATE TABLE IF NOT EXISTS visit_records (
    id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    hospital VARCHAR(255) COMMENT '医院',
    department VARCHAR(100) COMMENT '科室',
    doctor VARCHAR(100) COMMENT '医生',
    diagnosis TEXT COMMENT '诊断',
    chief_complaint TEXT COMMENT '主诉',
    visit_date DATE COMMENT '就诊日期',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_visit_patient_id FOREIGN KEY (patient_id) REFERENCES familyfiles(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='既往就诊记录表';

-- Medication Records Table
CREATE TABLE IF NOT EXISTS medication_records (
    id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    drug_name VARCHAR(255) COMMENT '药品名称',
    dosage VARCHAR(100) COMMENT '剂量',
    usage_method VARCHAR(255) COMMENT '用法',
    start_time DATE COMMENT '开始时间',
    end_time DATE COMMENT '结束时间',
    adverse_reactions TEXT COMMENT '不良反应',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_medication_patient_id FOREIGN KEY (patient_id) REFERENCES familyfiles(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='既往用药记录表';

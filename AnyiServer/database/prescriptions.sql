-- 处方表
CREATE TABLE IF NOT EXISTS prescriptions (
    id INT AUTO_INCREMENT PRIMARY KEY COMMENT '主键ID',
    prescription_no VARCHAR(50) NOT NULL UNIQUE COMMENT '处方编号',
    order_no VARCHAR(50) NOT NULL COMMENT '关联的问诊订单号',
    patient_id VARCHAR(255) NOT NULL COMMENT '患者ID',
    doctor_id VARCHAR(255) NOT NULL COMMENT '医生ID',
    status TINYINT DEFAULT 0 COMMENT '状态：0-未支付, 1-已支付, 2-已失效',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_order_no (order_no),
    INDEX idx_patient_id (patient_id),
    INDEX idx_doctor_id (doctor_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='处方信息表';

-- 处方药品明细表
CREATE TABLE IF NOT EXISTS prescription_items (
    id INT AUTO_INCREMENT PRIMARY KEY COMMENT '主键ID',
    prescription_id INT NOT NULL COMMENT '关联处方ID',
    medicine_id INT NOT NULL COMMENT '关联药品ID',
    quantity INT NOT NULL DEFAULT 1 COMMENT '数量',
    dosage VARCHAR(100) COMMENT '用药剂量，如：1片',
    usage_method VARCHAR(255) COMMENT '用法，如：每日三次，饭后服用',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    FOREIGN KEY (prescription_id) REFERENCES prescriptions(id) ON DELETE CASCADE,
    INDEX idx_prescription_id (prescription_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='处方药品明细表';

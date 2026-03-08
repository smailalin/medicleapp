-- WebSocket 医患问诊系统数据库表结构

-- 1. 修改用户表，添加角色字段
ALTER TABLE users 
ADD COLUMN IF NOT EXISTS role ENUM('patient', 'doctor') DEFAULT 'patient' COMMENT '用户角色：patient-患者, doctor-医生';

-- 2. 创建问诊表
CREATE TABLE IF NOT EXISTS consultations (
    id INT AUTO_INCREMENT PRIMARY KEY COMMENT '主键ID',
    consultation_id VARCHAR(36) NOT NULL UNIQUE COMMENT '问诊唯一标识UUID',
    patient_id VARCHAR(36) NOT NULL COMMENT '患者user_id',
    doctor_id VARCHAR(36) DEFAULT NULL COMMENT '医生user_id',
    status ENUM('pending', 'active', 'completed', 'cancelled') DEFAULT 'pending' COMMENT '问诊状态',
    chief_complaint TEXT COMMENT '主诉',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_patient_id (patient_id),
    INDEX idx_doctor_id (doctor_id),
    INDEX idx_status (status),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='问诊记录表';

-- 3. 创建消息表
CREATE TABLE IF NOT EXISTS messages (
    id INT AUTO_INCREMENT PRIMARY KEY COMMENT '主键ID',
    message_id VARCHAR(36) NOT NULL UNIQUE COMMENT '消息唯一标识UUID',
    consultation_id VARCHAR(36) NOT NULL COMMENT '关联问诊ID',
    sender_id VARCHAR(36) NOT NULL COMMENT '发送者user_id',
    content TEXT NOT NULL COMMENT '消息内容',
    message_type ENUM('text', 'image', 'file') DEFAULT 'text' COMMENT '消息类型',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '发送时间',
    INDEX idx_consultation_id (consultation_id),
    INDEX idx_sender_id (sender_id),
    INDEX idx_created_at (created_at),
    FOREIGN KEY (consultation_id) REFERENCES consultations(consultation_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='消息记录表';


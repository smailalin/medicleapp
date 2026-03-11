-- 药品订单表结构更新
-- 添加支付时间、发货时间、快递公司和快递单号字段

ALTER TABLE drugorder 
ADD COLUMN IF NOT EXISTS pay_time DATETIME DEFAULT NULL COMMENT '支付时间',
ADD COLUMN IF NOT EXISTS express_company VARCHAR(100) DEFAULT NULL COMMENT '快递公司',
ADD COLUMN IF NOT EXISTS express_no VARCHAR(100) DEFAULT NULL COMMENT '快递单号',
ADD COLUMN IF NOT EXISTS ship_time DATETIME DEFAULT NULL COMMENT '发货时间',
ADD COLUMN IF NOT EXISTS created_at DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间';

-- 如果表不存在则创建
CREATE TABLE IF NOT EXISTS drugorder (
    id INT AUTO_INCREMENT PRIMARY KEY COMMENT '主键ID',
    order_no VARCHAR(50) NOT NULL UNIQUE COMMENT '订单号',
    user_id VARCHAR(50) NOT NULL COMMENT '用户ID',
    total_price DECIMAL(10,2) DEFAULT 0 COMMENT '订单总金额',
    province VARCHAR(50) DEFAULT '' COMMENT '省',
    city VARCHAR(50) DEFAULT '' COMMENT '市',
    district VARCHAR(50) DEFAULT '' COMMENT '区',
    street_address VARCHAR(255) DEFAULT '' COMMENT '详细地址',
    receiver_name VARCHAR(50) DEFAULT '' COMMENT '收货人姓名',
    phone VARCHAR(20) DEFAULT '' COMMENT '联系电话',
    status CHAR(1) DEFAULT '0' COMMENT '订单状态：0-待支付，1-待发货，2-已发货',
    pay_time DATETIME DEFAULT NULL COMMENT '支付时间',
    express_company VARCHAR(100) DEFAULT NULL COMMENT '快递公司',
    express_no VARCHAR(100) DEFAULT NULL COMMENT '快递单号',
    ship_time DATETIME DEFAULT NULL COMMENT '发货时间',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    INDEX idx_order_no (order_no),
    INDEX idx_user_id (user_id),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='药品订单表';

-- 药品订单详情表
CREATE TABLE IF NOT EXISTS drugOrder_info (
    id INT AUTO_INCREMENT PRIMARY KEY COMMENT '主键ID',
    order_no VARCHAR(50) NOT NULL COMMENT '订单号',
    drug_code VARCHAR(50) DEFAULT '' COMMENT '药品编码',
    num INT DEFAULT 1 COMMENT '数量',
    unit_price DECIMAL(10,2) DEFAULT 0 COMMENT '单价',
    specification VARCHAR(100) DEFAULT '' COMMENT '规格',
    manufacturer VARCHAR(100) DEFAULT '' COMMENT '生产厂家',
    image_url VARCHAR(255) DEFAULT '' COMMENT '图片URL',
    comment TEXT DEFAULT NULL COMMENT '备注',
    description VARCHAR(255) DEFAULT '' COMMENT '药品描述',
    INDEX idx_order_no (order_no)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='药品订单详情表';

-- 药品订单表结构更新
-- 添加支付时间、发货时间、快递公司和快递单号字段
-- 请在MySQL中手动执行以下SQL（如果字段已存在则会报错，可忽略）

-- 添加支付时间字段
ALTER TABLE drugorder ADD COLUMN pay_time DATETIME DEFAULT NULL COMMENT '支付时间';

-- 添加快递公司字段
ALTER TABLE drugorder ADD COLUMN express_company VARCHAR(100) DEFAULT NULL COMMENT '快递公司';

-- 添加快递单号字段
ALTER TABLE drugorder ADD COLUMN express_no VARCHAR(100) DEFAULT NULL COMMENT '快递单号';

-- 添加发货时间字段
ALTER TABLE drugorder ADD COLUMN ship_time DATETIME DEFAULT NULL COMMENT '发货时间';

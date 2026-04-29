-- 药品订单退款字段升级
-- 请在MySQL中手动执行以下SQL（如果字段已存在则会报错，可忽略）

-- 添加退款类型字段
ALTER TABLE drugorder ADD COLUMN refund_type VARCHAR(50) DEFAULT NULL COMMENT '退款类型：no_return-无需退货退款, return_and_refund-退货退款, refund_only-仅退款';

-- 添加退款状态字段
ALTER TABLE drugorder ADD COLUMN refund_status VARCHAR(10) DEFAULT NULL COMMENT '退款状态：0-未申请, 1-申请中, 2-已退款, 3-已拒绝';

-- 添加退款申请时间字段
ALTER TABLE drugorder ADD COLUMN refund_time DATETIME DEFAULT NULL COMMENT '退款申请时间';

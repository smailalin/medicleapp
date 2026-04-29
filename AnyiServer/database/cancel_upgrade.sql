-- 药品订单取消审核字段升级
-- 请在MySQL中手动执行以下SQL（如果字段已存在则会报错，可忽略）

-- 添加申请取消前状态字段，用于拒绝取消时恢复状态
ALTER TABLE drugorder ADD COLUMN previous_status tinyint NULL DEFAULT NULL COMMENT '申请取消前的订单状态';

-- 添加取消申请时间字段
ALTER TABLE drugorder ADD COLUMN cancel_request_time DATETIME DEFAULT NULL COMMENT '取消申请时间';

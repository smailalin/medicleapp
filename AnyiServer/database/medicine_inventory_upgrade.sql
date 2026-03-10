-- 药品档案与批次库存升级脚本
-- 适用于现有 anyi 数据库，执行前请先备份。

ALTER TABLE `medicines`
  ADD COLUMN IF NOT EXISTS `category_name` varchar(50) NOT NULL DEFAULT '未分类' COMMENT '药品分类，如中成药/西药' AFTER `unit`,
  ADD COLUMN IF NOT EXISTS `prescription_type` varchar(20) NOT NULL DEFAULT 'RX' COMMENT '处方属性：RX/OTC' AFTER `category_name`,
  ADD COLUMN IF NOT EXISTS `is_antibiotic` tinyint NOT NULL DEFAULT 0 COMMENT '是否抗生素：1是 0否' AFTER `prescription_type`,
  ADD COLUMN IF NOT EXISTS `approval_number` varchar(100) NULL DEFAULT NULL COMMENT '国药准字/批准文号' AFTER `is_antibiotic`,
  ADD COLUMN IF NOT EXISTS `shelf_life_days` int NOT NULL DEFAULT 0 COMMENT '保质期天数' AFTER `approval_number`,
  ADD COLUMN IF NOT EXISTS `storage_condition` varchar(255) NULL DEFAULT NULL COMMENT '储存条件' AFTER `shelf_life_days`,
  ADD COLUMN IF NOT EXISTS `expiry_warning_days` int NOT NULL DEFAULT 30 COMMENT '近效期预警天数' AFTER `storage_condition`;

ALTER TABLE `medicine_prices_stocks`
  ADD UNIQUE KEY `uniq_medicine_id` (`medicine_id`);

ALTER TABLE `medicine_stock_records`
  ADD COLUMN IF NOT EXISTS `batch_id` int NULL DEFAULT NULL COMMENT '关联批次ID' AFTER `operator_admin_id`,
  ADD COLUMN IF NOT EXISTS `batch_no` varchar(100) NULL DEFAULT NULL COMMENT '批次号快照' AFTER `batch_id`,
  ADD COLUMN IF NOT EXISTS `expiry_date` date NULL DEFAULT NULL COMMENT '有效期快照' AFTER `batch_no`,
  ADD COLUMN IF NOT EXISTS `business_target` varchar(100) NULL DEFAULT NULL COMMENT '出库去向/入库来源' AFTER `expiry_date`;

ALTER TABLE `medicine_stock_records`
  MODIFY COLUMN `source_type` varchar(50) NOT NULL DEFAULT 'manual_in' COMMENT '来源类型';

UPDATE `medicine_stock_records` SET `source_type` = 'purchase_in' WHERE `source_type` = 'purchase';
UPDATE `medicine_stock_records` SET `source_type` = 'return_in' WHERE `source_type` = 'return';
UPDATE `medicine_stock_records` SET `source_type` = 'outpatient_dispense' WHERE `source_type` = 'dispense';
CREATE TABLE IF NOT EXISTS `medicine_inventory_batches` (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '批次主键',
  `medicine_id` int NOT NULL COMMENT '药品ID',
  `batch_no` varchar(100) NOT NULL COMMENT '批次号',
  `stock_quantity` int NOT NULL DEFAULT 0 COMMENT '当前批次库存',
  `production_date` date NULL DEFAULT NULL COMMENT '生产日期',
  `expiry_date` date NULL DEFAULT NULL COMMENT '有效期至',
  `received_at` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '入库时间',
  `purchase_price` decimal(10,2) NULL DEFAULT NULL COMMENT '采购单价',
  `storage_location` varchar(100) NULL DEFAULT NULL COMMENT '存放货位',
  `storage_condition` varchar(255) NULL DEFAULT NULL COMMENT '批次储存条件',
  `remark` varchar(255) NULL DEFAULT NULL COMMENT '备注',
  `created_at` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_medicine_batch_expiry` (`medicine_id`, `batch_no`, `expiry_date`),
  KEY `idx_batch_expiry` (`expiry_date`),
  CONSTRAINT `fk_batch_medicine` FOREIGN KEY (`medicine_id`) REFERENCES `medicines` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='药品批次库存表';

CREATE TABLE IF NOT EXISTS `medicine_stock_record_details` (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '明细主键',
  `stock_record_id` int NOT NULL COMMENT '关联出入库主记录',
  `medicine_id` int NOT NULL COMMENT '药品ID',
  `batch_id` int NULL DEFAULT NULL COMMENT '关联批次ID',
  `batch_no` varchar(100) NOT NULL COMMENT '批次号快照',
  `change_quantity` int NOT NULL COMMENT '本批次变更数量',
  `before_batch_stock` int NOT NULL COMMENT '本批次变更前库存',
  `after_batch_stock` int NOT NULL COMMENT '本批次变更后库存',
  `expiry_date` date NULL DEFAULT NULL COMMENT '有效期快照',
  `created_at` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_stock_record_id` (`stock_record_id`),
  KEY `idx_detail_medicine_id` (`medicine_id`),
  CONSTRAINT `fk_stock_detail_record` FOREIGN KEY (`stock_record_id`) REFERENCES `medicine_stock_records` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  CONSTRAINT `fk_stock_detail_batch` FOREIGN KEY (`batch_id`) REFERENCES `medicine_inventory_batches` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT,
  CONSTRAINT `fk_stock_detail_medicine` FOREIGN KEY (`medicine_id`) REFERENCES `medicines` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='药品出入库批次明细表';

-- 可选：为已有药品补默认分类
UPDATE `medicines` SET `category_name` = '中成药' WHERE `category_name` = '未分类' AND (`comment` LIKE '%中成药%' OR `description` LIKE '%丸%');
UPDATE `medicines` SET `category_name` = '西药' WHERE `category_name` = '未分类';
UPDATE `medicines` SET `prescription_type` = 'RX' WHERE `prescription_type` NOT IN ('RX', 'OTC') OR `prescription_type` IS NULL;
UPDATE `medicines` SET `storage_condition` = COALESCE(`storage_condition`, '阴凉干燥处保存');
UPDATE `medicines` SET `expiry_warning_days` = 30 WHERE `expiry_warning_days` IS NULL OR `expiry_warning_days` <= 0;

-- source_type 建议值说明（无需建枚举，后端已做校验）
-- 入库：purchase_in, return_in, transfer_in, manual_in, inventory_profit
-- 出库：outpatient_dispense, inpatient_dispense, department_pickup, transfer_out, damage, destroy, manual_out, inventory_loss


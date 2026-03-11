-- 为 drugorder_info 表添加 drug_name 字段
-- 用于存储下单时的药品名称快照

-- 添加字段
ALTER TABLE `drugorder_info` 
ADD COLUMN `drug_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '药品名称' AFTER `drug_code`;

-- 更新现有数据，从 medicines 表关联查询药品名称
UPDATE `drugorder_info` doi
INNER JOIN `medicines` m ON doi.drug_code = m.id
SET doi.drug_name = m.name
WHERE doi.drug_name IS NULL;

-- 为 drug_name 字段添加索引以优化查询性能
ALTER TABLE `drugorder_info` 
ADD INDEX `idx_drug_name` (`drug_name` ASC) USING BTREE COMMENT '药品名称索引';

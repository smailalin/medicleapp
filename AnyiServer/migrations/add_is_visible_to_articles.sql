-- 为 articles 表添加 is_visible 字段用于控制文章可见性
-- 执行时间：2026-03-11
-- 用途：支持管理端文章显示/隐藏功能

-- 添加 is_visible 字段（如果不存在）
-- 注意：MySQL 不支持 ADD COLUMN IF NOT EXISTS，所以先检查
SET @column_exists = (
    SELECT COUNT(*) 
    FROM information_schema.COLUMNS 
    WHERE TABLE_SCHEMA = DATABASE() 
      AND TABLE_NAME = 'articles' 
      AND COLUMN_NAME = 'is_visible'
);

SET @sql = IF(
    @column_exists = 0,
    'ALTER TABLE articles ADD COLUMN is_visible TINYINT(1) DEFAULT 1 COMMENT \'文章是否可见：1-显示，0-隐藏\'',
    'SELECT "Column is_visible already exists" AS message'
);

PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 为 is_visible 字段添加索引（如果不存在）
SET @index_exists = (
    SELECT COUNT(*) 
    FROM information_schema.STATISTICS 
    WHERE TABLE_SCHEMA = DATABASE() 
      AND TABLE_NAME = 'articles' 
      AND INDEX_NAME = 'idx_articles_is_visible'
);

SET @sql = IF(
    @index_exists = 0,
    'CREATE INDEX idx_articles_is_visible ON articles(is_visible)',
    'SELECT "Index idx_articles_is_visible already exists" AS message'
);

PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 验证字段是否添加成功
SELECT COLUMN_NAME, COLUMN_TYPE, COLUMN_DEFAULT, COLUMN_COMMENT
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_NAME = 'articles'
  AND COLUMN_NAME = 'is_visible';

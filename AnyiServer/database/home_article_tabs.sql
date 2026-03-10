DROP TABLE IF EXISTS `article_home_tab_articles`;
DROP TABLE IF EXISTS `article_home_tabs`;

CREATE TABLE `article_home_tabs` (
  `id` int NOT NULL AUTO_INCREMENT,
  `tab_key` varchar(32) NOT NULL,
  `tab_name` varchar(32) NOT NULL,
  `sort` int NOT NULL DEFAULT 0,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_article_home_tabs_key` (`tab_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Home article tabs';

CREATE TABLE `article_home_tab_articles` (
  `id` int NOT NULL AUTO_INCREMENT,
  `tab_id` int NOT NULL,
  `article_id` int NOT NULL,
  `sort` int NOT NULL DEFAULT 0,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tab_article` (`tab_id`, `article_id`),
  KEY `idx_home_tab_article_article_id` (`article_id`),
  CONSTRAINT `fk_home_tab_article_article` FOREIGN KEY (`article_id`) REFERENCES `articles` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_home_tab_article_tab` FOREIGN KEY (`tab_id`) REFERENCES `article_home_tabs` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Home tab and article mapping';

INSERT INTO `article_home_tabs` (`tab_key`, `tab_name`, `sort`, `is_active`)
VALUES
  ('diet', 'ºı÷¨', 1, 1),
  ('food', '“˚ ≥', 2, 1)
ON DUPLICATE KEY UPDATE
  `tab_name` = VALUES(`tab_name`),
  `sort` = VALUES(`sort`),
  `is_active` = VALUES(`is_active`);

INSERT INTO `article_home_tab_articles` (`tab_id`, `article_id`, `sort`)
SELECT t.id, v.article_id, v.sort
FROM `article_home_tabs` t
JOIN (
  SELECT 'diet' AS tab_key, 7 AS article_id, 1 AS sort
  UNION ALL SELECT 'diet', 23, 2
  UNION ALL SELECT 'diet', 54, 3
  UNION ALL SELECT 'diet', 70, 4
  UNION ALL SELECT 'diet', 81, 5
  UNION ALL SELECT 'food', 4, 1
  UNION ALL SELECT 'food', 9, 2
  UNION ALL SELECT 'food', 52, 3
  UNION ALL SELECT 'food', 57, 4
  UNION ALL SELECT 'food', 64, 5
  UNION ALL SELECT 'food', 69, 6
) v ON v.tab_key = t.tab_key
JOIN `articles` a ON a.id = v.article_id
ON DUPLICATE KEY UPDATE
  `sort` = VALUES(`sort`),
  `updated_at` = CURRENT_TIMESTAMP;

-- More examples:
-- Add article 61 to diet tab:
-- INSERT INTO `article_home_tab_articles` (`tab_id`, `article_id`, `sort`)
-- SELECT id, 61, 6 FROM `article_home_tabs` WHERE `tab_key` = 'diet';
--
-- Add article 66 to food tab:
-- INSERT INTO `article_home_tab_articles` (`tab_id`, `article_id`, `sort`)
-- SELECT id, 66, 7 FROM `article_home_tabs` WHERE `tab_key` = 'food';

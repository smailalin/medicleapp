-- 健康中心分类与测试数据 SQL
-- 执行顺序：先建分类表和索引，再插入分类，再插入100条模拟文章
SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS `article_categories` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(50) NOT NULL COMMENT '分类名称',
  `slug` varchar(80) NOT NULL COMMENT '分类标识',
  `sort` int NOT NULL DEFAULT 0 COMMENT '排序值',
  `is_active` tinyint(1) NOT NULL DEFAULT 1 COMMENT '是否启用',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_article_categories_name` (`name`),
  UNIQUE KEY `uk_article_categories_slug` (`slug`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='健康中心文章分类';

SET @idx_exists := (
  SELECT COUNT(1)
  FROM information_schema.statistics
  WHERE table_schema = DATABASE()
    AND table_name = 'articles'
    AND index_name = 'idx_articles_type_id'
);
SET @sql_add_index := IF(@idx_exists = 0, 'ALTER TABLE `articles` ADD INDEX `idx_articles_type_id` (`type_id`)' , 'SELECT 1');
PREPARE stmt_add_index FROM @sql_add_index;
EXECUTE stmt_add_index;
DEALLOCATE PREPARE stmt_add_index;

INSERT INTO `article_categories` (`id`, `name`, `slug`, `sort`, `is_active`) VALUES
  (1, '疾病预防', 'disease-prevention', 1, 1),
  (2, '健康饮食', 'healthy-diet', 2, 1),
  (3, '运动健身', 'fitness-exercise', 3, 1),
  (4, '心理健康', 'mental-health', 4, 1),
  (5, '母婴护理', 'maternal-care', 5, 1)
ON DUPLICATE KEY UPDATE
  `name` = VALUES(`name`),
  `slug` = VALUES(`slug`),
  `sort` = VALUES(`sort`),
  `is_active` = VALUES(`is_active`),
  `updated_at` = NOW();

SET @health_test_author_id := (
  SELECT `user_id`
  FROM `users`
  ORDER BY CASE WHEN `role` IN ('doctor', '1', 1) THEN 0 ELSE 1 END, `user_id` ASC
  LIMIT 1
);
SET @health_test_author_id := COALESCE(@health_test_author_id, (SELECT `user_id` FROM `users` ORDER BY `user_id` ASC LIMIT 1));

DELETE FROM `articles` WHERE `title` LIKE '[分类测试] %';

INSERT INTO `articles`
(`user_id`, `title`, `keyword`, `content`, `type_id`, `view_count`, `like_count`, `commont_count`, `created_at`, `updated_at`)
VALUES
  (@health_test_author_id, '[分类测试] 疾病预防 第01篇：流感季个人防护清单', '分类测试,疾病预防,健康中心', '本文围绕[流感季个人防护清单]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 25, 9, 4, DATE_SUB(NOW(), INTERVAL 0 DAY), DATE_SUB(NOW(), INTERVAL 0 DAY)),
  (@health_test_author_id, '[分类测试] 疾病预防 第02篇：家庭常备药箱整理要点', '分类测试,疾病预防,健康中心', '本文围绕[家庭常备药箱整理要点]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 27, 10, 5, DATE_SUB(NOW(), INTERVAL 1 DAY), DATE_SUB(NOW(), INTERVAL 1 DAY)),
  (@health_test_author_id, '[分类测试] 疾病预防 第03篇：手足口高发期消毒流程', '分类测试,疾病预防,健康中心', '本文围绕[手足口高发期消毒流程]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 29, 11, 6, DATE_SUB(NOW(), INTERVAL 2 DAY), DATE_SUB(NOW(), INTERVAL 2 DAY)),
  (@health_test_author_id, '[分类测试] 疾病预防 第04篇：诺如病毒居家隔离建议', '分类测试,疾病预防,健康中心', '本文围绕[诺如病毒居家隔离建议]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 31, 12, 7, DATE_SUB(NOW(), INTERVAL 3 DAY), DATE_SUB(NOW(), INTERVAL 3 DAY)),
  (@health_test_author_id, '[分类测试] 疾病预防 第05篇：儿童疫苗接种时间提醒', '分类测试,疾病预防,健康中心', '本文围绕[儿童疫苗接种时间提醒]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 33, 13, 8, DATE_SUB(NOW(), INTERVAL 4 DAY), DATE_SUB(NOW(), INTERVAL 4 DAY)),
  (@health_test_author_id, '[分类测试] 疾病预防 第06篇：高血压日常监测方法', '分类测试,疾病预防,健康中心', '本文围绕[高血压日常监测方法]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 35, 14, 9, DATE_SUB(NOW(), INTERVAL 5 DAY), DATE_SUB(NOW(), INTERVAL 5 DAY)),
  (@health_test_author_id, '[分类测试] 疾病预防 第07篇：糖尿病足早期预警信号', '分类测试,疾病预防,健康中心', '本文围绕[糖尿病足早期预警信号]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 37, 15, 10, DATE_SUB(NOW(), INTERVAL 6 DAY), DATE_SUB(NOW(), INTERVAL 6 DAY)),
  (@health_test_author_id, '[分类测试] 疾病预防 第08篇：肠胃炎饮食恢复步骤', '分类测试,疾病预防,健康中心', '本文围绕[肠胃炎饮食恢复步骤]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 39, 16, 11, DATE_SUB(NOW(), INTERVAL 7 DAY), DATE_SUB(NOW(), INTERVAL 7 DAY)),
  (@health_test_author_id, '[分类测试] 疾病预防 第09篇：春季花粉过敏防护技巧', '分类测试,疾病预防,健康中心', '本文围绕[春季花粉过敏防护技巧]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 41, 17, 12, DATE_SUB(NOW(), INTERVAL 8 DAY), DATE_SUB(NOW(), INTERVAL 8 DAY)),
  (@health_test_author_id, '[分类测试] 疾病预防 第10篇：久坐人群血栓预防动作', '分类测试,疾病预防,健康中心', '本文围绕[久坐人群血栓预防动作]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 43, 18, 13, DATE_SUB(NOW(), INTERVAL 9 DAY), DATE_SUB(NOW(), INTERVAL 9 DAY)),
  (@health_test_author_id, '[分类测试] 疾病预防 第11篇：办公室空气净化建议', '分类测试,疾病预防,健康中心', '本文围绕[办公室空气净化建议]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 45, 19, 14, DATE_SUB(NOW(), INTERVAL 10 DAY), DATE_SUB(NOW(), INTERVAL 10 DAY)),
  (@health_test_author_id, '[分类测试] 疾病预防 第12篇：雨季皮肤真菌感染预防', '分类测试,疾病预防,健康中心', '本文围绕[雨季皮肤真菌感染预防]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 47, 20, 15, DATE_SUB(NOW(), INTERVAL 11 DAY), DATE_SUB(NOW(), INTERVAL 11 DAY)),
  (@health_test_author_id, '[分类测试] 疾病预防 第13篇：中老年跌倒风险排查', '分类测试,疾病预防,健康中心', '本文围绕[中老年跌倒风险排查]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 49, 21, 16, DATE_SUB(NOW(), INTERVAL 12 DAY), DATE_SUB(NOW(), INTERVAL 12 DAY)),
  (@health_test_author_id, '[分类测试] 疾病预防 第14篇：冬季呼吸道保暖方案', '分类测试,疾病预防,健康中心', '本文围绕[冬季呼吸道保暖方案]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 51, 22, 17, DATE_SUB(NOW(), INTERVAL 13 DAY), DATE_SUB(NOW(), INTERVAL 13 DAY)),
  (@health_test_author_id, '[分类测试] 疾病预防 第15篇：慢性鼻炎居家护理细节', '分类测试,疾病预防,健康中心', '本文围绕[慢性鼻炎居家护理细节]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 53, 23, 0, DATE_SUB(NOW(), INTERVAL 14 DAY), DATE_SUB(NOW(), INTERVAL 14 DAY)),
  (@health_test_author_id, '[分类测试] 疾病预防 第16篇：家庭急救包每月检查法', '分类测试,疾病预防,健康中心', '本文围绕[家庭急救包每月检查法]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 55, 24, 1, DATE_SUB(NOW(), INTERVAL 15 DAY), DATE_SUB(NOW(), INTERVAL 15 DAY)),
  (@health_test_author_id, '[分类测试] 疾病预防 第17篇：公共场所接触后清洁规范', '分类测试,疾病预防,健康中心', '本文围绕[公共场所接触后清洁规范]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 57, 25, 2, DATE_SUB(NOW(), INTERVAL 16 DAY), DATE_SUB(NOW(), INTERVAL 16 DAY)),
  (@health_test_author_id, '[分类测试] 疾病预防 第18篇：高温中暑早期识别方法', '分类测试,疾病预防,健康中心', '本文围绕[高温中暑早期识别方法]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 59, 26, 3, DATE_SUB(NOW(), INTERVAL 17 DAY), DATE_SUB(NOW(), INTERVAL 17 DAY)),
  (@health_test_author_id, '[分类测试] 疾病预防 第19篇：旅行途中传染病规避策略', '分类测试,疾病预防,健康中心', '本文围绕[旅行途中传染病规避策略]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 61, 27, 4, DATE_SUB(NOW(), INTERVAL 18 DAY), DATE_SUB(NOW(), INTERVAL 18 DAY)),
  (@health_test_author_id, '[分类测试] 疾病预防 第20篇：夜班人群免疫力维护要点', '分类测试,疾病预防,健康中心', '本文围绕[夜班人群免疫力维护要点]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 63, 28, 5, DATE_SUB(NOW(), INTERVAL 19 DAY), DATE_SUB(NOW(), INTERVAL 19 DAY)),
  (@health_test_author_id, '[分类测试] 健康饮食 第01篇：一周高纤早餐搭配', '分类测试,健康饮食,健康中心', '本文围绕[一周高纤早餐搭配]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 38, 16, 7, DATE_SUB(NOW(), INTERVAL 20 DAY), DATE_SUB(NOW(), INTERVAL 20 DAY)),
  (@health_test_author_id, '[分类测试] 健康饮食 第02篇：控糖人群晚餐替换方案', '分类测试,健康饮食,健康中心', '本文围绕[控糖人群晚餐替换方案]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 40, 17, 8, DATE_SUB(NOW(), INTERVAL 21 DAY), DATE_SUB(NOW(), INTERVAL 21 DAY)),
  (@health_test_author_id, '[分类测试] 健康饮食 第03篇：减脂期优质蛋白选择', '分类测试,健康饮食,健康中心', '本文围绕[减脂期优质蛋白选择]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 42, 18, 9, DATE_SUB(NOW(), INTERVAL 22 DAY), DATE_SUB(NOW(), INTERVAL 22 DAY)),
  (@health_test_author_id, '[分类测试] 健康饮食 第04篇：外卖场景低油低盐技巧', '分类测试,健康饮食,健康中心', '本文围绕[外卖场景低油低盐技巧]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 44, 19, 10, DATE_SUB(NOW(), INTERVAL 23 DAY), DATE_SUB(NOW(), INTERVAL 23 DAY)),
  (@health_test_author_id, '[分类测试] 健康饮食 第05篇：儿童挑食营养补齐办法', '分类测试,健康饮食,健康中心', '本文围绕[儿童挑食营养补齐办法]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 46, 20, 11, DATE_SUB(NOW(), INTERVAL 24 DAY), DATE_SUB(NOW(), INTERVAL 24 DAY)),
  (@health_test_author_id, '[分类测试] 健康饮食 第06篇：地中海饮食入门组合', '分类测试,健康饮食,健康中心', '本文围绕[地中海饮食入门组合]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 48, 21, 12, DATE_SUB(NOW(), INTERVAL 25 DAY), DATE_SUB(NOW(), INTERVAL 25 DAY)),
  (@health_test_author_id, '[分类测试] 健康饮食 第07篇：孕期补铁食谱建议', '分类测试,健康饮食,健康中心', '本文围绕[孕期补铁食谱建议]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 50, 22, 13, DATE_SUB(NOW(), INTERVAL 26 DAY), DATE_SUB(NOW(), INTERVAL 26 DAY)),
  (@health_test_author_id, '[分类测试] 健康饮食 第08篇：高尿酸人群饮食红线', '分类测试,健康饮食,健康中心', '本文围绕[高尿酸人群饮食红线]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 52, 23, 14, DATE_SUB(NOW(), INTERVAL 27 DAY), DATE_SUB(NOW(), INTERVAL 27 DAY)),
  (@health_test_author_id, '[分类测试] 健康饮食 第09篇：办公室下午茶健康替代', '分类测试,健康饮食,健康中心', '本文围绕[办公室下午茶健康替代]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 54, 24, 15, DATE_SUB(NOW(), INTERVAL 28 DAY), DATE_SUB(NOW(), INTERVAL 28 DAY)),
  (@health_test_author_id, '[分类测试] 健康饮食 第10篇：健身后恢复餐结构模板', '分类测试,健康饮食,健康中心', '本文围绕[健身后恢复餐结构模板]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 56, 25, 16, DATE_SUB(NOW(), INTERVAL 29 DAY), DATE_SUB(NOW(), INTERVAL 29 DAY)),
  (@health_test_author_id, '[分类测试] 健康饮食 第11篇：中老年补钙饮食清单', '分类测试,健康饮食,健康中心', '本文围绕[中老年补钙饮食清单]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 58, 26, 17, DATE_SUB(NOW(), INTERVAL 30 DAY), DATE_SUB(NOW(), INTERVAL 30 DAY)),
  (@health_test_author_id, '[分类测试] 健康饮食 第12篇：冬季暖胃低脂汤品', '分类测试,健康饮食,健康中心', '本文围绕[冬季暖胃低脂汤品]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 60, 27, 0, DATE_SUB(NOW(), INTERVAL 31 DAY), DATE_SUB(NOW(), INTERVAL 31 DAY)),
  (@health_test_author_id, '[分类测试] 健康饮食 第13篇：低GI主食轮换表', '分类测试,健康饮食,健康中心', '本文围绕[低GI主食轮换表]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 62, 28, 1, DATE_SUB(NOW(), INTERVAL 32 DAY), DATE_SUB(NOW(), INTERVAL 32 DAY)),
  (@health_test_author_id, '[分类测试] 健康饮食 第14篇：夜宵选择不发胖策略', '分类测试,健康饮食,健康中心', '本文围绕[夜宵选择不发胖策略]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 64, 29, 2, DATE_SUB(NOW(), INTERVAL 33 DAY), DATE_SUB(NOW(), INTERVAL 33 DAY)),
  (@health_test_author_id, '[分类测试] 健康饮食 第15篇：饮水计划科学分配', '分类测试,健康饮食,健康中心', '本文围绕[饮水计划科学分配]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 66, 30, 3, DATE_SUB(NOW(), INTERVAL 34 DAY), DATE_SUB(NOW(), INTERVAL 34 DAY)),
  (@health_test_author_id, '[分类测试] 健康饮食 第16篇：肠道友好发酵食物选择', '分类测试,健康饮食,健康中心', '本文围绕[肠道友好发酵食物选择]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 68, 31, 4, DATE_SUB(NOW(), INTERVAL 35 DAY), DATE_SUB(NOW(), INTERVAL 35 DAY)),
  (@health_test_author_id, '[分类测试] 健康饮食 第17篇：高血脂人群烹饪方式', '分类测试,健康饮食,健康中心', '本文围绕[高血脂人群烹饪方式]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 70, 32, 5, DATE_SUB(NOW(), INTERVAL 36 DAY), DATE_SUB(NOW(), INTERVAL 36 DAY)),
  (@health_test_author_id, '[分类测试] 健康饮食 第18篇：家庭控盐实操细节', '分类测试,健康饮食,健康中心', '本文围绕[家庭控盐实操细节]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 72, 33, 6, DATE_SUB(NOW(), INTERVAL 37 DAY), DATE_SUB(NOW(), INTERVAL 37 DAY)),
  (@health_test_author_id, '[分类测试] 健康饮食 第19篇：减重平台期饮食微调', '分类测试,健康饮食,健康中心', '本文围绕[减重平台期饮食微调]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 74, 34, 7, DATE_SUB(NOW(), INTERVAL 38 DAY), DATE_SUB(NOW(), INTERVAL 38 DAY)),
  (@health_test_author_id, '[分类测试] 健康饮食 第20篇：周末备餐效率方案', '分类测试,健康饮食,健康中心', '本文围绕[周末备餐效率方案]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 76, 35, 8, DATE_SUB(NOW(), INTERVAL 39 DAY), DATE_SUB(NOW(), INTERVAL 39 DAY)),
  (@health_test_author_id, '[分类测试] 运动健身 第01篇：新手入门快走计划', '分类测试,运动健身,健康中心', '本文围绕[新手入门快走计划]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 51, 23, 10, DATE_SUB(NOW(), INTERVAL 40 DAY), DATE_SUB(NOW(), INTERVAL 40 DAY)),
  (@health_test_author_id, '[分类测试] 运动健身 第02篇：居家核心训练10分钟', '分类测试,运动健身,健康中心', '本文围绕[居家核心训练10分钟]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 53, 24, 11, DATE_SUB(NOW(), INTERVAL 41 DAY), DATE_SUB(NOW(), INTERVAL 41 DAY)),
  (@health_test_author_id, '[分类测试] 运动健身 第03篇：弹力带全身激活训练', '分类测试,运动健身,健康中心', '本文围绕[弹力带全身激活训练]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 55, 25, 12, DATE_SUB(NOW(), INTERVAL 42 DAY), DATE_SUB(NOW(), INTERVAL 42 DAY)),
  (@health_test_author_id, '[分类测试] 运动健身 第04篇：久坐办公肩颈拉伸流程', '分类测试,运动健身,健康中心', '本文围绕[久坐办公肩颈拉伸流程]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 57, 26, 13, DATE_SUB(NOW(), INTERVAL 43 DAY), DATE_SUB(NOW(), INTERVAL 43 DAY)),
  (@health_test_author_id, '[分类测试] 运动健身 第05篇：跑步前动态热身模板', '分类测试,运动健身,健康中心', '本文围绕[跑步前动态热身模板]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 59, 27, 14, DATE_SUB(NOW(), INTERVAL 44 DAY), DATE_SUB(NOW(), INTERVAL 44 DAY)),
  (@health_test_author_id, '[分类测试] 运动健身 第06篇：跑步后放松拉伸步骤', '分类测试,运动健身,健康中心', '本文围绕[跑步后放松拉伸步骤]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 61, 28, 15, DATE_SUB(NOW(), INTERVAL 45 DAY), DATE_SUB(NOW(), INTERVAL 45 DAY)),
  (@health_test_author_id, '[分类测试] 运动健身 第07篇：膝关节友好下肢训练', '分类测试,运动健身,健康中心', '本文围绕[膝关节友好下肢训练]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 63, 29, 16, DATE_SUB(NOW(), INTERVAL 46 DAY), DATE_SUB(NOW(), INTERVAL 46 DAY)),
  (@health_test_author_id, '[分类测试] 运动健身 第08篇：女性力量训练基础动作', '分类测试,运动健身,健康中心', '本文围绕[女性力量训练基础动作]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 65, 30, 17, DATE_SUB(NOW(), INTERVAL 47 DAY), DATE_SUB(NOW(), INTERVAL 47 DAY)),
  (@health_test_author_id, '[分类测试] 运动健身 第09篇：男性增肌饮食与训练配比', '分类测试,运动健身,健康中心', '本文围绕[男性增肌饮食与训练配比]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 67, 31, 0, DATE_SUB(NOW(), INTERVAL 48 DAY), DATE_SUB(NOW(), INTERVAL 48 DAY)),
  (@health_test_author_id, '[分类测试] 运动健身 第10篇：高效燃脂间歇训练法', '分类测试,运动健身,健康中心', '本文围绕[高效燃脂间歇训练法]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 69, 32, 1, DATE_SUB(NOW(), INTERVAL 49 DAY), DATE_SUB(NOW(), INTERVAL 49 DAY)),
  (@health_test_author_id, '[分类测试] 运动健身 第11篇：晨练与夜练如何选择', '分类测试,运动健身,健康中心', '本文围绕[晨练与夜练如何选择]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 71, 33, 2, DATE_SUB(NOW(), INTERVAL 50 DAY), DATE_SUB(NOW(), INTERVAL 50 DAY)),
  (@health_test_author_id, '[分类测试] 运动健身 第12篇：体态矫正背部强化动作', '分类测试,运动健身,健康中心', '本文围绕[体态矫正背部强化动作]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 73, 34, 3, DATE_SUB(NOW(), INTERVAL 51 DAY), DATE_SUB(NOW(), INTERVAL 51 DAY)),
  (@health_test_author_id, '[分类测试] 运动健身 第13篇：家庭无器械心肺训练', '分类测试,运动健身,健康中心', '本文围绕[家庭无器械心肺训练]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 75, 35, 4, DATE_SUB(NOW(), INTERVAL 52 DAY), DATE_SUB(NOW(), INTERVAL 52 DAY)),
  (@health_test_author_id, '[分类测试] 运动健身 第14篇：亲子互动运动安排', '分类测试,运动健身,健康中心', '本文围绕[亲子互动运动安排]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 77, 36, 5, DATE_SUB(NOW(), INTERVAL 53 DAY), DATE_SUB(NOW(), INTERVAL 53 DAY)),
  (@health_test_author_id, '[分类测试] 运动健身 第15篇：老年人安全平衡训练', '分类测试,运动健身,健康中心', '本文围绕[老年人安全平衡训练]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 79, 1, 6, DATE_SUB(NOW(), INTERVAL 54 DAY), DATE_SUB(NOW(), INTERVAL 54 DAY)),
  (@health_test_author_id, '[分类测试] 运动健身 第16篇：体脂监测与训练调整', '分类测试,运动健身,健康中心', '本文围绕[体脂监测与训练调整]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 81, 2, 7, DATE_SUB(NOW(), INTERVAL 55 DAY), DATE_SUB(NOW(), INTERVAL 55 DAY)),
  (@health_test_author_id, '[分类测试] 运动健身 第17篇：运动后睡眠优化建议', '分类测试,运动健身,健康中心', '本文围绕[运动后睡眠优化建议]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 83, 3, 8, DATE_SUB(NOW(), INTERVAL 56 DAY), DATE_SUB(NOW(), INTERVAL 56 DAY)),
  (@health_test_author_id, '[分类测试] 运动健身 第18篇：周训练周期排班范例', '分类测试,运动健身,健康中心', '本文围绕[周训练周期排班范例]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 85, 4, 9, DATE_SUB(NOW(), INTERVAL 57 DAY), DATE_SUB(NOW(), INTERVAL 57 DAY)),
  (@health_test_author_id, '[分类测试] 运动健身 第19篇：运动损伤早期处置方法', '分类测试,运动健身,健康中心', '本文围绕[运动损伤早期处置方法]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 87, 5, 10, DATE_SUB(NOW(), INTERVAL 58 DAY), DATE_SUB(NOW(), INTERVAL 58 DAY)),
  (@health_test_author_id, '[分类测试] 运动健身 第20篇：雨天室内替代训练清单', '分类测试,运动健身,健康中心', '本文围绕[雨天室内替代训练清单]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 89, 6, 11, DATE_SUB(NOW(), INTERVAL 59 DAY), DATE_SUB(NOW(), INTERVAL 59 DAY)),
  (@health_test_author_id, '[分类测试] 心理健康 第01篇：焦虑情绪3分钟缓解法', '分类测试,心理健康,健康中心', '本文围绕[焦虑情绪3分钟缓解法]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 64, 30, 13, DATE_SUB(NOW(), INTERVAL 60 DAY), DATE_SUB(NOW(), INTERVAL 60 DAY)),
  (@health_test_author_id, '[分类测试] 心理健康 第02篇：失眠前放松呼吸训练', '分类测试,心理健康,健康中心', '本文围绕[失眠前放松呼吸训练]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 66, 31, 14, DATE_SUB(NOW(), INTERVAL 61 DAY), DATE_SUB(NOW(), INTERVAL 61 DAY)),
  (@health_test_author_id, '[分类测试] 心理健康 第03篇：长期压力自我评估清单', '分类测试,心理健康,健康中心', '本文围绕[长期压力自我评估清单]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 68, 32, 15, DATE_SUB(NOW(), INTERVAL 62 DAY), DATE_SUB(NOW(), INTERVAL 62 DAY)),
  (@health_test_author_id, '[分类测试] 心理健康 第04篇：情绪低落日记记录模板', '分类测试,心理健康,健康中心', '本文围绕[情绪低落日记记录模板]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 70, 33, 16, DATE_SUB(NOW(), INTERVAL 63 DAY), DATE_SUB(NOW(), INTERVAL 63 DAY)),
  (@health_test_author_id, '[分类测试] 心理健康 第05篇：职场倦怠恢复节奏建议', '分类测试,心理健康,健康中心', '本文围绕[职场倦怠恢复节奏建议]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 72, 34, 17, DATE_SUB(NOW(), INTERVAL 64 DAY), DATE_SUB(NOW(), INTERVAL 64 DAY)),
  (@health_test_author_id, '[分类测试] 心理健康 第06篇：社交恐惧渐进练习方法', '分类测试,心理健康,健康中心', '本文围绕[社交恐惧渐进练习方法]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 74, 35, 0, DATE_SUB(NOW(), INTERVAL 65 DAY), DATE_SUB(NOW(), INTERVAL 65 DAY)),
  (@health_test_author_id, '[分类测试] 心理健康 第07篇：考试压力心理调节步骤', '分类测试,心理健康,健康中心', '本文围绕[考试压力心理调节步骤]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 76, 36, 1, DATE_SUB(NOW(), INTERVAL 66 DAY), DATE_SUB(NOW(), INTERVAL 66 DAY)),
  (@health_test_author_id, '[分类测试] 心理健康 第08篇：亲密关系沟通降冲突技巧', '分类测试,心理健康,健康中心', '本文围绕[亲密关系沟通降冲突技巧]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 78, 1, 2, DATE_SUB(NOW(), INTERVAL 67 DAY), DATE_SUB(NOW(), INTERVAL 67 DAY)),
  (@health_test_author_id, '[分类测试] 心理健康 第09篇：高敏感人群情绪边界建立', '分类测试,心理健康,健康中心', '本文围绕[高敏感人群情绪边界建立]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 80, 2, 3, DATE_SUB(NOW(), INTERVAL 68 DAY), DATE_SUB(NOW(), INTERVAL 68 DAY)),
  (@health_test_author_id, '[分类测试] 心理健康 第10篇：拖延行为拆解与行动法', '分类测试,心理健康,健康中心', '本文围绕[拖延行为拆解与行动法]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 82, 3, 4, DATE_SUB(NOW(), INTERVAL 69 DAY), DATE_SUB(NOW(), INTERVAL 69 DAY)),
  (@health_test_author_id, '[分类测试] 心理健康 第11篇：正念练习入门流程', '分类测试,心理健康,健康中心', '本文围绕[正念练习入门流程]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 84, 4, 5, DATE_SUB(NOW(), INTERVAL 70 DAY), DATE_SUB(NOW(), INTERVAL 70 DAY)),
  (@health_test_author_id, '[分类测试] 心理健康 第12篇：愤怒情绪快速降温技巧', '分类测试,心理健康,健康中心', '本文围绕[愤怒情绪快速降温技巧]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 86, 5, 6, DATE_SUB(NOW(), INTERVAL 71 DAY), DATE_SUB(NOW(), INTERVAL 71 DAY)),
  (@health_test_author_id, '[分类测试] 心理健康 第13篇：悲伤期自我照护建议', '分类测试,心理健康,健康中心', '本文围绕[悲伤期自我照护建议]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 88, 6, 7, DATE_SUB(NOW(), INTERVAL 72 DAY), DATE_SUB(NOW(), INTERVAL 72 DAY)),
  (@health_test_author_id, '[分类测试] 心理健康 第14篇：儿童情绪表达引导方式', '分类测试,心理健康,健康中心', '本文围绕[儿童情绪表达引导方式]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 90, 7, 8, DATE_SUB(NOW(), INTERVAL 73 DAY), DATE_SUB(NOW(), INTERVAL 73 DAY)),
  (@health_test_author_id, '[分类测试] 心理健康 第15篇：青少年手机依赖干预点', '分类测试,心理健康,健康中心', '本文围绕[青少年手机依赖干预点]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 92, 8, 9, DATE_SUB(NOW(), INTERVAL 74 DAY), DATE_SUB(NOW(), INTERVAL 74 DAY)),
  (@health_test_author_id, '[分类测试] 心理健康 第16篇：产后情绪波动识别信号', '分类测试,心理健康,健康中心', '本文围绕[产后情绪波动识别信号]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 94, 9, 10, DATE_SUB(NOW(), INTERVAL 75 DAY), DATE_SUB(NOW(), INTERVAL 75 DAY)),
  (@health_test_author_id, '[分类测试] 心理健康 第17篇：独居人群心理支持资源', '分类测试,心理健康,健康中心', '本文围绕[独居人群心理支持资源]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 96, 10, 11, DATE_SUB(NOW(), INTERVAL 76 DAY), DATE_SUB(NOW(), INTERVAL 76 DAY)),
  (@health_test_author_id, '[分类测试] 心理健康 第18篇：睡前认知卸载练习', '分类测试,心理健康,健康中心', '本文围绕[睡前认知卸载练习]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 98, 11, 12, DATE_SUB(NOW(), INTERVAL 77 DAY), DATE_SUB(NOW(), INTERVAL 77 DAY)),
  (@health_test_author_id, '[分类测试] 心理健康 第19篇：自我否定思维重建方法', '分类测试,心理健康,健康中心', '本文围绕[自我否定思维重建方法]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 100, 12, 13, DATE_SUB(NOW(), INTERVAL 78 DAY), DATE_SUB(NOW(), INTERVAL 78 DAY)),
  (@health_test_author_id, '[分类测试] 心理健康 第20篇：建立稳定作息抗压策略', '分类测试,心理健康,健康中心', '本文围绕[建立稳定作息抗压策略]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 102, 13, 14, DATE_SUB(NOW(), INTERVAL 79 DAY), DATE_SUB(NOW(), INTERVAL 79 DAY)),
  (@health_test_author_id, '[分类测试] 母婴护理 第01篇：孕早期营养补充重点', '分类测试,母婴护理,健康中心', '本文围绕[孕早期营养补充重点]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 77, 1, 16, DATE_SUB(NOW(), INTERVAL 80 DAY), DATE_SUB(NOW(), INTERVAL 80 DAY)),
  (@health_test_author_id, '[分类测试] 母婴护理 第02篇：孕中期体重管理参考', '分类测试,母婴护理,健康中心', '本文围绕[孕中期体重管理参考]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 79, 2, 17, DATE_SUB(NOW(), INTERVAL 81 DAY), DATE_SUB(NOW(), INTERVAL 81 DAY)),
  (@health_test_author_id, '[分类测试] 母婴护理 第03篇：孕晚期睡姿与腰背护理', '分类测试,母婴护理,健康中心', '本文围绕[孕晚期睡姿与腰背护理]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 81, 3, 0, DATE_SUB(NOW(), INTERVAL 82 DAY), DATE_SUB(NOW(), INTERVAL 82 DAY)),
  (@health_test_author_id, '[分类测试] 母婴护理 第04篇：产后恶露观察要点', '分类测试,母婴护理,健康中心', '本文围绕[产后恶露观察要点]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 83, 4, 1, DATE_SUB(NOW(), INTERVAL 83 DAY), DATE_SUB(NOW(), INTERVAL 83 DAY)),
  (@health_test_author_id, '[分类测试] 母婴护理 第05篇：哺乳期饮食与补水建议', '分类测试,母婴护理,健康中心', '本文围绕[哺乳期饮食与补水建议]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 85, 5, 2, DATE_SUB(NOW(), INTERVAL 84 DAY), DATE_SUB(NOW(), INTERVAL 84 DAY)),
  (@health_test_author_id, '[分类测试] 母婴护理 第06篇：新生儿黄疸居家观察', '分类测试,母婴护理,健康中心', '本文围绕[新生儿黄疸居家观察]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 87, 6, 3, DATE_SUB(NOW(), INTERVAL 85 DAY), DATE_SUB(NOW(), INTERVAL 85 DAY)),
  (@health_test_author_id, '[分类测试] 母婴护理 第07篇：婴儿夜醒安抚流程', '分类测试,母婴护理,健康中心', '本文围绕[婴儿夜醒安抚流程]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 89, 7, 4, DATE_SUB(NOW(), INTERVAL 86 DAY), DATE_SUB(NOW(), INTERVAL 86 DAY)),
  (@health_test_author_id, '[分类测试] 母婴护理 第08篇：辅食添加月龄节奏表', '分类测试,母婴护理,健康中心', '本文围绕[辅食添加月龄节奏表]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 91, 8, 5, DATE_SUB(NOW(), INTERVAL 87 DAY), DATE_SUB(NOW(), INTERVAL 87 DAY)),
  (@health_test_author_id, '[分类测试] 母婴护理 第09篇：宝宝发热家庭处理步骤', '分类测试,母婴护理,健康中心', '本文围绕[宝宝发热家庭处理步骤]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 93, 9, 6, DATE_SUB(NOW(), INTERVAL 88 DAY), DATE_SUB(NOW(), INTERVAL 88 DAY)),
  (@health_test_author_id, '[分类测试] 母婴护理 第10篇：母乳喂养含接姿势纠正', '分类测试,母婴护理,健康中心', '本文围绕[母乳喂养含接姿势纠正]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 95, 10, 7, DATE_SUB(NOW(), INTERVAL 89 DAY), DATE_SUB(NOW(), INTERVAL 89 DAY)),
  (@health_test_author_id, '[分类测试] 母婴护理 第11篇：奶粉冲调与储存规范', '分类测试,母婴护理,健康中心', '本文围绕[奶粉冲调与储存规范]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 97, 11, 8, DATE_SUB(NOW(), INTERVAL 90 DAY), DATE_SUB(NOW(), INTERVAL 90 DAY)),
  (@health_test_author_id, '[分类测试] 母婴护理 第12篇：婴儿湿疹日常护理细节', '分类测试,母婴护理,健康中心', '本文围绕[婴儿湿疹日常护理细节]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 99, 12, 9, DATE_SUB(NOW(), INTERVAL 91 DAY), DATE_SUB(NOW(), INTERVAL 91 DAY)),
  (@health_test_author_id, '[分类测试] 母婴护理 第13篇：产后盆底肌恢复训练', '分类测试,母婴护理,健康中心', '本文围绕[产后盆底肌恢复训练]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 101, 13, 10, DATE_SUB(NOW(), INTERVAL 92 DAY), DATE_SUB(NOW(), INTERVAL 92 DAY)),
  (@health_test_author_id, '[分类测试] 母婴护理 第14篇：剖宫产切口护理提醒', '分类测试,母婴护理,健康中心', '本文围绕[剖宫产切口护理提醒]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 103, 14, 11, DATE_SUB(NOW(), INTERVAL 93 DAY), DATE_SUB(NOW(), INTERVAL 93 DAY)),
  (@health_test_author_id, '[分类测试] 母婴护理 第15篇：新手爸妈疫苗接种备忘', '分类测试,母婴护理,健康中心', '本文围绕[新手爸妈疫苗接种备忘]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 105, 15, 12, DATE_SUB(NOW(), INTERVAL 94 DAY), DATE_SUB(NOW(), INTERVAL 94 DAY)),
  (@health_test_author_id, '[分类测试] 母婴护理 第16篇：宝宝便秘饮食调整方法', '分类测试,母婴护理,健康中心', '本文围绕[宝宝便秘饮食调整方法]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 107, 16, 13, DATE_SUB(NOW(), INTERVAL 95 DAY), DATE_SUB(NOW(), INTERVAL 95 DAY)),
  (@health_test_author_id, '[分类测试] 母婴护理 第17篇：亲子睡眠环境优化建议', '分类测试,母婴护理,健康中心', '本文围绕[亲子睡眠环境优化建议]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 109, 17, 14, DATE_SUB(NOW(), INTERVAL 96 DAY), DATE_SUB(NOW(), INTERVAL 96 DAY)),
  (@health_test_author_id, '[分类测试] 母婴护理 第18篇：婴幼儿口腔清洁习惯', '分类测试,母婴护理,健康中心', '本文围绕[婴幼儿口腔清洁习惯]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 111, 18, 15, DATE_SUB(NOW(), INTERVAL 97 DAY), DATE_SUB(NOW(), INTERVAL 97 DAY)),
  (@health_test_author_id, '[分类测试] 母婴护理 第19篇：母婴外出用品清单', '分类测试,母婴护理,健康中心', '本文围绕[母婴外出用品清单]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 113, 19, 16, DATE_SUB(NOW(), INTERVAL 98 DAY), DATE_SUB(NOW(), INTERVAL 98 DAY)),
  (@health_test_author_id, '[分类测试] 母婴护理 第20篇：断奶过渡期情绪安抚法', '分类测试,母婴护理,健康中心', '本文围绕[断奶过渡期情绪安抚法]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 115, 20, 17, DATE_SUB(NOW(), INTERVAL 99 DAY), DATE_SUB(NOW(), INTERVAL 99 DAY));

/*
 Navicat Premium Data Transfer

 Source Server         : newlink
 Source Server Type    : MySQL
 Source Server Version : 80039 (8.0.39)
 Source Host           : localhost:3306
 Source Schema         : anyi-server

 Target Server Type    : MySQL
 Target Server Version : 80039 (8.0.39)
 File Encoding         : 65001

 Date: 14/04/2026 16:30:33
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for admin_users
-- ----------------------------
DROP TABLE IF EXISTS `admin_users`;
CREATE TABLE `admin_users`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '登录用户名',
  `password` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '加密密码',
  `real_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '真实姓名',
  `avatar` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '头像',
  `status` tinyint NULL DEFAULT 1 COMMENT '1-启用, 0-禁用',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `username`(`username` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 3 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of admin_users
-- ----------------------------
INSERT INTO `admin_users` VALUES (1, 'testadmin', '$2b$10$kbpP35TrwivoL6K0KQ.aKO3E.Z0wwkZueF61AGLLA6C680YrmmeyC', 'Test Admin', NULL, 1, '2026-03-01 12:16:17');
INSERT INTO `admin_users` VALUES (2, 'admin', '$2b$10$8sCdv5THalUiSt/7vcjQTuY5zBCK6ACoFyfRSZUdChH9aBCbA.79.', 'admin', NULL, 1, '2026-03-01 12:56:34');

-- ----------------------------
-- Table structure for ai_conversations
-- ----------------------------
DROP TABLE IF EXISTS `ai_conversations`;
CREATE TABLE `ai_conversations`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '用户ID',
  `session_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '会话ID，用于关联多轮对话',
  `user_question` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '用户输入的问题',
  `ai_response` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'AI生成的回复',
  `timestamp_created` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT '数据创建时间',
  `timestamp_updated` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '记录更新时间',
  `user_role` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '用户角色 (e.g., free, premium, admin)',
  `user_tags` json NULL COMMENT '用户标签 (JSON格式, e.g., {\"interests\": [\"tech\", \"sports\"]})',
  `ai_model_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT 'AI模型名称',
  `ai_model_version` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT 'AI模型版本号',
  `ai_confidence_score` decimal(5, 4) NULL DEFAULT NULL COMMENT 'AI回复置信度 (0.0000 - 1.0000)',
  `request_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '请求唯一ID，用于系统追踪',
  `source` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '请求来源 (e.g., web_app, mobile_app, api)',
  `device_info` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '用户设备信息',
  `location` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '用户地理位置 (需注意隐私)',
  `metadata` json NULL COMMENT '其他元数据 (JSON格式)',
  `user_rating` tinyint NULL DEFAULT NULL COMMENT '用户评分 (e.g., 1-5 stars)',
  `user_feedback` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '用户具体反馈文本',
  `human_review_status` enum('pending','approved','rejected') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT 'pending' COMMENT '人工审核状态',
  `input_tokens` int UNSIGNED NULL DEFAULT 0 COMMENT '输入Token数量',
  `output_tokens` int UNSIGNED NULL DEFAULT 0 COMMENT '输出Token数量',
  `response_time_ms` int UNSIGNED NULL DEFAULT 0 COMMENT 'AI响应耗时 (毫秒)',
  `api_cost` decimal(10, 6) NULL DEFAULT 0.000000 COMMENT '本次API调用预估成本',
  `category` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '问题分类 (e.g., tech_support, billing, chitchat)',
  `tags` json NULL COMMENT '自动或手动标签 (JSON格式, e.g., [\"urgent\", \"bug_report\"])',
  `extra_info` json NULL COMMENT '预留JSON字段，用于存储其他可能需要的数据',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_session_id`(`session_id` ASC) USING BTREE,
  INDEX `idx_timestamp_created`(`timestamp_created` ASC) USING BTREE,
  INDEX `idx_user_rating`(`user_rating` ASC) USING BTREE,
  INDEX `idx_category`(`category` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 11 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = 'AI对话数据存储表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of ai_conversations
-- ----------------------------
INSERT INTO `ai_conversations` VALUES (1, 'anonymous', NULL, '头痛、头晕可能的原因包括什么？', '头痛、头晕可能的原因较多，常见的包括：\n\n1. **紧张性头痛**：压力大、疲劳、睡眠不足引起，常表现为头部紧束感。\n2. **偏头痛**：多为单侧搏动性头痛，可伴恶心、畏光、头晕。\n3. **颈椎病**：颈椎退变压迫神经或血管，导致脑供血不足，引发头晕和头颈部疼痛。\n4. **血压异常**：高血压或低血压都可能导致头痛、头晕。\n5. **耳源性疾病**：如良性阵发性位置性眩晕（耳石症）、梅尼埃病，以眩晕为主，常伴恶心、平衡障碍。\n6. **贫血或低血糖**：供氧或能量不足引起头晕、乏力，有时伴头痛。\n7. **脑部疾病**：如脑供血不足、脑炎、脑肿瘤等，需警惕持续或加重症状。\n8. **药物副作用或脱水**：某些药物或饮水不足也可能引发。\n\n建议：若症状频繁、加重或伴视力模糊、呕吐、意识改变等，应及时就医检查，明确病因。', '2025-12-26 13:49:13', '2025-12-26 13:49:13', NULL, NULL, 'qwen-plus', NULL, NULL, NULL, 'web_app', NULL, NULL, NULL, NULL, NULL, 'pending', 49, 237, 6678, 0.000000, NULL, NULL, NULL);
INSERT INTO `ai_conversations` VALUES (2, 'anonymous', NULL, '我头有点痛痛的，可能是什么原因', '头痛可能由多种原因引起，常见的包括：\n\n1. **紧张性头痛**：压力大、熬夜、长时间用眼或低头看手机/电脑容易引发，通常表现为头部紧绷感或钝痛。\n2. **偏头痛**：常为单侧搏动性头痛，可能伴随恶心、怕光、怕声，部分人有家族史。\n3. **感冒或鼻窦炎**：如果伴有鼻塞、流涕、发热，可能是上呼吸道感染或鼻窦充血引起。\n4. **脱水或低血糖**：饮水不足、没按时吃饭也可能导致头痛。\n5. **颈椎问题**：颈部肌肉紧张或颈椎不适可牵连到头部。\n\n建议：\n- 休息片刻，喝点温水，避免强光和噪音。\n- 观察是否有其他症状（如发烧、呕吐、视力模糊等）。\n- 若头痛持续不缓解或加重，建议尽早就医排查原因。\n\n如频繁发作，建议记录头痛时间、诱因和表现，便于医生诊断。', '2025-12-26 14:10:00', '2025-12-26 14:10:00', NULL, NULL, 'qwen-plus', NULL, NULL, NULL, 'web_app', NULL, NULL, NULL, NULL, NULL, 'pending', 51, 217, 5593, 0.000000, NULL, NULL, NULL);
INSERT INTO `ai_conversations` VALUES (3, 'anonymous', NULL, '我的喉咙有点痛，在吞咽的时候有刺痛感，这是什么问题', '喉咙痛且吞咽时有刺痛感，常见原因包括：\n\n1. **病毒性咽炎**：如普通感冒或流感，通常伴有咳嗽、鼻塞等症状。\n2. **细菌感染**：如链球菌性咽炎（化脓性扁桃体炎），可能伴有发热、扁桃体红肿或有白色分泌物。\n3. **局部刺激**：如干燥空气、吸烟、过度用嗓或胃酸反流刺激咽喉。\n4. **过敏反应**：可导致咽喉黏膜肿胀和不适。\n\n建议：\n- 多喝温水，避免辛辣、过热或刺激性食物。\n- 保持室内湿度，避免烟酒。\n- 可尝试含服润喉片或淡盐水漱口缓解症状。\n- 若出现高热、持续疼痛超过3天、吞咽困难或呼吸不畅，请及时就医检查，排除细菌感染等需抗生素治疗的情况。', '2025-12-26 14:19:02', '2025-12-26 14:19:02', NULL, NULL, 'qwen-plus', NULL, NULL, NULL, 'web_app', NULL, NULL, NULL, NULL, NULL, 'pending', 57, 197, 5618, 0.000000, NULL, NULL, NULL);
INSERT INTO `ai_conversations` VALUES (4, 'anonymous', NULL, '我的喉咙有点痛，吞咽有疼痛感', '喉咙痛且吞咽时有疼痛感，常见原因包括：\n\n- **上呼吸道感染**（如感冒或流感）：通常伴随鼻塞、咳嗽、发热等症状。  \n- **急性咽炎或扁桃体炎**：可能由病毒或细菌感染引起，若伴有高热、扁桃体化脓，需警惕链球菌感染。  \n- **干燥或刺激**：空气干燥、吸烟、过度用嗓也可能导致咽喉不适。\n\n**建议：**  \n1. 多喝温水，保持喉咙湿润，避免辛辣、过烫食物。  \n2. 淡盐水漱口，有助于缓解炎症。  \n3. 注意休息，避免疲劳和烟酒刺激。  \n4. 若症状持续超过3天，或出现高热、呼吸困难、吞咽严重困难，建议及时就医，排除细菌感染（如链球菌性咽炎），必要时进行血常规或咽拭子检查，遵医嘱使用药物。', '2025-12-26 14:26:06', '2025-12-26 14:26:06', NULL, NULL, 'qwen-plus', NULL, NULL, NULL, 'web_app', NULL, NULL, NULL, NULL, NULL, 'pending', 51, 205, 6219, 0.000000, NULL, NULL, NULL);
INSERT INTO `ai_conversations` VALUES (5, 'anonymous', NULL, '我的喉咙有点痛，吞咽有疼痛感', '喉咙痛且吞咽时有疼痛感，常见原因包括：\n\n- **上呼吸道感染**：如普通感冒或流感，常伴有咳嗽、鼻塞、发热等症状。  \n- **急性咽炎或扁桃体炎**：多由病毒或细菌感染引起，可能伴随发热、咽部红肿、扁桃体上有白点等。  \n- **干燥或刺激**：空气干燥、吸烟、过度用嗓也可能导致喉咙不适。  \n\n**建议**：  \n1. 多喝温水，保持喉咙湿润。  \n2. 淡盐水漱口，有助于消炎杀菌。  \n3. 避免辛辣、过热或刺激性食物。  \n4. 注意休息，避免过度用嗓。  \n\n如果出现高热、持续疼痛超过3天、呼吸困难或吞咽严重困难，建议及时就医，排除链球菌性咽炎等需抗生素治疗的情况。', '2025-12-26 14:31:33', '2025-12-26 14:31:33', NULL, NULL, 'qwen-plus', NULL, NULL, NULL, 'web_app', NULL, NULL, NULL, NULL, NULL, 'pending', 51, 194, 5594, 0.000000, NULL, NULL, NULL);
INSERT INTO `ai_conversations` VALUES (6, '8d112df6-b2fc-437d-94d3-7500dc553f34', NULL, '我的喉咙有点痛，吞咽有疼痛感', '喉咙痛且吞咽疼痛，常见原因包括：\n\n- **病毒感染**：如普通感冒或流感，通常伴有鼻塞、咳嗽、低烧等症状。\n- **细菌感染**：如链球菌性咽炎，可能伴随高烧、扁桃体红肿或有白色分泌物。\n- **咽喉干燥或刺激**：空气干燥、吸烟或过度用嗓也可能引起。\n- **过敏反应**：过敏引起的咽喉部炎症也可能导致不适。\n\n**建议**：\n1. 多喝温水，避免辛辣、过热或刺激性食物。\n2. 用温盐水漱口（一杯温水加半茶匙盐），每日数次，有助于缓解疼痛。\n3. 可服用非处方止痛药如对乙酰氨基酚或布洛芬缓解症状。\n4. 保持室内湿度，避免烟尘刺激。\n\n⚠️ 若出现高烧（>38.5℃）、持续疼痛超过3天、呼吸困难、吞咽极度困难或扁桃体化脓，请及时就医，排除细菌感染或其他需抗生素治疗的情况。', '2025-12-26 15:51:38', '2025-12-26 15:51:38', NULL, NULL, 'qwen-plus', NULL, NULL, NULL, 'web_app', NULL, NULL, NULL, NULL, NULL, 'pending', 51, 227, 5519, 0.000000, NULL, NULL, NULL);
INSERT INTO `ai_conversations` VALUES (7, '8d112df6-b2fc-437d-94d3-7500dc553f34', NULL, '头大大的痛', '头痛可能由多种原因引起，如紧张性头痛、偏头痛、睡眠不足、压力大、用眼过度或脱水等。建议你：\n\n1. 休息片刻，保持安静、光线柔和的环境；\n2. 适量饮水，避免饥饿；\n3. 可尝试轻柔按摩太阳穴或冷敷/热敷前额；\n4. 若疼痛持续或加重，建议及时就医，排除其他病因。\n\n如频繁头痛，建议记录发作情况并咨询医生。', '2025-12-27 21:31:09', '2025-12-27 21:31:09', NULL, NULL, 'qwen-plus', NULL, NULL, NULL, 'web_app', NULL, NULL, NULL, NULL, NULL, 'pending', 45, 102, 3898, 0.000000, NULL, NULL, NULL);
INSERT INTO `ai_conversations` VALUES (8, '8d112df6-b2fc-437d-94d3-7500dc553f34', NULL, '喉咙痛', '喉咙痛可能由多种原因引起，常见原因包括：\n\n- **病毒感染**：如普通感冒或流感，通常伴有咳嗽、流鼻涕、发热等症状。\n- **细菌感染**：如链球菌性咽炎，常表现为剧烈咽痛、发热、扁桃体红肿有脓点。\n- **环境刺激**：干燥空气、吸烟、空气污染或过度用嗓。\n- **过敏**：过敏性鼻炎导致的后鼻滴漏刺激咽喉。\n\n**建议**：\n1. 多喝温水，保持喉咙湿润。\n2. 淡盐水漱口，缓解炎症。\n3. 避免辛辣、过热或刺激性食物。\n4. 保证休息，避免过度用声。\n5. 可服用非处方含片或解热镇痛药（如对乙酰氨基酚）缓解症状。\n\n⚠️ 若出现高烧不退、吞咽困难、呼吸不畅或症状持续超过3天无改善，建议及时就医，明确是否需抗生素治疗。', '2025-12-30 22:29:09', '2025-12-30 22:29:09', NULL, NULL, 'qwen-plus', NULL, NULL, NULL, 'web_app', NULL, NULL, NULL, NULL, NULL, 'pending', 43, 217, 4981, 0.000000, NULL, NULL, NULL);
INSERT INTO `ai_conversations` VALUES (9, '8d112df6-b2fc-437d-94d3-7500dc553f34', NULL, '头晕', '头晕可能由多种原因引起，常见原因包括：\n\n- **低血压或高血压**：血压异常会影响脑部供血。\n- **贫血**：尤其是缺铁性贫血，常见于女性，伴随乏力、面色苍白。\n- **内耳问题**（如良性阵发性位置性眩晕、梅尼埃病）：常伴旋转感、恶心。\n- **低血糖**：饥饿后出现，伴有心慌、出汗。\n- **颈椎病**：颈部姿势不良影响供血。\n- **过度疲劳或焦虑**：精神压力大也可能引发头晕。\n\n**建议**：\n1. 保持充足休息，避免突然起身。\n2. 规律饮食，避免空腹过久。\n3. 测量血压、血糖，初步排查。\n4. 若头晕频繁、加重或伴头痛、视力模糊、肢体无力等症状，及时就医，进行耳鼻喉科或神经科检查。\n\n注意：持续或严重头晕应尽早就诊，明确病因。', '2026-01-22 11:02:51', '2026-01-22 11:02:51', NULL, NULL, 'qwen-plus', NULL, NULL, NULL, 'web_app', NULL, NULL, NULL, NULL, NULL, 'pending', 42, 207, 8264, 0.000000, NULL, NULL, NULL);
INSERT INTO `ai_conversations` VALUES (10, '8d112df6-b2fc-437d-94d3-7500dc553f34', NULL, '头痛', '头痛可能由多种原因引起，常见的有：\n\n- **紧张性头痛**：压力、焦虑、疲劳或不良姿势导致，通常表现为双侧压迫样钝痛；\n- **偏头痛**：多为单侧搏动性疼痛，可伴恶心、畏光、畏声，部分人有先兆（如视觉异常）；\n- **感冒/鼻窦炎**：前额或面部胀痛，常伴鼻塞、流涕；\n- **血压波动、脱水、睡眠不足、咖啡因戒断、眼睛疲劳（如长时间看屏幕）等**也常见。\n\n⚠️ 需警惕的“危险信号”（建议尽快就医）：\n- 突发剧烈头痛（“一生中最痛的一次”）；\n- 伴发热、颈部僵硬、意识模糊、肢体无力或言语不清；\n- 头痛持续加重、晨起加重或伴呕吐；\n- 50岁后新发头痛，或原有头痛模式明显改变。\n\n✅ 建议：\n- 记录头痛时间、部位、性质、持续时间及可能诱因（如睡眠、饮食、月经、压力）；\n- 保证规律作息、适度饮水、减少屏幕时间、放松减压；\n- 可短期使用对乙酰氨基酚或布洛芬（若无禁忌），但避免每月超10天使用止痛药，以防药物过量性头痛。\n\n如反复发作或影响生活，建议尽早就诊神经内科进一步评估。需要我帮你梳理头痛日记模板吗？', '2026-03-01 14:03:21', '2026-03-01 14:03:21', NULL, NULL, 'qwen-plus', NULL, NULL, NULL, 'web_app', NULL, NULL, NULL, NULL, NULL, 'pending', 42, 322, 8360, 0.000000, NULL, NULL, NULL);

-- ----------------------------
-- Table structure for article_categories
-- ----------------------------
DROP TABLE IF EXISTS `article_categories`;
CREATE TABLE `article_categories`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '分类名称',
  `slug` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '分类标识',
  `sort` int NOT NULL DEFAULT 0 COMMENT '排序值',
  `is_active` tinyint(1) NOT NULL DEFAULT 1 COMMENT '是否启用',
  `created_at` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_article_categories_name`(`name` ASC) USING BTREE,
  UNIQUE INDEX `uk_article_categories_slug`(`slug` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 7 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '健康中心文章分类' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of article_categories
-- ----------------------------
INSERT INTO `article_categories` VALUES (1, '疾病预防', 'disease-prevention', 1, 1, '2026-03-10 12:01:45', '2026-03-10 12:01:45');
INSERT INTO `article_categories` VALUES (2, '健康饮食', 'healthy-diet', 2, 1, '2026-03-10 12:01:45', '2026-03-10 12:01:45');
INSERT INTO `article_categories` VALUES (3, '运动健身', 'fitness-exercise', 3, 1, '2026-03-10 12:01:45', '2026-03-10 12:01:45');
INSERT INTO `article_categories` VALUES (4, '心理健康', 'mental-health', 4, 1, '2026-03-10 12:01:45', '2026-03-10 12:01:45');
INSERT INTO `article_categories` VALUES (5, '母婴护理', 'maternal-care', 5, 1, '2026-03-10 12:01:45', '2026-03-10 12:01:45');
INSERT INTO `article_categories` VALUES (6, '疾病查询', 'disease-query', 6, 1, '2026-03-10 21:53:31', '2026-03-10 21:53:31');

-- ----------------------------
-- Table structure for article_collect
-- ----------------------------
DROP TABLE IF EXISTS `article_collect`;
CREATE TABLE `article_collect`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键',
  `user_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '收藏用户ID',
  `article_id` int NOT NULL COMMENT '被收藏的文章ID',
  `created_at` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '收藏时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_user_article_collect`(`user_id` ASC, `article_id` ASC) USING BTREE,
  INDEX `idx_collect_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_collect_article_id`(`article_id` ASC) USING BTREE,
  INDEX `idx_collect_created_at`(`created_at` ASC) USING BTREE,
  CONSTRAINT `article_collect_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `article_collect_ibfk_2` FOREIGN KEY (`article_id`) REFERENCES `articles` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB AUTO_INCREMENT = 3 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '文章收藏表，记录用户对文章的收藏关系' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of article_collect
-- ----------------------------
INSERT INTO `article_collect` VALUES (1, '8d112df6-b2fc-437d-94d3-7500dc553f34', 136, '2026-03-10 21:35:52');
INSERT INTO `article_collect` VALUES (2, '8d112df6-b2fc-437d-94d3-7500dc553f34', 137, '2026-03-11 10:35:59');

-- ----------------------------
-- Table structure for article_like
-- ----------------------------
DROP TABLE IF EXISTS `article_like`;
CREATE TABLE `article_like`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键',
  `user_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '点赞用户ID',
  `article_id` int NOT NULL COMMENT '被点赞的文章ID',
  `created_at` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '点赞时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_user_article`(`user_id` ASC, `article_id` ASC) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE COMMENT '按用户ID查询点赞记录',
  INDEX `idx_article_id`(`article_id` ASC) USING BTREE COMMENT '按文章ID查询点赞记录',
  INDEX `idx_created_at`(`created_at` ASC) USING BTREE COMMENT '按时间查询点赞记录',
  CONSTRAINT `article_like_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `article_like_ibfk_2` FOREIGN KEY (`article_id`) REFERENCES `articles` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB AUTO_INCREMENT = 17 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '文章点赞表，记录用户对文章的点赞关系' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of article_like
-- ----------------------------
INSERT INTO `article_like` VALUES (5, '8d112df6-b2fc-437d-94d3-7500dc553f34', 2, '2025-12-15 13:07:43');
INSERT INTO `article_like` VALUES (11, '8d112df6-b2fc-437d-94d3-7500dc553f34', 1, '2025-12-15 13:35:00');
INSERT INTO `article_like` VALUES (12, '8d112df6-b2fc-437d-94d3-7500dc553f34', 4, '2025-12-15 13:35:26');
INSERT INTO `article_like` VALUES (13, '382c687a-2cc9-446a-a66a-66137152b8df', 1, '2025-12-15 14:12:27');
INSERT INTO `article_like` VALUES (14, '8d112df6-b2fc-437d-94d3-7500dc553f34', 5, '2026-02-26 21:52:23');
INSERT INTO `article_like` VALUES (15, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', 166, '2026-03-11 10:19:53');
INSERT INTO `article_like` VALUES (16, '8d112df6-b2fc-437d-94d3-7500dc553f34', 137, '2026-03-11 10:36:00');

-- ----------------------------
-- Table structure for articles
-- ----------------------------
DROP TABLE IF EXISTS `articles`;
CREATE TABLE `articles`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '文章id',
  `user_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '哪个用户发表的文章',
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '标题',
  `keyword` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '关键字',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '内容',
  `type_id` int NULL DEFAULT NULL COMMENT '文章类型id',
  `view_count` int NULL DEFAULT 0 COMMENT '浏览量',
  `like_count` int NULL DEFAULT 0 COMMENT '点赞数',
  `commont_count` int NULL DEFAULT 0 COMMENT '评论数',
  `created_at` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  `is_visible` tinyint(1) NULL DEFAULT 1 COMMENT '文章是否可见：1-显示，0-隐藏',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_keyword`(`keyword` ASC) USING BTREE,
  INDEX `idx_title`(`title` ASC) USING BTREE,
  INDEX `idx_articles_type_id`(`type_id` ASC) USING BTREE,
  INDEX `idx_articles_is_visible`(`is_visible` ASC) USING BTREE,
  CONSTRAINT `articles_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB AUTO_INCREMENT = 168 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '文章表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of articles
-- ----------------------------
INSERT INTO `articles` VALUES (1, '8d112df6-b2fc-437d-94d3-7500dc553f34', '每天喝8杯水真的科学吗？揭秘正确的饮水方式', '饮水,健康,养生,补水', '很多人都听说过\"每天要喝8杯水\"的说法，但这个标准真的适合所有人吗？实际上，每个人的饮水需求因体重、活动量、气候等因素而异。一般建议成年人每天摄入1500-2000毫升水分，但这包括食物中的水分。正确的饮水方式是少量多次，不要等到口渴才喝水。早晨起床后喝一杯温水可以帮助唤醒身体，促进新陈代谢。运动前后要适当补充水分，但避免一次性大量饮水。老年人和儿童更需要注意定时饮水，因为他们的口渴感知能力相对较弱。', NULL, 40, 1, 0, '2025-12-08 15:25:38', '2026-01-23 22:03:05', 1);
INSERT INTO `articles` VALUES (2, '8d112df6-b2fc-437d-94d3-7500dc553f34', '睡眠质量差？这5个习惯帮你告别失眠', '睡眠,失眠,作息,健康生活', '现代人失眠问题越来越普遍，长期睡眠不足会影响免疫力、记忆力，甚至增加慢性病风险。想要改善睡眠质量，首先要建立规律的作息时间，每天固定时间上床和起床。其次，睡前一小时远离电子设备，蓝光会抑制褪黑素分泌。第三，卧室保持安静、黑暗、凉爽的环境。第四，避免睡前摄入咖啡因和酒精，虽然酒精可能让你更快入睡，但会影响深度睡眠。最后，睡前可以进行放松活动，如泡脚、阅读或冥想，帮助身心从紧张状态过渡到放松状态。', NULL, 10, 1, 0, '2025-12-08 15:25:38', '2026-01-22 11:03:08', 1);
INSERT INTO `articles` VALUES (3, '8d112df6-b2fc-437d-94d3-7500dc553f34', '久坐危害堪比吸烟！办公族必学的5分钟拉伸操', '久坐,拉伸,办公室健康,运动', '研究表明，久坐的危害堪比吸烟，每天坐超过8小时的人，患心血管疾病的风险显著增加。办公族可以每隔一小时起身活动5分钟。这里推荐几个简单的拉伸动作：颈部环绕，缓慢转动头部画圈；肩部耸肩，上提保持5秒后放松；手腕旋转，预防鼠标手；站立体前屈，拉伸腿部后侧；扩胸运动，改善含胸驼背。这些动作简单易行，不需要特殊场地，坚持做可以有效缓解肌肉紧张，促进血液循环，提高工作效率。', NULL, 6, 0, 0, '2025-12-08 15:25:38', '2026-01-25 13:52:57', 1);
INSERT INTO `articles` VALUES (4, '8d112df6-b2fc-437d-94d3-7500dc553f34', '早餐怎么吃最健康？营养师推荐的黄金搭配', '早餐,营养,饮食健康,膳食搭配', '早餐是一天中最重要的一餐，但很多人要么不吃，要么随便应付。一份健康的早餐应该包含四类食物：优质蛋白质（鸡蛋、牛奶、豆浆）、全谷物（燕麦、全麦面包）、新鲜蔬果和适量健康脂肪。推荐搭配一：燕麦粥+水煮蛋+半个苹果；搭配二：全麦三明治+无糖豆浆+小番茄；搭配三：小米粥+蒸蛋+凉拌黄瓜。早餐时间最好在起床后一小时内，给身体补充经过一夜消耗的能量。避免空腹喝冷饮或吃过于油腻的食物。', NULL, 2, 1, 0, '2025-12-08 15:25:38', '2025-12-15 13:35:26', 1);
INSERT INTO `articles` VALUES (5, '8d112df6-b2fc-437d-94d3-7500dc553f34', '压力大焦虑怎么办？心理专家教你3个减压技巧', '减压,焦虑,心理健康,情绪管理', '适度的压力可以提升效率，但长期高压会损害身心健康。这里分享三个科学有效的减压方法。第一，腹式呼吸法：找一个安静的地方，一手放在胸口，一手放在腹部，用鼻子深吸气让腹部鼓起，再缓慢呼出，每次练习5-10分钟。第二，正念冥想：专注于当下，观察自己的呼吸和身体感受，不评判任何想法，每天10分钟即可见效。第三，书写疗法：把困扰你的事情写下来，分析哪些可控、哪些不可控，专注于可控的部分。记住，适时寻求专业帮助也是一种勇气。', NULL, 1, 1, 0, '2025-12-08 15:25:38', '2026-02-26 21:52:23', 1);
INSERT INTO `articles` VALUES (6, '8d112df6-b2fc-437d-94d3-7500dc553f34', '维生素要不要补？医生告诉你真相', '维生素,营养补充,膳食,健康知识', '市面上的维生素保健品琳琅满目，但真的每个人都需要额外补充吗？对于饮食均衡的健康成年人，通常不需要额外补充维生素。但某些人群确实需要：孕妇需要补充叶酸和铁；老年人可能需要补充维生素D和B12；素食者需要关注B12摄入；长期节食者可能缺乏多种营养素。补充维生素的原则是\"缺什么补什么\"，最好先做血液检查明确缺乏情况。过量补充脂溶性维生素（A、D、E、K）可能产生毒性。食补优于药补，多吃新鲜蔬果才是王道。', NULL, 1, 0, 0, '2025-12-08 15:25:38', '2025-12-16 00:03:43', 1);
INSERT INTO `articles` VALUES (7, '8d112df6-b2fc-437d-94d3-7500dc553f34', '走路也能减肥？正确的走路姿势让燃脂效果翻倍', '走路,减肥,有氧运动,燃脂', '走路是最简单、最安全的运动方式，但想要达到减肥效果，需要掌握正确方法。首先是速度，快走的心率应该达到最大心率的60%-70%，简单判断就是走路时能说话但不能唱歌。其次是姿势，抬头挺胸、收紧腹部、手臂自然摆动、脚跟先着地再过渡到脚尖。每次走路时间建议30分钟以上，因为前20分钟主要消耗糖原，之后才开始大量燃烧脂肪。每周至少150分钟的中等强度快走，配合合理饮食，一个月减2-4斤是健康可持续的。', NULL, 1, 0, 0, '2025-12-08 15:25:38', '2025-12-15 13:35:28', 1);
INSERT INTO `articles` VALUES (8, '8d112df6-b2fc-437d-94d3-7500dc553f34', '手机看多了眼睛干涩？护眼指南请收好', '护眼,眼睛健康,电子屏幕,干眼症', '长时间盯着电子屏幕，眨眼次数会从每分钟15-20次降低到5次左右，导致泪液蒸发加快，引发眼睛干涩、疲劳甚至干眼症。护眼第一招：遵循20-20-20法则，每看屏幕20分钟，看20英尺（约6米）外的物体20秒。第二招：调整屏幕亮度与环境光线匹配，避免在黑暗中看手机。第三招：有意识地多眨眼，或使用人工泪液缓解干涩。第四招：保持屏幕与眼睛距离40-75厘米，屏幕略低于视线水平。每年进行一次眼科检查，及早发现问题。', NULL, 0, 0, 0, '2025-12-08 15:25:38', '2025-12-08 15:25:38', 1);
INSERT INTO `articles` VALUES (9, '8d112df6-b2fc-437d-94d3-7500dc553f34', '高血压患者饮食指南：这些食物要少吃', '高血压,低盐饮食,心血管健康,慢性病', '高血压被称为\"沉默的杀手\"，长期控制不好会损害心脑肾等重要器官。饮食控制是高血压管理的重要一环。首先要限盐，每日钠摄入不超过2000毫克（约5克盐），注意隐形盐来源如酱油、腌菜、加工食品。其次要限制高脂肪食物，减少饱和脂肪摄入。建议多吃的食物包括：富含钾的香蕉、土豆、菠菜；富含镁的坚果、全谷物；富含纤维的蔬菜水果。DASH饮食（阻止高血压膳食）被证明能有效降低血压，核心是多蔬果、低脂乳制品、全谷物、少红肉和糖。', NULL, 0, 0, 0, '2025-12-08 15:25:38', '2025-12-08 15:25:38', 1);
INSERT INTO `articles` VALUES (10, '8d112df6-b2fc-437d-94d3-7500dc553f34', '免疫力下降的信号，你中了几个？', '免疫力,抵抗力,健康养生,身体信号', '免疫系统是人体的防御系统，免疫力下降会让我们更容易生病。以下是免疫力下降的常见信号：经常感冒且恢复缓慢、伤口愈合比别人慢、容易疲劳精神不振、肠胃经常不适、皮肤问题频发。想要提升免疫力，需要从多方面入手：保证7-8小时优质睡眠；坚持适度运动，每周150分钟中等强度有氧运动；均衡饮食，摄入足够的蛋白质和维生素；学会减压，长期压力会抑制免疫功能；戒烟限酒；保持社交，研究发现孤独会降低免疫力。健康的生活方式是最好的免疫增强剂。', NULL, 0, 0, 0, '2025-12-08 15:25:38', '2025-12-08 15:25:38', 1);
INSERT INTO `articles` VALUES (11, '8d112df6-b2fc-437d-94d3-7500dc553f34', '如何保持每天运动习惯', '运动,健康习惯', '每天坚持30分钟运动，可以帮助提高心肺功能和代谢率。', 0, 0, 0, 0, '2024-10-01 08:00:00', '2024-10-01 08:00:00', 1);
INSERT INTO `articles` VALUES (12, '8d112df6-b2fc-437d-94d3-7500dc553f34', '素食者的营养搭配建议', '素食,营养,健康饮食', '合理搭配豆类、坚果和全谷物，确保蛋白质与微量元素摄入。', 0, 0, 0, 0, '2024-10-02 09:15:00', '2024-10-02 09:15:00', 1);
INSERT INTO `articles` VALUES (13, '8d112df6-b2fc-437d-94d3-7500dc553f34', '睡眠质量对健康的影响', '睡眠,健康,作息', '每晚7-8小时高质量睡眠有助于身体修复与记忆巩固。', 0, 1, 0, 0, '2024-10-03 14:20:00', '2025-12-14 17:45:36', 1);
INSERT INTO `articles` VALUES (14, '8d112df6-b2fc-437d-94d3-7500dc553f34', '冥想缓解压力的科学依据', '冥想,减压,心理健康', '每天10分钟冥想可显著降低皮质醇水平，提升情绪稳定性。', 0, 0, 0, 0, '2024-10-04 11:10:00', '2024-10-04 11:10:00', 1);
INSERT INTO `articles` VALUES (15, '8d112df6-b2fc-437d-94d3-7500dc553f34', '如何正确补充维生素D', '维生素D,补钙,骨骼健康', '适度日晒与食物摄入相结合，避免维生素D缺乏。', 0, 0, 0, 0, '2024-10-05 16:30:00', '2024-10-05 16:30:00', 1);
INSERT INTO `articles` VALUES (16, '8d112df6-b2fc-437d-94d3-7500dc553f34', '办公室人群的肩颈保健', '办公室健康,肩颈,保健', '每小时起身活动5分钟，配合简单拉伸动作预防颈椎病。', 0, 0, 0, 0, '2024-10-06 10:00:00', '2024-10-06 10:00:00', 1);
INSERT INTO `articles` VALUES (17, '8d112df6-b2fc-437d-94d3-7500dc553f34', '喝水的正确时间与量', '饮水,健康,代谢', '每天至少1.5升水，分次饮用，避免一次性大量饮水。', 0, 0, 0, 0, '2024-10-07 13:45:00', '2024-10-07 13:45:00', 1);
INSERT INTO `articles` VALUES (18, '8d112df6-b2fc-437d-94d3-7500dc553f34', '家庭健身器械推荐', '健身,器械,家庭锻炼', '推荐哑铃、弹力带和瑜伽垫，适合居家锻炼全身肌群。', 0, 0, 0, 0, '2024-10-08 15:20:00', '2024-10-08 15:20:00', 1);
INSERT INTO `articles` VALUES (19, '8d112df6-b2fc-437d-94d3-7500dc553f34', '心血管健康的饮食原则', '心血管,饮食,健康', '低盐低脂高纤维，多吃鱼类与橄榄油。', 0, 0, 0, 0, '2024-10-09 09:30:00', '2024-10-09 09:30:00', 1);
INSERT INTO `articles` VALUES (20, '8d112df6-b2fc-437d-94d3-7500dc553f34', '如何应对季节性过敏', '过敏,免疫,健康防护', '保持室内清洁，适时佩戴口罩，避免过敏原接触。', 0, 0, 0, 0, '2024-10-10 12:00:00', '2024-10-10 12:00:00', 1);
INSERT INTO `articles` VALUES (21, '8d112df6-b2fc-437d-94d3-7500dc553f34', '儿童视力保护指南', '儿童健康,视力保护,眼保健', '控制电子产品使用时间，多进行户外活动。', 0, 0, 0, 0, '2024-10-11 14:50:00', '2024-10-11 14:50:00', 1);
INSERT INTO `articles` VALUES (22, '8d112df6-b2fc-437d-94d3-7500dc553f34', '瑜伽对身心健康的益处', '瑜伽,身心健康,柔韧性', '增强柔韧性、平衡感，同时缓解焦虑与压力。', 0, 0, 0, 0, '2024-10-12 17:00:00', '2024-10-12 17:00:00', 1);
INSERT INTO `articles` VALUES (23, '8d112df6-b2fc-437d-94d3-7500dc553f34', '如何科学减重不反弹', '减重,健康减肥,代谢', '合理控制热量摄入，结合有氧与力量训练。', 0, 0, 0, 0, '2024-10-13 08:45:00', '2024-10-13 08:45:00', 1);
INSERT INTO `articles` VALUES (24, '8d112df6-b2fc-437d-94d3-7500dc553f34', '老年人关节保养方法', '老年人健康,关节保养,运动', '适度低冲击运动如游泳、太极，补充钙质与胶原蛋白。', 0, 0, 0, 0, '2024-10-14 11:30:00', '2024-10-14 11:30:00', 1);
INSERT INTO `articles` VALUES (25, '8d112df6-b2fc-437d-94d3-7500dc553f34', '心理健康自测与调适', '心理健康,自测,情绪管理', '定期进行心理评估，学会正念与情绪表达。', 0, 0, 0, 0, '2024-10-15 13:15:00', '2024-10-15 13:15:00', 1);
INSERT INTO `articles` VALUES (26, '8d112df6-b2fc-437d-94d3-7500dc553f34', '早餐的重要性与搭配建议', '早餐,营养,健康生活', '早餐应包含蛋白质、碳水化合物与蔬果，避免高糖食品。', 0, 0, 0, 0, '2024-10-16 10:10:00', '2024-10-16 10:10:00', 1);
INSERT INTO `articles` VALUES (27, '8d112df6-b2fc-437d-94d3-7500dc553f34', '如何预防感冒与流感', '感冒预防,免疫力,健康防护', '勤洗手、保持通风、适度锻炼，接种流感疫苗。', 0, 0, 0, 0, '2024-10-17 14:00:00', '2024-10-17 14:00:00', 1);
INSERT INTO `articles` VALUES (28, '8d112df6-b2fc-437d-94d3-7500dc553f34', '工作压力大如何放松', '工作压力,放松,心理健康', '合理安排工作时间，学会深呼吸与短暂休息。', 0, 0, 0, 0, '2024-10-18 16:20:00', '2024-10-18 16:20:00', 1);
INSERT INTO `articles` VALUES (29, '8d112df6-b2fc-437d-94d3-7500dc553f34', '肠道健康与益生菌', '肠道健康,益生菌,消化', '多吃发酵食品，合理补充益生菌促进肠道菌群平衡。', 0, 0, 0, 0, '2024-10-19 09:50:00', '2024-10-19 09:50:00', 1);
INSERT INTO `articles` VALUES (30, '8d112df6-b2fc-437d-94d3-7500dc553f34', '户外运动的安全注意事项', '户外运动,安全,健康锻炼', '注意天气变化，携带必要防护装备，避免运动损伤。', 0, 0, 0, 0, '2024-10-20 12:40:00', '2024-10-20 12:40:00', 1);
INSERT INTO `articles` VALUES (31, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '为什么会太过肥胖？', '#肥胖', '吃太多了', 1, 4, 0, 0, '2026-02-28 22:13:29', '2026-03-01 16:29:13', 1);
INSERT INTO `articles` VALUES (32, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 疾病预防 第01篇：流感季个人防护清单', '分类测试,疾病预防,健康中心', '本文围绕[流感季个人防护清单]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 29, 9, 4, '2026-03-10 12:01:45', '2026-03-16 09:02:55', 1);
INSERT INTO `articles` VALUES (33, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 疾病预防 第02篇：家庭常备药箱整理要点', '分类测试,疾病预防,健康中心', '本文围绕[家庭常备药箱整理要点]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 28, 10, 5, '2026-03-09 12:01:45', '2026-03-10 14:47:36', 1);
INSERT INTO `articles` VALUES (34, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 疾病预防 第03篇：手足口高发期消毒流程', '分类测试,疾病预防,健康中心', '本文围绕[手足口高发期消毒流程]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 29, 11, 6, '2026-03-08 12:01:45', '2026-03-08 12:01:45', 1);
INSERT INTO `articles` VALUES (35, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 疾病预防 第04篇：诺如病毒居家隔离建议', '分类测试,疾病预防,健康中心', '本文围绕[诺如病毒居家隔离建议]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 31, 12, 7, '2026-03-07 12:01:45', '2026-03-07 12:01:45', 1);
INSERT INTO `articles` VALUES (36, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 疾病预防 第05篇：儿童疫苗接种时间提醒', '分类测试,疾病预防,健康中心', '本文围绕[儿童疫苗接种时间提醒]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 33, 13, 8, '2026-03-06 12:01:45', '2026-03-06 12:01:45', 1);
INSERT INTO `articles` VALUES (37, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 疾病预防 第06篇：高血压日常监测方法', '分类测试,疾病预防,健康中心', '本文围绕[高血压日常监测方法]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 35, 14, 9, '2026-03-05 12:01:45', '2026-03-05 12:01:45', 1);
INSERT INTO `articles` VALUES (38, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 疾病预防 第07篇：糖尿病足早期预警信号', '分类测试,疾病预防,健康中心', '本文围绕[糖尿病足早期预警信号]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 37, 15, 10, '2026-03-04 12:01:45', '2026-03-04 12:01:45', 1);
INSERT INTO `articles` VALUES (39, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 疾病预防 第08篇：肠胃炎饮食恢复步骤', '分类测试,疾病预防,健康中心', '本文围绕[肠胃炎饮食恢复步骤]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 39, 16, 11, '2026-03-03 12:01:45', '2026-03-03 12:01:45', 1);
INSERT INTO `articles` VALUES (40, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 疾病预防 第09篇：春季花粉过敏防护技巧', '分类测试,疾病预防,健康中心', '本文围绕[春季花粉过敏防护技巧]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 41, 17, 12, '2026-03-02 12:01:45', '2026-03-02 12:01:45', 1);
INSERT INTO `articles` VALUES (41, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 疾病预防 第10篇：久坐人群血栓预防动作', '分类测试,疾病预防,健康中心', '本文围绕[久坐人群血栓预防动作]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 43, 18, 13, '2026-03-01 12:01:45', '2026-03-01 12:01:45', 1);
INSERT INTO `articles` VALUES (42, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 疾病预防 第11篇：办公室空气净化建议', '分类测试,疾病预防,健康中心', '本文围绕[办公室空气净化建议]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 45, 19, 14, '2026-02-28 12:01:45', '2026-02-28 12:01:45', 1);
INSERT INTO `articles` VALUES (43, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 疾病预防 第12篇：雨季皮肤真菌感染预防', '分类测试,疾病预防,健康中心', '本文围绕[雨季皮肤真菌感染预防]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 47, 20, 15, '2026-02-27 12:01:45', '2026-02-27 12:01:45', 1);
INSERT INTO `articles` VALUES (44, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 疾病预防 第13篇：中老年跌倒风险排查', '分类测试,疾病预防,健康中心', '本文围绕[中老年跌倒风险排查]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 49, 21, 16, '2026-02-26 12:01:45', '2026-02-26 12:01:45', 1);
INSERT INTO `articles` VALUES (45, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 疾病预防 第14篇：冬季呼吸道保暖方案', '分类测试,疾病预防,健康中心', '本文围绕[冬季呼吸道保暖方案]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 51, 22, 17, '2026-02-25 12:01:45', '2026-02-25 12:01:45', 1);
INSERT INTO `articles` VALUES (46, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 疾病预防 第15篇：慢性鼻炎居家护理细节', '分类测试,疾病预防,健康中心', '本文围绕[慢性鼻炎居家护理细节]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 53, 23, 0, '2026-02-24 12:01:45', '2026-02-24 12:01:45', 1);
INSERT INTO `articles` VALUES (47, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 疾病预防 第16篇：家庭急救包每月检查法', '分类测试,疾病预防,健康中心', '本文围绕[家庭急救包每月检查法]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 55, 24, 1, '2026-02-23 12:01:45', '2026-02-23 12:01:45', 1);
INSERT INTO `articles` VALUES (48, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 疾病预防 第17篇：公共场所接触后清洁规范', '分类测试,疾病预防,健康中心', '本文围绕[公共场所接触后清洁规范]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 57, 25, 2, '2026-02-22 12:01:45', '2026-02-22 12:01:45', 1);
INSERT INTO `articles` VALUES (49, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 疾病预防 第18篇：高温中暑早期识别方法', '分类测试,疾病预防,健康中心', '本文围绕[高温中暑早期识别方法]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 59, 26, 3, '2026-02-21 12:01:45', '2026-02-21 12:01:45', 1);
INSERT INTO `articles` VALUES (50, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 疾病预防 第19篇：旅行途中传染病规避策略', '分类测试,疾病预防,健康中心', '本文围绕[旅行途中传染病规避策略]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 61, 27, 4, '2026-02-20 12:01:45', '2026-02-20 12:01:45', 1);
INSERT INTO `articles` VALUES (51, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 疾病预防 第20篇：夜班人群免疫力维护要点', '分类测试,疾病预防,健康中心', '本文围绕[夜班人群免疫力维护要点]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 1, 63, 28, 5, '2026-02-19 12:01:45', '2026-02-19 12:01:45', 1);
INSERT INTO `articles` VALUES (52, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 健康饮食 第01篇：一周高纤早餐搭配', '分类测试,健康饮食,健康中心', '本文围绕[一周高纤早餐搭配]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 38, 16, 7, '2026-02-18 12:01:45', '2026-02-18 12:01:45', 1);
INSERT INTO `articles` VALUES (53, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 健康饮食 第02篇：控糖人群晚餐替换方案', '分类测试,健康饮食,健康中心', '本文围绕[控糖人群晚餐替换方案]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 40, 17, 8, '2026-02-17 12:01:45', '2026-02-17 12:01:45', 1);
INSERT INTO `articles` VALUES (54, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 健康饮食 第03篇：减脂期优质蛋白选择', '分类测试,健康饮食,健康中心', '本文围绕[减脂期优质蛋白选择]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 42, 18, 9, '2026-02-16 12:01:45', '2026-02-16 12:01:45', 1);
INSERT INTO `articles` VALUES (55, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 健康饮食 第04篇：外卖场景低油低盐技巧', '分类测试,健康饮食,健康中心', '本文围绕[外卖场景低油低盐技巧]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 44, 19, 10, '2026-02-15 12:01:45', '2026-02-15 12:01:45', 1);
INSERT INTO `articles` VALUES (56, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 健康饮食 第05篇：儿童挑食营养补齐办法', '分类测试,健康饮食,健康中心', '本文围绕[儿童挑食营养补齐办法]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 46, 20, 11, '2026-02-14 12:01:45', '2026-02-14 12:01:45', 1);
INSERT INTO `articles` VALUES (57, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 健康饮食 第06篇：地中海饮食入门组合', '分类测试,健康饮食,健康中心', '本文围绕[地中海饮食入门组合]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 48, 21, 12, '2026-02-13 12:01:45', '2026-02-13 12:01:45', 1);
INSERT INTO `articles` VALUES (58, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 健康饮食 第07篇：孕期补铁食谱建议', '分类测试,健康饮食,健康中心', '本文围绕[孕期补铁食谱建议]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 50, 22, 13, '2026-02-12 12:01:45', '2026-02-12 12:01:45', 1);
INSERT INTO `articles` VALUES (59, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 健康饮食 第08篇：高尿酸人群饮食红线', '分类测试,健康饮食,健康中心', '本文围绕[高尿酸人群饮食红线]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 52, 23, 14, '2026-02-11 12:01:45', '2026-02-11 12:01:45', 1);
INSERT INTO `articles` VALUES (60, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 健康饮食 第09篇：办公室下午茶健康替代', '分类测试,健康饮食,健康中心', '本文围绕[办公室下午茶健康替代]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 54, 24, 15, '2026-02-10 12:01:45', '2026-02-10 12:01:45', 1);
INSERT INTO `articles` VALUES (61, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 健康饮食 第10篇：健身后恢复餐结构模板', '分类测试,健康饮食,健康中心', '本文围绕[健身后恢复餐结构模板]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 56, 25, 16, '2026-02-09 12:01:45', '2026-02-09 12:01:45', 1);
INSERT INTO `articles` VALUES (62, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 健康饮食 第11篇：中老年补钙饮食清单', '分类测试,健康饮食,健康中心', '本文围绕[中老年补钙饮食清单]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 58, 26, 17, '2026-02-08 12:01:45', '2026-02-08 12:01:45', 1);
INSERT INTO `articles` VALUES (63, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 健康饮食 第12篇：冬季暖胃低脂汤品', '分类测试,健康饮食,健康中心', '本文围绕[冬季暖胃低脂汤品]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 60, 27, 0, '2026-02-07 12:01:45', '2026-02-07 12:01:45', 1);
INSERT INTO `articles` VALUES (64, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 健康饮食 第13篇：低GI主食轮换表', '分类测试,健康饮食,健康中心', '本文围绕[低GI主食轮换表]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 62, 28, 1, '2026-02-06 12:01:45', '2026-02-06 12:01:45', 1);
INSERT INTO `articles` VALUES (65, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 健康饮食 第14篇：夜宵选择不发胖策略', '分类测试,健康饮食,健康中心', '本文围绕[夜宵选择不发胖策略]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 64, 29, 2, '2026-02-05 12:01:45', '2026-02-05 12:01:45', 1);
INSERT INTO `articles` VALUES (66, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 健康饮食 第15篇：饮水计划科学分配', '分类测试,健康饮食,健康中心', '本文围绕[饮水计划科学分配]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 66, 30, 3, '2026-02-04 12:01:45', '2026-02-04 12:01:45', 1);
INSERT INTO `articles` VALUES (67, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 健康饮食 第16篇：肠道友好发酵食物选择', '分类测试,健康饮食,健康中心', '本文围绕[肠道友好发酵食物选择]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 68, 31, 4, '2026-02-03 12:01:45', '2026-02-03 12:01:45', 1);
INSERT INTO `articles` VALUES (68, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 健康饮食 第17篇：高血脂人群烹饪方式', '分类测试,健康饮食,健康中心', '本文围绕[高血脂人群烹饪方式]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 70, 32, 5, '2026-02-02 12:01:45', '2026-02-02 12:01:45', 1);
INSERT INTO `articles` VALUES (69, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 健康饮食 第18篇：家庭控盐实操细节', '分类测试,健康饮食,健康中心', '本文围绕[家庭控盐实操细节]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 72, 33, 6, '2026-02-01 12:01:45', '2026-02-01 12:01:45', 1);
INSERT INTO `articles` VALUES (70, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 健康饮食 第19篇：减重平台期饮食微调', '分类测试,健康饮食,健康中心', '本文围绕[减重平台期饮食微调]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 74, 34, 7, '2026-01-31 12:01:45', '2026-01-31 12:01:45', 1);
INSERT INTO `articles` VALUES (71, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 健康饮食 第20篇：周末备餐效率方案', '分类测试,健康饮食,健康中心', '本文围绕[周末备餐效率方案]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 2, 76, 35, 8, '2026-01-30 12:01:45', '2026-01-30 12:01:45', 1);
INSERT INTO `articles` VALUES (72, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 运动健身 第01篇：新手入门快走计划', '分类测试,运动健身,健康中心', '本文围绕[新手入门快走计划]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 51, 23, 10, '2026-01-29 12:01:45', '2026-01-29 12:01:45', 1);
INSERT INTO `articles` VALUES (73, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 运动健身 第02篇：居家核心训练10分钟', '分类测试,运动健身,健康中心', '本文围绕[居家核心训练10分钟]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 53, 24, 11, '2026-01-28 12:01:45', '2026-01-28 12:01:45', 1);
INSERT INTO `articles` VALUES (74, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 运动健身 第03篇：弹力带全身激活训练', '分类测试,运动健身,健康中心', '本文围绕[弹力带全身激活训练]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 55, 25, 12, '2026-01-27 12:01:45', '2026-01-27 12:01:45', 1);
INSERT INTO `articles` VALUES (75, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 运动健身 第04篇：久坐办公肩颈拉伸流程', '分类测试,运动健身,健康中心', '本文围绕[久坐办公肩颈拉伸流程]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 57, 26, 13, '2026-01-26 12:01:45', '2026-01-26 12:01:45', 1);
INSERT INTO `articles` VALUES (76, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 运动健身 第05篇：跑步前动态热身模板', '分类测试,运动健身,健康中心', '本文围绕[跑步前动态热身模板]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 59, 27, 14, '2026-01-25 12:01:45', '2026-01-25 12:01:45', 1);
INSERT INTO `articles` VALUES (77, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 运动健身 第06篇：跑步后放松拉伸步骤', '分类测试,运动健身,健康中心', '本文围绕[跑步后放松拉伸步骤]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 61, 28, 15, '2026-01-24 12:01:45', '2026-01-24 12:01:45', 1);
INSERT INTO `articles` VALUES (78, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 运动健身 第07篇：膝关节友好下肢训练', '分类测试,运动健身,健康中心', '本文围绕[膝关节友好下肢训练]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 63, 29, 16, '2026-01-23 12:01:45', '2026-01-23 12:01:45', 1);
INSERT INTO `articles` VALUES (79, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 运动健身 第08篇：女性力量训练基础动作', '分类测试,运动健身,健康中心', '本文围绕[女性力量训练基础动作]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 65, 30, 17, '2026-01-22 12:01:45', '2026-01-22 12:01:45', 1);
INSERT INTO `articles` VALUES (80, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 运动健身 第09篇：男性增肌饮食与训练配比', '分类测试,运动健身,健康中心', '本文围绕[男性增肌饮食与训练配比]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 67, 31, 0, '2026-01-21 12:01:45', '2026-01-21 12:01:45', 1);
INSERT INTO `articles` VALUES (81, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 运动健身 第10篇：高效燃脂间歇训练法', '分类测试,运动健身,健康中心', '本文围绕[高效燃脂间歇训练法]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 69, 32, 1, '2026-01-20 12:01:45', '2026-01-20 12:01:45', 1);
INSERT INTO `articles` VALUES (82, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 运动健身 第11篇：晨练与夜练如何选择', '分类测试,运动健身,健康中心', '本文围绕[晨练与夜练如何选择]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 71, 33, 2, '2026-01-19 12:01:45', '2026-01-19 12:01:45', 1);
INSERT INTO `articles` VALUES (83, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 运动健身 第12篇：体态矫正背部强化动作', '分类测试,运动健身,健康中心', '本文围绕[体态矫正背部强化动作]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 73, 34, 3, '2026-01-18 12:01:45', '2026-01-18 12:01:45', 1);
INSERT INTO `articles` VALUES (84, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 运动健身 第13篇：家庭无器械心肺训练', '分类测试,运动健身,健康中心', '本文围绕[家庭无器械心肺训练]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 75, 35, 4, '2026-01-17 12:01:45', '2026-01-17 12:01:45', 1);
INSERT INTO `articles` VALUES (85, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 运动健身 第14篇：亲子互动运动安排', '分类测试,运动健身,健康中心', '本文围绕[亲子互动运动安排]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 77, 36, 5, '2026-01-16 12:01:45', '2026-01-16 12:01:45', 1);
INSERT INTO `articles` VALUES (86, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 运动健身 第15篇：老年人安全平衡训练', '分类测试,运动健身,健康中心', '本文围绕[老年人安全平衡训练]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 79, 1, 6, '2026-01-15 12:01:45', '2026-01-15 12:01:45', 1);
INSERT INTO `articles` VALUES (87, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 运动健身 第16篇：体脂监测与训练调整', '分类测试,运动健身,健康中心', '本文围绕[体脂监测与训练调整]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 81, 2, 7, '2026-01-14 12:01:45', '2026-01-14 12:01:45', 1);
INSERT INTO `articles` VALUES (88, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 运动健身 第17篇：运动后睡眠优化建议', '分类测试,运动健身,健康中心', '本文围绕[运动后睡眠优化建议]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 83, 3, 8, '2026-01-13 12:01:45', '2026-01-13 12:01:45', 1);
INSERT INTO `articles` VALUES (89, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 运动健身 第18篇：周训练周期排班范例', '分类测试,运动健身,健康中心', '本文围绕[周训练周期排班范例]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 85, 4, 9, '2026-01-12 12:01:45', '2026-01-12 12:01:45', 1);
INSERT INTO `articles` VALUES (90, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 运动健身 第19篇：运动损伤早期处置方法', '分类测试,运动健身,健康中心', '本文围绕[运动损伤早期处置方法]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 87, 5, 10, '2026-01-11 12:01:45', '2026-01-11 12:01:45', 1);
INSERT INTO `articles` VALUES (91, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 运动健身 第20篇：雨天室内替代训练清单', '分类测试,运动健身,健康中心', '本文围绕[雨天室内替代训练清单]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 3, 89, 6, 11, '2026-01-10 12:01:45', '2026-01-10 12:01:45', 1);
INSERT INTO `articles` VALUES (92, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 心理健康 第01篇：焦虑情绪3分钟缓解法', '分类测试,心理健康,健康中心', '本文围绕[焦虑情绪3分钟缓解法]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 64, 30, 13, '2026-01-09 12:01:45', '2026-01-09 12:01:45', 1);
INSERT INTO `articles` VALUES (93, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 心理健康 第02篇：失眠前放松呼吸训练', '分类测试,心理健康,健康中心', '本文围绕[失眠前放松呼吸训练]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 66, 31, 14, '2026-01-08 12:01:45', '2026-01-08 12:01:45', 1);
INSERT INTO `articles` VALUES (94, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 心理健康 第03篇：长期压力自我评估清单', '分类测试,心理健康,健康中心', '本文围绕[长期压力自我评估清单]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 68, 32, 15, '2026-01-07 12:01:45', '2026-01-07 12:01:45', 1);
INSERT INTO `articles` VALUES (95, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 心理健康 第04篇：情绪低落日记记录模板', '分类测试,心理健康,健康中心', '本文围绕[情绪低落日记记录模板]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 70, 33, 16, '2026-01-06 12:01:45', '2026-01-06 12:01:45', 1);
INSERT INTO `articles` VALUES (96, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 心理健康 第05篇：职场倦怠恢复节奏建议', '分类测试,心理健康,健康中心', '本文围绕[职场倦怠恢复节奏建议]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 72, 34, 17, '2026-01-05 12:01:45', '2026-01-05 12:01:45', 1);
INSERT INTO `articles` VALUES (97, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 心理健康 第06篇：社交恐惧渐进练习方法', '分类测试,心理健康,健康中心', '本文围绕[社交恐惧渐进练习方法]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 74, 35, 0, '2026-01-04 12:01:45', '2026-01-04 12:01:45', 1);
INSERT INTO `articles` VALUES (98, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 心理健康 第07篇：考试压力心理调节步骤', '分类测试,心理健康,健康中心', '本文围绕[考试压力心理调节步骤]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 76, 36, 1, '2026-01-03 12:01:45', '2026-01-03 12:01:45', 1);
INSERT INTO `articles` VALUES (99, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 心理健康 第08篇：亲密关系沟通降冲突技巧', '分类测试,心理健康,健康中心', '本文围绕[亲密关系沟通降冲突技巧]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 78, 1, 2, '2026-01-02 12:01:45', '2026-01-02 12:01:45', 1);
INSERT INTO `articles` VALUES (100, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 心理健康 第09篇：高敏感人群情绪边界建立', '分类测试,心理健康,健康中心', '本文围绕[高敏感人群情绪边界建立]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 80, 2, 3, '2026-01-01 12:01:45', '2026-01-01 12:01:45', 1);
INSERT INTO `articles` VALUES (101, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 心理健康 第10篇：拖延行为拆解与行动法', '分类测试,心理健康,健康中心', '本文围绕[拖延行为拆解与行动法]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 82, 3, 4, '2025-12-31 12:01:45', '2025-12-31 12:01:45', 1);
INSERT INTO `articles` VALUES (102, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 心理健康 第11篇：正念练习入门流程', '分类测试,心理健康,健康中心', '本文围绕[正念练习入门流程]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 84, 4, 5, '2025-12-30 12:01:45', '2025-12-30 12:01:45', 1);
INSERT INTO `articles` VALUES (103, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 心理健康 第12篇：愤怒情绪快速降温技巧', '分类测试,心理健康,健康中心', '本文围绕[愤怒情绪快速降温技巧]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 86, 5, 6, '2025-12-29 12:01:45', '2025-12-29 12:01:45', 1);
INSERT INTO `articles` VALUES (104, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 心理健康 第13篇：悲伤期自我照护建议', '分类测试,心理健康,健康中心', '本文围绕[悲伤期自我照护建议]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 88, 6, 7, '2025-12-28 12:01:45', '2025-12-28 12:01:45', 1);
INSERT INTO `articles` VALUES (105, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 心理健康 第14篇：儿童情绪表达引导方式', '分类测试,心理健康,健康中心', '本文围绕[儿童情绪表达引导方式]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 90, 7, 8, '2025-12-27 12:01:45', '2025-12-27 12:01:45', 1);
INSERT INTO `articles` VALUES (106, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 心理健康 第15篇：青少年手机依赖干预点', '分类测试,心理健康,健康中心', '本文围绕[青少年手机依赖干预点]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 92, 8, 9, '2025-12-26 12:01:45', '2025-12-26 12:01:45', 1);
INSERT INTO `articles` VALUES (107, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 心理健康 第16篇：产后情绪波动识别信号', '分类测试,心理健康,健康中心', '本文围绕[产后情绪波动识别信号]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 94, 9, 10, '2025-12-25 12:01:45', '2025-12-25 12:01:45', 1);
INSERT INTO `articles` VALUES (108, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 心理健康 第17篇：独居人群心理支持资源', '分类测试,心理健康,健康中心', '本文围绕[独居人群心理支持资源]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 96, 10, 11, '2025-12-24 12:01:45', '2025-12-24 12:01:45', 1);
INSERT INTO `articles` VALUES (109, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 心理健康 第18篇：睡前认知卸载练习', '分类测试,心理健康,健康中心', '本文围绕[睡前认知卸载练习]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 98, 11, 12, '2025-12-23 12:01:45', '2025-12-23 12:01:45', 1);
INSERT INTO `articles` VALUES (110, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 心理健康 第19篇：自我否定思维重建方法', '分类测试,心理健康,健康中心', '本文围绕[自我否定思维重建方法]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 100, 12, 13, '2025-12-22 12:01:45', '2025-12-22 12:01:45', 1);
INSERT INTO `articles` VALUES (111, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 心理健康 第20篇：建立稳定作息抗压策略', '分类测试,心理健康,健康中心', '本文围绕[建立稳定作息抗压策略]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 4, 102, 13, 14, '2025-12-21 12:01:45', '2025-12-21 12:01:45', 1);
INSERT INTO `articles` VALUES (112, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 母婴护理 第01篇：孕早期营养补充重点', '分类测试,母婴护理,健康中心', '本文围绕[孕早期营养补充重点]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 77, 1, 16, '2025-12-20 12:01:45', '2025-12-20 12:01:45', 1);
INSERT INTO `articles` VALUES (113, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 母婴护理 第02篇：孕中期体重管理参考', '分类测试,母婴护理,健康中心', '本文围绕[孕中期体重管理参考]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 79, 2, 17, '2025-12-19 12:01:45', '2025-12-19 12:01:45', 1);
INSERT INTO `articles` VALUES (114, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 母婴护理 第03篇：孕晚期睡姿与腰背护理', '分类测试,母婴护理,健康中心', '本文围绕[孕晚期睡姿与腰背护理]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 81, 3, 0, '2025-12-18 12:01:45', '2025-12-18 12:01:45', 1);
INSERT INTO `articles` VALUES (115, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 母婴护理 第04篇：产后恶露观察要点', '分类测试,母婴护理,健康中心', '本文围绕[产后恶露观察要点]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 83, 4, 1, '2025-12-17 12:01:45', '2025-12-17 12:01:45', 1);
INSERT INTO `articles` VALUES (116, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 母婴护理 第05篇：哺乳期饮食与补水建议', '分类测试,母婴护理,健康中心', '本文围绕[哺乳期饮食与补水建议]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 85, 5, 2, '2025-12-16 12:01:45', '2025-12-16 12:01:45', 1);
INSERT INTO `articles` VALUES (117, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 母婴护理 第06篇：新生儿黄疸居家观察', '分类测试,母婴护理,健康中心', '本文围绕[新生儿黄疸居家观察]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 87, 6, 3, '2025-12-15 12:01:45', '2025-12-15 12:01:45', 1);
INSERT INTO `articles` VALUES (118, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 母婴护理 第07篇：婴儿夜醒安抚流程', '分类测试,母婴护理,健康中心', '本文围绕[婴儿夜醒安抚流程]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 89, 7, 4, '2025-12-14 12:01:45', '2025-12-14 12:01:45', 1);
INSERT INTO `articles` VALUES (119, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 母婴护理 第08篇：辅食添加月龄节奏表', '分类测试,母婴护理,健康中心', '本文围绕[辅食添加月龄节奏表]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 91, 8, 5, '2025-12-13 12:01:45', '2025-12-13 12:01:45', 1);
INSERT INTO `articles` VALUES (120, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 母婴护理 第09篇：宝宝发热家庭处理步骤', '分类测试,母婴护理,健康中心', '本文围绕[宝宝发热家庭处理步骤]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 93, 9, 6, '2025-12-12 12:01:45', '2025-12-12 12:01:45', 1);
INSERT INTO `articles` VALUES (121, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 母婴护理 第10篇：母乳喂养含接姿势纠正', '分类测试,母婴护理,健康中心', '本文围绕[母乳喂养含接姿势纠正]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 95, 10, 7, '2025-12-11 12:01:45', '2025-12-11 12:01:45', 1);
INSERT INTO `articles` VALUES (122, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 母婴护理 第11篇：奶粉冲调与储存规范', '分类测试,母婴护理,健康中心', '本文围绕[奶粉冲调与储存规范]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 97, 11, 8, '2025-12-10 12:01:45', '2025-12-10 12:01:45', 1);
INSERT INTO `articles` VALUES (123, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 母婴护理 第12篇：婴儿湿疹日常护理细节', '分类测试,母婴护理,健康中心', '本文围绕[婴儿湿疹日常护理细节]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 99, 12, 9, '2025-12-09 12:01:45', '2025-12-09 12:01:45', 1);
INSERT INTO `articles` VALUES (124, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 母婴护理 第13篇：产后盆底肌恢复训练', '分类测试,母婴护理,健康中心', '本文围绕[产后盆底肌恢复训练]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 101, 13, 10, '2025-12-08 12:01:45', '2025-12-08 12:01:45', 1);
INSERT INTO `articles` VALUES (125, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 母婴护理 第14篇：剖宫产切口护理提醒', '分类测试,母婴护理,健康中心', '本文围绕[剖宫产切口护理提醒]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 103, 14, 11, '2025-12-07 12:01:45', '2025-12-07 12:01:45', 1);
INSERT INTO `articles` VALUES (126, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 母婴护理 第15篇：新手爸妈疫苗接种备忘', '分类测试,母婴护理,健康中心', '本文围绕[新手爸妈疫苗接种备忘]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 105, 15, 12, '2025-12-06 12:01:45', '2025-12-06 12:01:45', 1);
INSERT INTO `articles` VALUES (127, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 母婴护理 第16篇：宝宝便秘饮食调整方法', '分类测试,母婴护理,健康中心', '本文围绕[宝宝便秘饮食调整方法]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 107, 16, 13, '2025-12-05 12:01:45', '2025-12-05 12:01:45', 1);
INSERT INTO `articles` VALUES (128, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 母婴护理 第17篇：亲子睡眠环境优化建议', '分类测试,母婴护理,健康中心', '本文围绕[亲子睡眠环境优化建议]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 109, 17, 14, '2025-12-04 12:01:45', '2025-12-04 12:01:45', 1);
INSERT INTO `articles` VALUES (129, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 母婴护理 第18篇：婴幼儿口腔清洁习惯', '分类测试,母婴护理,健康中心', '本文围绕[婴幼儿口腔清洁习惯]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 111, 18, 15, '2025-12-03 12:01:45', '2025-12-03 12:01:45', 1);
INSERT INTO `articles` VALUES (130, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 母婴护理 第19篇：母婴外出用品清单', '分类测试,母婴护理,健康中心', '本文围绕[母婴外出用品清单]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 113, 19, 16, '2025-12-02 12:01:45', '2025-12-02 12:01:45', 1);
INSERT INTO `articles` VALUES (131, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '[分类测试] 母婴护理 第20篇：断奶过渡期情绪安抚法', '分类测试,母婴护理,健康中心', '本文围绕[断奶过渡期情绪安抚法]提供可执行的健康建议，覆盖关键风险点、日常操作步骤和家庭场景注意事项，帮助读者快速落地。', 5, 115, 20, 17, '2025-12-01 12:01:45', '2025-12-01 12:01:45', 1);
INSERT INTO `articles` VALUES (132, '8d112df6-b2fc-437d-94d3-7500dc553f34', '感冒前期常见信号有哪些？鼻塞、咽痛要留意', '感冒,鼻塞,咽痛,前期征兆,疾病预防', '感冒早期常见表现包括鼻塞、喉咙干痒、轻微咽痛、打喷嚏、低热和乏力。很多人会以为只是受凉，但如果症状在1到2天内加重，就要警惕。预防感冒要注意勤洗手、室内通风、规律作息和充足饮水；人群密集场所建议佩戴口罩。', 1, 1, 0, 0, '2026-03-10 15:25:08', '2026-03-10 15:39:36', 1);
INSERT INTO `articles` VALUES (133, '8d112df6-b2fc-437d-94d3-7500dc553f34', '反复感冒怎么回事？先看早期征兆和预防习惯', '感冒,反复感冒,免疫力,前期征兆,疾病预防', '反复感冒的早期信号可能表现为喉咙发痒、轻微头痛、鼻涕增多或嗓子沙哑。若近期睡眠不足、压力过大或营养不均衡，更容易反复发作。建议规律作息、均衡饮食、适量运动，并避免熬夜和过度受凉。', 1, 1, 0, 0, '2026-03-10 15:25:08', '2026-03-10 15:30:58', 1);
INSERT INTO `articles` VALUES (134, '8d112df6-b2fc-437d-94d3-7500dc553f34', '流感与普通感冒的区别：高热是重要信号', '流感,感冒,高热,肌肉酸痛,前期征兆,疾病预防', '流感常以突然高热、明显肌肉酸痛、乏力为主要早期表现，而普通感冒多为鼻塞流涕、咽痛。若出现持续高热、全身酸痛明显，应尽早就医。预防流感最有效的方法是接种流感疫苗，同时做好手卫生和通风。', 1, 0, 0, 0, '2026-03-10 15:25:08', '2026-03-10 15:25:08', 1);
INSERT INTO `articles` VALUES (135, '8d112df6-b2fc-437d-94d3-7500dc553f34', '高血压前期征兆：头晕、心悸别忽视', '高血压,头晕,心悸,前期征兆,疾病预防', '高血压早期可能没有明显症状，但部分人会出现头晕、心悸、耳鸣或视物模糊。建议高危人群定期测量血压，控制盐分摄入，保持体重稳定并规律运动。', 1, 1, 0, 0, '2026-03-10 15:25:08', '2026-03-10 15:39:42', 1);
INSERT INTO `articles` VALUES (136, '8d112df6-b2fc-437d-94d3-7500dc553f34', '胃炎早期表现：饭后胀痛与反酸要注意', '胃炎,胃痛,反酸,前期征兆,疾病预防', '胃炎早期常见饭后胀痛、反酸、嗳气或食欲下降。建议规律饮食、减少辛辣刺激食物、避免空腹饮酒和长期熬夜。如症状持续，应及时就医检查。', 1, 1, 0, 0, '2026-03-10 15:25:08', '2026-03-10 21:35:51', 1);
INSERT INTO `articles` VALUES (137, '8d112df6-b2fc-437d-94d3-7500dc553f34', '过敏性鼻炎前期信号：清涕、打喷嚏', '过敏性鼻炎,打喷嚏,流清涕,前期征兆,疾病预防', '过敏性鼻炎早期多表现为连续打喷嚏、流清涕、鼻痒或鼻塞，常在接触灰尘或花粉后出现。预防重点是减少过敏原接触，保持居住环境清洁，必要时佩戴口罩。', 1, 2, 1, 0, '2026-03-10 15:25:08', '2026-03-11 10:36:00', 1);
INSERT INTO `articles` VALUES (138, '8d112df6-b2fc-437d-94d3-7500dc553f34', '普通感冒与流感的早期症状对比', '感冒,流感,发热,咳嗽,前期征兆,疾病预防', '普通感冒通常以咽痛、流鼻涕、打喷嚏为首发症状，而流感则往往发病急促，伴有高热、畏寒、肌肉酸痛和显著乏力。预防上应注意勤洗手、保持室内通风、流感高发季接种疫苗。', 6, 150, 12, 5, '2026-03-10 21:53:31', '2026-03-10 21:53:31', 1);
INSERT INTO `articles` VALUES (139, '8d112df6-b2fc-437d-94d3-7500dc553f34', '慢性咽炎的日常反应及长期预防建议', '咽炎,咽干,咽痒,疾病反应,日常防护', '慢性咽炎常表现为咽部异物感、发干、发痒，清晨起床时症状尤为明显。预防关键在于纠正张口呼吸习惯，多饮温水，少吃辛辣刺激食物，并改善工作居住环境的空气质量。', 6, 88, 5, 2, '2026-03-10 21:53:31', '2026-03-10 21:53:31', 1);
INSERT INTO `articles` VALUES (140, '8d112df6-b2fc-437d-94d3-7500dc553f34', '过敏性鼻炎的前期信号及环境控制', '鼻炎,过敏,打喷嚏,流鼻涕,前期征兆', '阵发性喷嚏、大量清水样鼻涕是过敏性鼻炎的典型信号。建议患者在花粉高发季佩戴口罩，家中避免铺地毯，定期清洗床品，减少尘螨等过敏原接触。', 6, 121, 15, 8, '2026-03-10 21:53:31', '2026-03-11 07:23:02', 1);
INSERT INTO `articles` VALUES (141, '8d112df6-b2fc-437d-94d3-7500dc553f34', '胃食管反流的典型反应：烧心与反酸', '胃病,反流,烧心,反酸,疾病反应', '饭后出现胸骨后烧灼感或酸性液体回流至咽喉部是该病的典型表现。预防应做到少量多餐，睡前3小时不进食，抬高床头，并控制咖啡、浓茶和酒精的摄入。', 6, 210, 20, 12, '2026-03-10 21:53:31', '2026-03-10 21:53:31', 1);
INSERT INTO `articles` VALUES (142, '8d112df6-b2fc-437d-94d3-7500dc553f34', '高血压前期的隐匿征兆：头晕与心悸', '高血压,头晕,心悸,隐匿征兆,疾病预防', '部分高血压患者早期仅有头晕、心悸或耳鸣，往往被忽视。预防上需严格限盐（每日<6克），控制体重，坚持有氧运动，并定期进行血压监测。', 6, 350, 45, 18, '2026-03-10 21:53:31', '2026-03-10 21:53:31', 1);
INSERT INTO `articles` VALUES (143, '8d112df6-b2fc-437d-94d3-7500dc553f34', '糖尿病早期的“三多一少”现象详解', '糖尿病,消瘦,口渴,疾病反应,前期信号', '多尿、多饮、多食而体重减轻是糖尿病的经典症状，但许多患者早期并无明显表现。预防核心在于控制总热量摄入，增加全谷物和蔬菜比例，坚持规律运动并监测空腹血糖。', 6, 420, 50, 25, '2026-03-10 21:53:31', '2026-03-10 21:53:31', 1);
INSERT INTO `articles` VALUES (144, '8d112df6-b2fc-437d-94d3-7500dc553f34', '颈椎病不同类型的初期反应', '颈椎病,手麻,头痛,疾病反应,日常保健', '神经根型颈椎病常伴有手部麻木，椎动脉型则可能出现转头时眩晕。预防应避免长时间低头使用手机，调整枕头高度，并坚持做颈部保健操，缓解肌肉疲劳。', 6, 180, 22, 10, '2026-03-10 21:53:31', '2026-03-10 21:53:31', 1);
INSERT INTO `articles` VALUES (145, '8d112df6-b2fc-437d-94d3-7500dc553f34', '腰椎间盘突出的早期信号：腰痛伴腿麻', '腰椎间盘突出,腰痛,腿麻,前期信号,疾病预防', '腰部疼痛伴有下肢放射状麻木感是突出压迫神经的信号。预防需注意纠正坐姿，避免长期弯腰负重，加强腰背肌功能锻炼，并选择硬度适中的床垫。', 6, 260, 30, 15, '2026-03-10 21:53:31', '2026-03-10 21:53:31', 1);
INSERT INTO `articles` VALUES (146, '8d112df6-b2fc-437d-94d3-7500dc553f34', '偏头痛发作的前期征兆与诱发因素', '偏头痛,视觉异常,疾病反应,预防措施', '部分患者发作前会有闪光、暗点等视觉先兆。预防需保证规律作息，避免熬夜，少吃巧克力、奶酪等诱发性食物，并学会在压力大时进行深呼吸放松。', 6, 140, 10, 4, '2026-03-10 21:53:31', '2026-03-10 21:53:31', 1);
INSERT INTO `articles` VALUES (147, '8d112df6-b2fc-437d-94d3-7500dc553f34', '干眼症的早期反应及电子产品使用指南', '干眼症,眼疲劳,眼干,疾病反应,护眼知识', '眼睛干涩、异物感、烧灼感是干眼症的早期表现。预防建议遵循20-20-20法则：每看屏幕20分钟，看20英尺（约6米）外20秒。同时增加室内湿度，多吃富含维生素A的食物。', 6, 195, 18, 6, '2026-03-10 21:53:31', '2026-03-10 21:53:31', 1);
INSERT INTO `articles` VALUES (148, '8d112df6-b2fc-437d-94d3-7500dc553f34', '急性胃肠炎的腹泻反应与居家护理', '胃肠炎,腹泻,腹痛,疾病反应,健康防护', '突发腹痛、腹泻、恶心呕吐是急性胃肠炎的典型信号。预防需注意饮食卫生，餐具定期消毒，不吃生冷变质食物。居家护理关键在于补充水分和电解质，防止脱水。', 6, 310, 25, 10, '2026-03-10 21:53:31', '2026-03-10 21:53:31', 1);
INSERT INTO `articles` VALUES (149, '8d112df6-b2fc-437d-94d3-7500dc553f34', '带状疱疹前期的局部疼痛反应', '带状疱疹,皮肤痛,疾病反应,前期信号', '皮肤出现水疱前，局部常有针刺样或电击样疼痛。预防关键在于提高免疫力，避免过度劳累，50岁以上人群建议接种带状疱疹疫苗，一旦发现可疑皮疹应尽早进行抗病毒治疗。', 6, 160, 14, 5, '2026-03-10 21:53:31', '2026-03-10 21:53:31', 1);
INSERT INTO `articles` VALUES (150, '8d112df6-b2fc-437d-94d3-7500dc553f34', '痛风发作的早期信号：大脚趾红肿热痛', '痛风,关节痛,尿酸,前期征兆,饮食禁忌', '突发的大脚趾关节红肿、剧烈疼痛是痛风发作的强烈信号。预防需严格控制高嘌呤饮食，如海鲜、动物内脏和肉汤，同时禁酒，多饮水，维持血尿酸水平达标。', 6, 280, 35, 16, '2026-03-10 21:53:31', '2026-03-10 21:53:31', 1);
INSERT INTO `articles` VALUES (151, '8d112df6-b2fc-437d-94d3-7500dc553f34', '支气管哮喘的前期信号：胸闷与干咳', '哮喘,胸闷,干咳,前期信号,疾病预防', '夜间或晨起反复发作的胸闷、干咳往往是哮喘的早期征兆。预防需查明过敏原，避免接触烟草烟雾、强刺激性气味，随身携带应急药物，并在感冒高发季加强防护。', 6, 130, 8, 3, '2026-03-10 21:53:31', '2026-03-10 21:53:31', 1);
INSERT INTO `articles` VALUES (152, '8d112df6-b2fc-437d-94d3-7500dc553f34', '缺铁性贫血的身体反应：乏力与面色苍白', '贫血,缺铁,乏力,疾病反应,营养补充', '经常性头晕、乏力、运动后气促是贫血的常见反应。预防建议在日常饮食中适量增加瘦肉、肝脏、黑木耳等含铁丰富的食物，并配合补充维生素C以促进铁的吸收。', 6, 220, 18, 7, '2026-03-10 21:53:31', '2026-03-10 21:53:31', 1);
INSERT INTO `articles` VALUES (153, '8d112df6-b2fc-437d-94d3-7500dc553f34', '脂肪肝的隐匿反应及逆转预防策略', '脂肪肝,肝脏健康,隐匿反应,预防建议', '脂肪肝早期多无症状，部分人感右上腹轻微胀满。预防核心在于“管住嘴、迈开腿”，控制总热量，戒酒，减少精制糖摄入，并坚持每周150分钟以上的中等强度有氧运动。', 6, 380, 40, 20, '2026-03-10 21:53:31', '2026-03-10 21:53:31', 1);
INSERT INTO `articles` VALUES (154, '8d112df6-b2fc-437d-94d3-7500dc553f34', '牙周炎的早期反应：牙龈出血与口臭', '牙周炎,牙龈出血,口臭,疾病反应,口腔保健', '刷牙出血、牙龈红肿是牙周健康的警报。预防需坚持每日两次正确刷牙，使用牙线清洁缝隙，并养成每半年至一年洗牙一次的习惯，清除牙石。', 6, 170, 12, 5, '2026-03-10 21:53:31', '2026-03-10 21:53:31', 1);
INSERT INTO `articles` VALUES (155, '8d112df6-b2fc-437d-94d3-7500dc553f34', '胆囊结石的饭后反应：右上腹阵痛', '结石,胆囊炎,腹痛,疾病反应,预防饮食', '进食油腻食物后出现右上腹阵发性绞痛是胆结石的典型反应。预防应坚持吃早餐，避免长期高脂肪、高胆固醇饮食，多吃膳食纤维，保持规律进餐。', 6, 240, 22, 9, '2026-03-10 21:53:31', '2026-03-10 21:53:31', 1);
INSERT INTO `articles` VALUES (156, '8d112df6-b2fc-437d-94d3-7500dc553f34', '甲状腺功能亢进的典型反应：心慌与多汗', '甲亢,心慌,多汗,疾病反应,前期征兆', '莫名其妙的心慌、怕热多汗、手抖及体重减轻是甲亢的常见信号。预防需注意情绪调节，避免长期过度劳累，并定期检查甲状腺功能。', 6, 155, 10, 4, '2026-03-10 21:53:31', '2026-03-10 21:53:31', 1);
INSERT INTO `articles` VALUES (157, '8d112df6-b2fc-437d-94d3-7500dc553f34', '尿路感染的前期信号：尿频、尿急、尿痛', '尿路感染,尿急,尿痛,前期信号,健康生活', '排尿时烧灼感、尿意频繁是感染的初期表现。预防关键在于保证充足的饮水量，不憋尿，注意个人卫生，尤其是久坐人群应定时起身活动并及时补充水分。', 6, 290, 28, 12, '2026-03-10 21:53:31', '2026-03-10 21:53:31', 1);
INSERT INTO `articles` VALUES (158, '8d112df6-b2fc-437d-94d3-7500dc553f34', '骨质疏松的隐匿反应：腰背酸痛与抽筋', '骨质疏松,腰痛,抽筋,隐匿反应,补钙建议', '中老年人反复出现的腰背部隐痛、腿抽筋往往是骨流失的信号。预防需增加钙质和维生素D摄入，多晒太阳，坚持负重运动，并戒烟限酒。', 6, 320, 35, 15, '2026-03-10 21:53:31', '2026-03-10 21:53:31', 1);
INSERT INTO `articles` VALUES (159, '8d112df6-b2fc-437d-94d3-7500dc553f34', '霉菌性阴道炎的反应：白带异常与瘙痒', '阴道炎,霉菌,瘙痒,疾病反应,日常护理', '白带呈豆腐渣样、伴有剧烈瘙痒是该病的典型反应。预防需注意穿着透气棉质内裤，勤换洗，避免滥用抗生素和洗液破坏阴道平衡。', 6, 145, 9, 4, '2026-03-10 21:53:31', '2026-03-10 21:53:31', 1);
INSERT INTO `articles` VALUES (160, '8d112df6-b2fc-437d-94d3-7500dc553f34', '手足口病的前期信号：发热与皮疹', '手足口病,儿童健康,发热,皮疹,前期征兆', '儿童突发低热，随后手、足、口腔出现散在小疱疹是典型信号。预防关键在于勤洗手、吃熟食、喝开水、勤通风、晒衣被，流行期避免带儿童去人密场所。', 6, 230, 16, 6, '2026-03-10 21:53:31', '2026-03-10 21:53:31', 1);
INSERT INTO `articles` VALUES (161, '8d112df6-b2fc-437d-94d3-7500dc553f34', '慢性阻塞性肺疾病的信号：活动后气促', '慢阻肺,气促,咳嗽,疾病反应,呼吸健康', '长期咳嗽、咳痰，且在快走或上楼梯后感到气短是慢阻肺的信号。预防首要任务是戒烟，减少职业粉尘接触，加强呼吸肌锻炼，并在感冒季预防肺部感染。', 6, 110, 7, 2, '2026-03-10 21:53:31', '2026-03-10 21:53:31', 1);
INSERT INTO `articles` VALUES (162, '8d112df6-b2fc-437d-94d3-7500dc553f34', '肾结石的突发反应：腰部剧烈绞痛', '肾结石,绞痛,血尿,疾病反应,预防指南', '腰部或上腹部突然发生的剧烈绞痛，可放射至下腹部。预防应养成多喝水的习惯（每日2000ml以上），限制高草酸食物（如菠菜），减少高蛋白和高盐饮食。', 6, 275, 24, 11, '2026-03-10 21:53:31', '2026-03-10 21:53:31', 1);
INSERT INTO `articles` VALUES (163, '8d112df6-b2fc-437d-94d3-7500dc553f34', '老年痴呆的早期信号：近事遗忘与迷路', '阿兹海默症,健忘,认知障碍,前期征兆', '记不住刚发生的事情、熟路迷路是认知的警报。预防建议多进行社交活动，坚持阅读学习，控制高血压糖尿病等基础病，并保证充足睡眠和健康膳食。', 6, 340, 38, 18, '2026-03-10 21:53:31', '2026-03-10 21:53:31', 1);
INSERT INTO `articles` VALUES (164, '8d112df6-b2fc-437d-94d3-7500dc553f34', '前列腺增生的反应：尿等待与尿不尽', '前列腺,尿频,尿等待,疾病反应,男性健康', '排尿启动慢、尿流细而无力是增生的表现。预防需避免久坐，戒烟限酒，少吃辛辣，不憋尿，并定期进行泌尿系统检查。', 6, 190, 15, 6, '2026-03-10 21:53:31', '2026-03-10 21:53:31', 1);
INSERT INTO `articles` VALUES (165, '8d112df6-b2fc-437d-94d3-7500dc553f34', '荨麻疹的典型反应：突发风团与瘙痒', '荨麻疹,风团,瘙痒,疾病反应,预防过敏', '皮肤突然出现大小不一的红色或白色风团，伴剧烈瘙痒。预防需查找过敏原，避免冷热刺激、海鲜发物，并在发作期保持情绪稳定，避免搔抓。', 6, 167, 11, 4, '2026-03-10 21:53:31', '2026-03-11 09:27:25', 1);
INSERT INTO `articles` VALUES (166, '8d112df6-b2fc-437d-94d3-7500dc553f34', '缺钙的早期反应：易出汗、夜惊与抽筋', '缺钙,抽筋,汗多,疾病反应,营养补充', '除了腿抽筋，易出汗、睡眠不安、指甲脆弱也可能是缺钙信号。预防建议多吃奶制品、豆制品、绿叶蔬菜，并配合晒太阳和补充维生素D以提升钙吸收。', 6, 218, 20, 8, '2026-03-10 21:53:31', '2026-03-11 10:27:28', 1);
INSERT INTO `articles` VALUES (167, '8d112df6-b2fc-437d-94d3-7500dc553f34', '慢性盆腔炎的反应：腰骶部酸痛与下腹坠胀', '盆腔炎,腹痛,腰痛,疾病反应,女性健康', '长期反复的下腹坠痛、腰骶部酸痛，尤其在劳累后加重。预防需注意经期及产后卫生，增强体质，避免过度劳累，并积极治疗急性妇科炎症。', 6, 150, 10, 3, '2026-03-10 21:53:31', '2026-03-11 07:28:56', 0);

-- ----------------------------
-- Table structure for articles_comment
-- ----------------------------
DROP TABLE IF EXISTS `articles_comment`;
CREATE TABLE `articles_comment`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键',
  `user_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '哪个用户发的评论',
  `article_id` int NULL DEFAULT NULL COMMENT '关联的文章id',
  `content` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '发送的内容',
  `created_at` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_comment_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_comment_article_id`(`article_id` ASC) USING BTREE,
  CONSTRAINT `articles_comment_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `articles_comment_ibfk_2` FOREIGN KEY (`article_id`) REFERENCES `articles` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB AUTO_INCREMENT = 6 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '文章评论表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of articles_comment
-- ----------------------------
INSERT INTO `articles_comment` VALUES (1, '8d112df6-b2fc-437d-94d3-7500dc553f34', 1, '真的假的', '2025-12-14 10:58:02', '2025-12-14 10:58:02');
INSERT INTO `articles_comment` VALUES (2, '8d112df6-b2fc-437d-94d3-7500dc553f34', 2, '666', '2025-12-14 16:21:19', '2025-12-14 16:21:19');
INSERT INTO `articles_comment` VALUES (3, '8d112df6-b2fc-437d-94d3-7500dc553f34', 1, '讲的很对', '2025-12-16 00:03:59', '2025-12-16 00:03:59');
INSERT INTO `articles_comment` VALUES (4, '8d112df6-b2fc-437d-94d3-7500dc553f34', 31, '少吃多动', '2026-03-01 16:29:07', '2026-03-01 16:29:07');
INSERT INTO `articles_comment` VALUES (5, '8d112df6-b2fc-437d-94d3-7500dc553f34', 166, '123', '2026-03-11 00:21:03', '2026-03-11 00:21:03');

-- ----------------------------
-- Table structure for articles_image
-- ----------------------------
DROP TABLE IF EXISTS `articles_image`;
CREATE TABLE `articles_image`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键',
  `article_id` int NULL DEFAULT NULL COMMENT '关联的文章id',
  `url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '图片地址',
  `created_at` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_article_id`(`article_id` ASC) USING BTREE,
  CONSTRAINT `articles_image_ibfk_1` FOREIGN KEY (`article_id`) REFERENCES `articles` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB AUTO_INCREMENT = 4 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '文章图片表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of articles_image
-- ----------------------------
INSERT INTO `articles_image` VALUES (1, 1, 'c1.png', '2025-12-14 14:55:58', '2025-12-14 14:57:26');
INSERT INTO `articles_image` VALUES (2, 1, 'c2.png', '2025-12-14 15:06:43', '2025-12-14 15:06:56');
INSERT INTO `articles_image` VALUES (3, 31, 'images-1772288009983-123156532.png', '2026-02-28 22:13:29', '2026-02-28 22:13:29');

-- ----------------------------
-- Table structure for bmi_records
-- ----------------------------
DROP TABLE IF EXISTS `bmi_records`;
CREATE TABLE `bmi_records`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `user_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '用户唯一ID（users.user_id）',
  `height_cm` decimal(5, 2) NOT NULL COMMENT '身高(cm)',
  `weight_kg` decimal(5, 2) NOT NULL COMMENT '体重(kg)',
  `bmi` decimal(5, 2) NOT NULL COMMENT 'BMI值',
  `gender` enum('male','female') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '性别',
  `age_group` enum('adult','child','elder') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'adult' COMMENT '年龄段',
  `status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '状态（如：正常/偏瘦/超重）',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_bmi_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_bmi_created_at`(`created_at` ASC) USING BTREE,
  CONSTRAINT `fk_bmi_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = 'BMI测试记录表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of bmi_records
-- ----------------------------

-- ----------------------------
-- Table structure for chat_messages
-- ----------------------------
DROP TABLE IF EXISTS `chat_messages`;
CREATE TABLE `chat_messages`  (
  `message_id` int NOT NULL AUTO_INCREMENT COMMENT '消息的唯一标识符 (自增整数)',
  `session_id` int NOT NULL COMMENT '消息所属的聊天会话ID，关联 chat_sessions 表的 id 字段',
  `sender_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '消息发送者的ID（用户或医生），关联 users 表的 user_id 字段',
  `sender_type` enum('USER','DOCTOR') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '发送者类型：USER 或 DOCTOR',
  `message_type` enum('TEXT','IMAGE','FILE','SYSTEM','VIDEO') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT 'TEXT' COMMENT '消息类型',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '消息内容（文本/URL/路径）',
  `created_at` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '消息发送时间',
  `is_read` tinyint(1) NULL DEFAULT 0 COMMENT '是否已读标记',
  PRIMARY KEY (`message_id`) USING BTREE,
  INDEX `idx_session_created`(`session_id` ASC, `created_at` ASC) USING BTREE COMMENT '按会话+时间排序，用于加载历史消息',
  INDEX `idx_sender_id`(`sender_id` ASC) USING BTREE COMMENT '按发送者查询所有消息',
  CONSTRAINT `fk_chat_messages_sender_id` FOREIGN KEY (`sender_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  CONSTRAINT `fk_chat_messages_session_id` FOREIGN KEY (`session_id`) REFERENCES `chat_sessions` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 73 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '聊天消息表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of chat_messages
-- ----------------------------
INSERT INTO `chat_messages` VALUES (46, 2, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'USER', 'TEXT', '123', '2026-01-26 15:33:33', 0);
INSERT INTO `chat_messages` VALUES (47, 2, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'USER', 'TEXT', '1213213213213213213213213132132131321231', '2026-01-26 15:44:01', 0);
INSERT INTO `chat_messages` VALUES (48, 2, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'USER', 'TEXT', '            123', '2026-01-26 15:48:32', 0);
INSERT INTO `chat_messages` VALUES (49, 2, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', 'DOCTOR', 'TEXT', '666', '2026-01-26 15:51:12', 0);
INSERT INTO `chat_messages` VALUES (50, 3, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', 'DOCTOR', 'TEXT', '123123', '2026-03-01 14:00:08', 0);
INSERT INTO `chat_messages` VALUES (51, 5, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'USER', 'IMAGE', 'file-1773155463158-608426037.png', '2026-03-10 23:11:03', 0);
INSERT INTO `chat_messages` VALUES (52, 5, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'USER', 'IMAGE', 'file-1773155477326-361629809.png', '2026-03-10 23:11:17', 0);
INSERT INTO `chat_messages` VALUES (53, 5, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', 'DOCTOR', 'TEXT', '123', '2026-03-10 23:11:25', 0);
INSERT INTO `chat_messages` VALUES (54, 5, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', 'DOCTOR', 'TEXT', '123', '2026-03-10 23:11:29', 0);
INSERT INTO `chat_messages` VALUES (55, 5, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'USER', 'IMAGE', 'file-1773156161392-899691522.png', '2026-03-10 23:22:41', 0);
INSERT INTO `chat_messages` VALUES (56, 5, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', 'DOCTOR', 'TEXT', '123', '2026-03-10 23:22:52', 0);
INSERT INTO `chat_messages` VALUES (57, 5, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'USER', 'TEXT', '123', '2026-03-10 23:23:31', 0);
INSERT INTO `chat_messages` VALUES (58, 5, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', 'DOCTOR', 'TEXT', '321', '2026-03-10 23:23:36', 0);
INSERT INTO `chat_messages` VALUES (59, 6, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', 'DOCTOR', 'TEXT', '123', '2026-03-11 00:15:55', 0);
INSERT INTO `chat_messages` VALUES (60, 7, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'DOCTOR', 'TEXT', '12', '2026-03-11 09:47:56', 0);
INSERT INTO `chat_messages` VALUES (61, 7, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', 'DOCTOR', 'TEXT', '21', '2026-03-11 09:48:10', 0);
INSERT INTO `chat_messages` VALUES (62, 8, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', 'DOCTOR', 'TEXT', '122', '2026-03-11 10:30:27', 0);
INSERT INTO `chat_messages` VALUES (63, 9, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', 'DOCTOR', 'IMAGE', 'file-1773217291137-194953270.webp', '2026-03-11 16:21:31', 0);
INSERT INTO `chat_messages` VALUES (64, 9, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'DOCTOR', 'VIDEO', 'file-1773218420556-814785618.mp4', '2026-03-11 16:40:20', 0);
INSERT INTO `chat_messages` VALUES (65, 9, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'DOCTOR', 'TEXT', '123', '2026-03-11 16:41:13', 0);
INSERT INTO `chat_messages` VALUES (66, 9, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', 'DOCTOR', 'TEXT', '123', '2026-03-11 16:41:17', 0);
INSERT INTO `chat_messages` VALUES (67, 10, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'DOCTOR', 'IMAGE', 'file-1774233079002-42607.jpg', '2026-03-23 10:31:19', 0);
INSERT INTO `chat_messages` VALUES (68, 10, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', 'DOCTOR', 'TEXT', '你发的什么图片', '2026-03-23 10:31:40', 0);
INSERT INTO `chat_messages` VALUES (69, 10, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'DOCTOR', 'TEXT', '怎么时间还不对', '2026-03-23 10:32:18', 0);
INSERT INTO `chat_messages` VALUES (70, 10, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', 'DOCTOR', 'TEXT', '这是医生端显示错误', '2026-03-23 10:32:32', 0);
INSERT INTO `chat_messages` VALUES (71, 12, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'DOCTOR', 'VIDEO', 'file-1774236829238-784754726.mp4', '2026-03-23 11:33:49', 0);
INSERT INTO `chat_messages` VALUES (72, 12, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'DOCTOR', 'IMAGE', 'file-1774236859550-875709963.jpg', '2026-03-23 11:34:19', 0);

-- ----------------------------
-- Table structure for chat_sessions
-- ----------------------------
DROP TABLE IF EXISTS `chat_sessions`;
CREATE TABLE `chat_sessions`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '聊天会话的唯一标识符 (自增整数)',
  `order_no` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '关联的订单ID，一个订单对应一个聊天会话',
  `user_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '发起咨询的用户ID，关联 users 表中的 user_id 字段',
  `doctor_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '接诊的医生ID，关联 users 表中的 user_id 字段，等待医生接诊时为空',
  `status` enum('待接入','接诊中','接诊结束') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '待接入' COMMENT '会话当前状态',
  `created_at` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '会话创建时间（支付成功后首次进入聊天室）',
  `ended_at` datetime NULL DEFAULT NULL COMMENT '会话结束时间（当状态为“接诊结束”时记录）',
  `start_time` datetime NULL DEFAULT NULL COMMENT '记录医生接诊时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `order_no`(`order_no` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_doctor_id`(`doctor_id` ASC) USING BTREE,
  INDEX `idx_order_no`(`order_no` ASC) USING BTREE,
  CONSTRAINT `fk_chat_sessions_doctor_id` FOREIGN KEY (`doctor_id`) REFERENCES `users` (`user_id`) ON DELETE SET NULL ON UPDATE RESTRICT,
  CONSTRAINT `fk_chat_sessions_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 14 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '问诊聊天会话表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of chat_sessions
-- ----------------------------
INSERT INTO `chat_sessions` VALUES (2, 'ORD17694119470311163', '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '接诊结束', '2026-01-26 15:19:09', '2026-01-26 16:07:05', '2026-01-26 15:27:26');
INSERT INTO `chat_sessions` VALUES (3, 'ORD17723447717516531', '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '接诊结束', '2026-03-01 13:59:33', '2026-03-10 22:38:18', '2026-03-01 14:00:01');
INSERT INTO `chat_sessions` VALUES (4, 'ORD17731535382651160', '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '接诊结束', '2026-03-10 22:39:00', '2026-03-10 23:10:12', '2026-03-10 22:39:19');
INSERT INTO `chat_sessions` VALUES (5, 'ORD17731554374614459', '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '接诊结束', '2026-03-10 23:10:38', '2026-03-11 00:15:46', '2026-03-10 23:10:52');
INSERT INTO `chat_sessions` VALUES (6, 'ORD17731593297849446', '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '接诊结束', '2026-03-11 00:15:31', '2026-03-11 07:26:40', '2026-03-11 00:15:49');
INSERT INTO `chat_sessions` VALUES (7, 'ORD17731936333482157', '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '接诊结束', '2026-03-11 09:47:15', '2026-03-11 10:19:28', '2026-03-11 09:47:31');
INSERT INTO `chat_sessions` VALUES (8, 'ORD17731961831971043', '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '接诊结束', '2026-03-11 10:29:45', '2026-03-11 16:19:58', '2026-03-11 10:30:06');
INSERT INTO `chat_sessions` VALUES (9, 'ORD17732171693984749', '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '接诊结束', '2026-03-11 16:19:31', '2026-03-23 10:31:04', '2026-03-11 16:19:58');
INSERT INTO `chat_sessions` VALUES (10, 'ORD17742329755981698', '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '接诊结束', '2026-03-23 10:29:37', '2026-03-23 11:08:19', '2026-03-23 10:31:04');
INSERT INTO `chat_sessions` VALUES (11, 'ORD17742352871397418', '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '接诊结束', '2026-03-23 11:08:08', '2026-03-23 11:38:47', '2026-03-23 11:08:21');
INSERT INTO `chat_sessions` VALUES (12, 'ORD17742361664496943', '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '接诊中', '2026-03-23 11:22:48', NULL, '2026-03-23 11:23:00');
INSERT INTO `chat_sessions` VALUES (13, 'ORD17742371160453113', '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '接诊中', '2026-03-23 11:38:37', NULL, '2026-03-23 11:38:47');

-- ----------------------------
-- Table structure for consultation_info
-- ----------------------------
DROP TABLE IF EXISTS `consultation_info`;
CREATE TABLE `consultation_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '问诊信息ID',
  `user_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '用户ID',
  `order_no` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '订单号',
  `real_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '患者姓名',
  `gender` enum('male','female','unknown') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'unknown' COMMENT '患者性别',
  `age` int NULL DEFAULT NULL COMMENT '患者年龄',
  `birthday` date NULL DEFAULT NULL COMMENT '患者出生日期',
  `id_card_hash` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '患者身份证哈希（加密存储）',
  `illness` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '病情描述',
  `illnessFlag` int NOT NULL COMMENT '是否就诊过(1就诊，0没就诊过)',
  `illnessTime` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '病程时间',
  `has_medical_history` tinyint(1) NULL DEFAULT 0 COMMENT '是否有相关病史',
  `medical_history` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '相关病史描述',
  `allergies` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '过敏史',
  `attachments` json NULL COMMENT '附件信息，JSON格式存储图片/文件路径',
  `contact_phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '联系电话',
  `created_at` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `department` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `subdepartment` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_created_at`(`created_at` ASC) USING BTREE,
  CONSTRAINT `consultation_info_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB AUTO_INCREMENT = 183 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '问诊信息表（患者病情信息）' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of consultation_info
-- ----------------------------
INSERT INTO `consultation_info` VALUES (162, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ORD17690482409229265', '林笑微', 'female', NULL, '2000-01-01', 'U2FsdGVkX19cwSgTeqw/tGn/bNHG6SI2pbxwuvY+IeC476gZs8bOdrWfpeKDlZa8', '头痛', 0, '1', 0, NULL, NULL, '[]', NULL, '2026-01-22 10:17:20', '2026-01-22 10:17:20', NULL, NULL);
INSERT INTO `consultation_info` VALUES (163, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ORD17693961012702934', '林笑微', 'female', NULL, '2000-01-01', 'U2FsdGVkX19cwSgTeqw/tGn/bNHG6SI2pbxwuvY+IeC476gZs8bOdrWfpeKDlZa8', '头痛', 0, '3', 0, NULL, NULL, '[]', NULL, '2026-01-26 10:55:01', '2026-01-26 10:55:01', NULL, NULL);
INSERT INTO `consultation_info` VALUES (164, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ORD17693961239637661', '林笑微', 'female', NULL, '2000-01-01', 'U2FsdGVkX19cwSgTeqw/tGn/bNHG6SI2pbxwuvY+IeC476gZs8bOdrWfpeKDlZa8', '头痛', 0, '3', 0, NULL, NULL, '[]', NULL, '2026-01-26 10:55:23', '2026-01-26 10:55:23', NULL, NULL);
INSERT INTO `consultation_info` VALUES (165, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ORD1769396129680742', '林笑微', 'female', NULL, '2000-01-01', 'U2FsdGVkX19cwSgTeqw/tGn/bNHG6SI2pbxwuvY+IeC476gZs8bOdrWfpeKDlZa8', '头痛', 0, '3', 0, NULL, NULL, '[]', NULL, '2026-01-26 10:55:29', '2026-01-26 10:55:29', NULL, NULL);
INSERT INTO `consultation_info` VALUES (166, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ORD17693961911642898', '林笑微', 'female', NULL, '2000-01-01', 'U2FsdGVkX19cwSgTeqw/tGn/bNHG6SI2pbxwuvY+IeC476gZs8bOdrWfpeKDlZa8', '头痛', 0, '3', 0, NULL, NULL, '[]', NULL, '2026-01-26 10:56:31', '2026-01-26 10:56:31', NULL, NULL);
INSERT INTO `consultation_info` VALUES (167, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ORD17693962173388247', '林笑微', 'female', NULL, '2000-01-01', 'U2FsdGVkX19cwSgTeqw/tGn/bNHG6SI2pbxwuvY+IeC476gZs8bOdrWfpeKDlZa8', '头痛', 0, '3', 0, NULL, NULL, '[]', NULL, '2026-01-26 10:56:57', '2026-01-26 10:56:57', NULL, NULL);
INSERT INTO `consultation_info` VALUES (168, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ORD17694012280481027', '林笑微', 'female', NULL, '2000-01-01', 'U2FsdGVkX19cwSgTeqw/tGn/bNHG6SI2pbxwuvY+IeC476gZs8bOdrWfpeKDlZa8', '头痛', 0, '1', 0, NULL, NULL, '[]', NULL, '2026-01-26 12:20:28', '2026-01-26 12:20:28', NULL, NULL);
INSERT INTO `consultation_info` VALUES (170, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ORD17694114321484071', '林笑笑', 'male', NULL, '2000-01-01', 'U2FsdGVkX19i2wqI72P4NopDIUE8IFygUM8NYGPoosFuTX09RMnGdpAIKWggUud9', '头痛', 0, '1', 0, NULL, NULL, NULL, NULL, '2026-01-26 15:10:32', '2026-01-26 15:10:32', '内科', '心血管内科');
INSERT INTO `consultation_info` VALUES (171, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ORD17694119470311163', '林笑笑', 'male', NULL, '2000-01-01', 'U2FsdGVkX19i2wqI72P4NopDIUE8IFygUM8NYGPoosFuTX09RMnGdpAIKWggUud9', '头痛', 0, '1', 0, NULL, NULL, NULL, NULL, '2026-01-26 15:19:07', '2026-01-26 15:19:07', '内科', '心血管内科');
INSERT INTO `consultation_info` VALUES (172, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ORD17723447717516531', '林笑微', 'female', NULL, '2000-01-01', 'U2FsdGVkX19cwSgTeqw/tGn/bNHG6SI2pbxwuvY+IeC476gZs8bOdrWfpeKDlZa8', '111', 1, '1', 0, NULL, NULL, NULL, NULL, '2026-03-01 13:59:31', '2026-03-01 13:59:31', '内科', '心血管内科');
INSERT INTO `consultation_info` VALUES (173, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ORD17731535382651160', '林笑微', 'female', NULL, '2000-01-01', 'U2FsdGVkX19cwSgTeqw/tGn/bNHG6SI2pbxwuvY+IeC476gZs8bOdrWfpeKDlZa8', '喉咙呼吸困难', 1, '1', 0, NULL, NULL, NULL, NULL, '2026-03-10 22:38:58', '2026-03-10 22:38:58', '内科', '呼吸内科');
INSERT INTO `consultation_info` VALUES (174, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ORD17731554374614459', '林笑微', 'female', NULL, '2000-01-01', 'U2FsdGVkX19cwSgTeqw/tGn/bNHG6SI2pbxwuvY+IeC476gZs8bOdrWfpeKDlZa8', '喉咙呼吸困难', 1, '1', 0, NULL, NULL, NULL, NULL, '2026-03-10 23:10:37', '2026-03-10 23:10:37', '内科', '消化内科');
INSERT INTO `consultation_info` VALUES (175, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ORD17731593297849446', '林笑微', 'female', NULL, '2000-01-01', 'U2FsdGVkX19cwSgTeqw/tGn/bNHG6SI2pbxwuvY+IeC476gZs8bOdrWfpeKDlZa8', '喉咙呼吸困难', 1, '1', 0, NULL, NULL, NULL, NULL, '2026-03-11 00:15:29', '2026-03-11 00:15:29', '内科', '心血管内科');
INSERT INTO `consultation_info` VALUES (176, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ORD17731936333482157', '林笑笑', 'male', NULL, '2000-01-01', 'U2FsdGVkX19i2wqI72P4NopDIUE8IFygUM8NYGPoosFuTX09RMnGdpAIKWggUud9', 'toyt', 1, '1', 0, NULL, NULL, NULL, NULL, '2026-03-11 09:47:13', '2026-03-11 09:47:13', '内科', '呼吸内科');
INSERT INTO `consultation_info` VALUES (177, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ORD17731961831971043', '林笑笑', 'male', NULL, '2000-01-01', 'U2FsdGVkX19i2wqI72P4NopDIUE8IFygUM8NYGPoosFuTX09RMnGdpAIKWggUud9', 'toyt', 1, '1', 0, NULL, NULL, NULL, NULL, '2026-03-11 10:29:43', '2026-03-11 10:29:43', '内科', '心血管内科');
INSERT INTO `consultation_info` VALUES (178, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ORD17732171693984749', '林笑笑', 'male', NULL, '2000-01-01', 'U2FsdGVkX19i2wqI72P4NopDIUE8IFygUM8NYGPoosFuTX09RMnGdpAIKWggUud9', 'tou头痛', 1, '1', 0, NULL, NULL, NULL, NULL, '2026-03-11 16:19:29', '2026-03-11 16:19:29', '内科', '心血管内科');
INSERT INTO `consultation_info` VALUES (179, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ORD17742329755981698', '林笑笑', 'male', NULL, '2000-01-01', 'U2FsdGVkX19i2wqI72P4NopDIUE8IFygUM8NYGPoosFuTX09RMnGdpAIKWggUud9', '头痛', 1, '2', 0, NULL, NULL, NULL, NULL, '2026-03-23 10:29:35', '2026-03-23 10:29:35', '内科', '心血管内科');
INSERT INTO `consultation_info` VALUES (180, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ORD17742352871397418', '林笑微', 'female', NULL, '2000-01-01', 'U2FsdGVkX19cwSgTeqw/tGn/bNHG6SI2pbxwuvY+IeC476gZs8bOdrWfpeKDlZa8', '头痛', 1, '2', 0, NULL, NULL, NULL, NULL, '2026-03-23 11:08:07', '2026-03-23 11:08:07', '内科', '呼吸内科');
INSERT INTO `consultation_info` VALUES (181, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ORD17742361664496943', '林笑微', 'female', NULL, '2000-01-01', 'U2FsdGVkX19cwSgTeqw/tGn/bNHG6SI2pbxwuvY+IeC476gZs8bOdrWfpeKDlZa8', '头痛', 1, '2', 0, NULL, NULL, NULL, NULL, '2026-03-23 11:22:46', '2026-03-23 11:22:46', '内科', '心血管内科');
INSERT INTO `consultation_info` VALUES (182, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ORD17742371160453113', '林笑微', 'female', NULL, '2000-01-01', 'U2FsdGVkX19cwSgTeqw/tGn/bNHG6SI2pbxwuvY+IeC476gZs8bOdrWfpeKDlZa8', '头痛', 1, '1', 0, NULL, NULL, '[\"data:image/jpeg;base64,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\"]', NULL, '2026-03-23 11:38:36', '2026-03-23 11:38:36', '内科', '心血管内科');

-- ----------------------------
-- Table structure for consultation_orders
-- ----------------------------
DROP TABLE IF EXISTS `consultation_orders`;
CREATE TABLE `consultation_orders`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '订单ID',
  `order_no` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '订单号，格式: ORD+时间戳+随机数',
  `user_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '用户ID',
  `service_type` enum('text_consultation','quick_consultation') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '服务类型：图文问诊、快速问诊',
  `service_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '服务名称，如\"图文问诊\"',
  `price` decimal(10, 2) NOT NULL DEFAULT 39.00 COMMENT '价格，固定39元',
  `order_status` enum('pending_payment','paid') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'pending_payment' COMMENT '待付款，已付款',
  `pay_method` enum('alipay','wechat','balance','moke') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'alipay' COMMENT '支付方式',
  `pay_time` datetime NULL DEFAULT NULL COMMENT '支付时间',
  `payment_transaction_id` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '支付平台交易号',
  `consultation_info_id` bigint NULL DEFAULT NULL COMMENT '关联的问诊信息ID',
  `created_at` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_order_no`(`order_no` ASC) USING BTREE,
  UNIQUE INDEX `uk_consultation_info`(`consultation_info_id` ASC) USING BTREE COMMENT '一个问诊信息对应一个订单',
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_order_status`(`order_status` ASC) USING BTREE,
  INDEX `idx_created_at`(`created_at` ASC) USING BTREE,
  INDEX `idx_pay_time`(`pay_time` ASC) USING BTREE,
  CONSTRAINT `consultation_orders_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB AUTO_INCREMENT = 179 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '问诊订单表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of consultation_orders
-- ----------------------------
INSERT INTO `consultation_orders` VALUES (159, 'ORD17690482409229265', '8d112df6-b2fc-437d-94d3-7500dc553f34', 'text_consultation', '在线咨询', 39.00, 'pending_payment', 'alipay', NULL, NULL, 162, '2026-01-22 10:17:20', '2026-01-22 10:17:20');
INSERT INTO `consultation_orders` VALUES (160, 'ORD17693961012702934', '8d112df6-b2fc-437d-94d3-7500dc553f34', 'text_consultation', '在线咨询', 39.00, 'pending_payment', 'alipay', NULL, NULL, 163, '2026-01-26 10:55:01', '2026-01-26 10:55:01');
INSERT INTO `consultation_orders` VALUES (161, 'ORD17693961239637661', '8d112df6-b2fc-437d-94d3-7500dc553f34', 'text_consultation', '在线咨询', 39.00, 'pending_payment', 'alipay', NULL, NULL, 164, '2026-01-26 10:55:23', '2026-01-26 10:55:23');
INSERT INTO `consultation_orders` VALUES (162, 'ORD1769396129680742', '8d112df6-b2fc-437d-94d3-7500dc553f34', 'text_consultation', '在线咨询', 39.00, 'pending_payment', 'alipay', NULL, NULL, 165, '2026-01-26 10:55:29', '2026-01-26 10:55:29');
INSERT INTO `consultation_orders` VALUES (163, 'ORD17693961911642898', '8d112df6-b2fc-437d-94d3-7500dc553f34', 'text_consultation', '在线咨询', 39.00, 'pending_payment', 'alipay', NULL, NULL, 166, '2026-01-26 10:56:31', '2026-01-26 10:56:31');
INSERT INTO `consultation_orders` VALUES (164, 'ORD17693962173388247', '8d112df6-b2fc-437d-94d3-7500dc553f34', 'text_consultation', '在线咨询', 39.00, 'paid', 'alipay', NULL, NULL, 167, '2026-01-26 10:56:57', '2026-01-26 12:10:58');
INSERT INTO `consultation_orders` VALUES (165, 'ORD17694012280481027', '8d112df6-b2fc-437d-94d3-7500dc553f34', 'text_consultation', '在线咨询', 39.00, 'pending_payment', 'alipay', NULL, NULL, 168, '2026-01-26 12:20:28', '2026-01-26 12:20:28');
INSERT INTO `consultation_orders` VALUES (166, 'ORD17694114321484071', '8d112df6-b2fc-437d-94d3-7500dc553f34', 'text_consultation', '图文问诊', 39.00, 'pending_payment', 'moke', '2026-01-26 15:10:32', NULL, 170, '2026-01-26 15:10:32', '2026-01-26 15:13:02');
INSERT INTO `consultation_orders` VALUES (167, 'ORD17694119470311163', '8d112df6-b2fc-437d-94d3-7500dc553f34', 'text_consultation', '图文问诊', 39.00, 'paid', 'moke', '2026-01-26 15:19:09', NULL, 171, '2026-01-26 15:19:07', '2026-01-26 15:19:09');
INSERT INTO `consultation_orders` VALUES (168, 'ORD17723447717516531', '8d112df6-b2fc-437d-94d3-7500dc553f34', 'text_consultation', '图文问诊', 39.00, 'paid', 'moke', '2026-03-01 13:59:33', NULL, 172, '2026-03-01 13:59:31', '2026-03-01 13:59:33');
INSERT INTO `consultation_orders` VALUES (169, 'ORD17731535382651160', '8d112df6-b2fc-437d-94d3-7500dc553f34', 'text_consultation', '图文问诊', 39.00, 'paid', 'moke', '2026-03-10 22:39:00', NULL, 173, '2026-03-10 22:38:58', '2026-03-10 22:39:00');
INSERT INTO `consultation_orders` VALUES (170, 'ORD17731554374614459', '8d112df6-b2fc-437d-94d3-7500dc553f34', 'text_consultation', '图文问诊', 39.00, 'paid', 'moke', '2026-03-10 23:10:38', NULL, 174, '2026-03-10 23:10:37', '2026-03-10 23:10:38');
INSERT INTO `consultation_orders` VALUES (171, 'ORD17731593297849446', '8d112df6-b2fc-437d-94d3-7500dc553f34', 'text_consultation', '图文问诊', 39.00, 'paid', 'moke', '2026-03-11 00:15:31', NULL, 175, '2026-03-11 00:15:29', '2026-03-11 00:15:31');
INSERT INTO `consultation_orders` VALUES (172, 'ORD17731936333482157', '8d112df6-b2fc-437d-94d3-7500dc553f34', 'text_consultation', '图文问诊', 39.00, 'paid', 'moke', '2026-03-11 09:47:15', NULL, 176, '2026-03-11 09:47:13', '2026-03-11 09:47:15');
INSERT INTO `consultation_orders` VALUES (173, 'ORD17731961831971043', '8d112df6-b2fc-437d-94d3-7500dc553f34', 'text_consultation', '图文问诊', 39.00, 'paid', 'moke', '2026-03-11 10:29:45', NULL, 177, '2026-03-11 10:29:43', '2026-03-11 10:29:45');
INSERT INTO `consultation_orders` VALUES (174, 'ORD17732171693984749', '8d112df6-b2fc-437d-94d3-7500dc553f34', 'text_consultation', '图文问诊', 39.00, 'paid', 'moke', '2026-03-11 16:19:31', NULL, 178, '2026-03-11 16:19:29', '2026-03-11 16:19:31');
INSERT INTO `consultation_orders` VALUES (175, 'ORD17742329755981698', '8d112df6-b2fc-437d-94d3-7500dc553f34', 'text_consultation', '图文问诊', 39.00, 'paid', 'moke', '2026-03-23 10:29:37', NULL, 179, '2026-03-23 10:29:35', '2026-03-23 10:29:37');
INSERT INTO `consultation_orders` VALUES (176, 'ORD17742352871397418', '8d112df6-b2fc-437d-94d3-7500dc553f34', 'text_consultation', '图文问诊', 39.00, 'paid', 'moke', '2026-03-23 11:08:08', NULL, 180, '2026-03-23 11:08:07', '2026-03-23 11:08:08');
INSERT INTO `consultation_orders` VALUES (177, 'ORD17742361664496943', '8d112df6-b2fc-437d-94d3-7500dc553f34', 'text_consultation', '图文问诊', 39.00, 'paid', 'moke', '2026-03-23 11:22:48', NULL, 181, '2026-03-23 11:22:46', '2026-03-23 11:22:48');
INSERT INTO `consultation_orders` VALUES (178, 'ORD17742371160453113', '8d112df6-b2fc-437d-94d3-7500dc553f34', 'text_consultation', '图文问诊', 39.00, 'paid', 'moke', '2026-03-23 11:38:38', NULL, 182, '2026-03-23 11:38:36', '2026-03-23 11:38:38');

-- ----------------------------
-- Table structure for customer_service_tickets
-- ----------------------------
DROP TABLE IF EXISTS `customer_service_tickets`;
CREATE TABLE `customer_service_tickets`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '关联APP用户',
  `type` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '人工客服' COMMENT '工单类型',
  `title` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `status` enum('待处理','处理中','已解决','已关闭') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '待处理',
  `priority` enum('低','中','高','紧急') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '中',
  `assigned_admin_id` int NULL DEFAULT NULL COMMENT '指派的处理人',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 6 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of customer_service_tickets
-- ----------------------------
INSERT INTO `customer_service_tickets` VALUES (1, 'test_user_001', '咨询', '关于药品用量的咨询', '你好，我想问一下感冒灵颗粒一天吃几次？', '待处理', '中', NULL, '2026-03-01 16:52:05', '2026-03-01 16:52:05');
INSERT INTO `customer_service_tickets` VALUES (2, 'test_user_001', '投诉', '物流配送太慢', '我的药品已经下单3天了还没送到。', '处理中', '高', 2, '2026-03-01 16:52:05', '2026-03-01 21:42:50');
INSERT INTO `customer_service_tickets` VALUES (3, 'test_user_001', '建议', '增加更多科室', '希望增加中医科的在线问诊功能。', '已解决', '低', 2, '2026-03-01 16:52:05', '2026-03-01 21:31:01');
INSERT INTO `customer_service_tickets` VALUES (4, '8d112df6-b2fc-437d-94d3-7500dc553f34', '人工客服', '医生端人工客服申请', '用户在医生端发起人工客服咨询', '已解决', '中', 2, '2026-03-11 00:58:18', '2026-03-11 01:17:45');
INSERT INTO `customer_service_tickets` VALUES (5, '8d112df6-b2fc-437d-94d3-7500dc553f34', '咨询', '用户咨询', '您好，我需要人工客服帮助', '处理中', '中', 2, '2026-03-11 07:45:08', '2026-03-11 07:45:23');

-- ----------------------------
-- Table structure for departments
-- ----------------------------
DROP TABLE IF EXISTS `departments`;
CREATE TABLE `departments`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '科室类别的名称',
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '科室类别的描述',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 6 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '存储医院科室的大类信息' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of departments
-- ----------------------------
INSERT INTO `departments` VALUES (1, '内科', '负责诊断和治疗各种内科疾病', '2025-12-19 10:38:02', '2025-12-19 10:38:02');
INSERT INTO `departments` VALUES (2, '外科', '负责手术及创伤处理等', '2025-12-19 10:38:02', '2025-12-19 10:38:02');
INSERT INTO `departments` VALUES (3, '妇产科', '专注于女性生殖健康、妊娠分娩等', '2025-12-19 10:38:02', '2025-12-19 10:38:02');
INSERT INTO `departments` VALUES (4, '儿科', '专门为儿童提供医疗服务', '2025-12-19 10:38:02', '2025-12-19 10:38:02');
INSERT INTO `departments` VALUES (5, '医技科室', '提供医学检验、影像诊断等辅助服务', '2025-12-19 10:38:02', '2025-12-19 10:38:02');

-- ----------------------------
-- Table structure for doctor_auth
-- ----------------------------
DROP TABLE IF EXISTS `doctor_auth`;
CREATE TABLE `doctor_auth`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键',
  `user_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '申请用户ID',
  `real_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '真实姓名',
  `hospital_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '医院名称',
  `department` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '科室',
  `title` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '职称',
  `certificate_image` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '资格证书图片地址',
  `status` tinyint NOT NULL DEFAULT 0 COMMENT '审核状态：0-待审核，1-审核通过，2-审核不通过',
  `admin_reason` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '审核意见',
  `created_at` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '申请时间',
  `updated_at` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_auth_user_id`(`user_id` ASC) USING BTREE,
  CONSTRAINT `fk_doctor_auth_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB AUTO_INCREMENT = 2 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '医生认证申请表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of doctor_auth
-- ----------------------------
INSERT INTO `doctor_auth` VALUES (1, '8d112df6-b2fc-437d-94d3-7500dc553f34', '张三', '秀屿区医院', '内科', '主任', '13bada36dc5ebe25cf69e56379707d14', 1, NULL, '2026-03-10 23:53:32', '2026-03-11 00:01:26');

-- ----------------------------
-- Table structure for drugorder
-- ----------------------------
DROP TABLE IF EXISTS `drugorder`;
CREATE TABLE `drugorder`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '订单主键ID',
  `user_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '关联用户表的用户ID',
  `order_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '订单号',
  `order_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '下单时间',
  `total_price` decimal(12, 2) NOT NULL COMMENT '订单总金额',
  `phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '下单用户手机号',
  `receiver_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '收货人姓名',
  `city` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '收货城市',
  `district` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '收货区域',
  `street_address` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '收货详细地址',
  `status` tinyint NULL DEFAULT 0 COMMENT '订单状态 (0-待支付, 1-已支付, 2-配送中, 3-已完成, -1-已取消)',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT '记录创建时间',
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '记录更新时间',
  `province` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '收货省',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `order_no`(`order_no` ASC) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE COMMENT '用户ID索引',
  INDEX `idx_order_no`(`order_no` ASC) USING BTREE COMMENT '订单号索引',
  INDEX `idx_order_time`(`order_time` ASC) USING BTREE COMMENT '下单时间索引',
  INDEX `idx_status`(`status` ASC) USING BTREE COMMENT '订单状态索引',
  INDEX `idx_phone`(`phone` ASC) USING BTREE COMMENT '手机号索引',
  INDEX `idx_consignee`(`receiver_name` ASC) USING BTREE COMMENT '收货人姓名索引',
  INDEX `idx_city`(`city` ASC) USING BTREE COMMENT '收货城市索引',
  INDEX `idx_created_at`(`created_at` ASC) USING BTREE COMMENT '创建时间索引',
  CONSTRAINT `fk_drugorder_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE = InnoDB AUTO_INCREMENT = 11 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of drugorder
-- ----------------------------
INSERT INTO `drugorder` VALUES (5, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ORD1769145626747196', '2026-01-23 13:20:31', 118.00, '15260260283', '林微笑', '福州市', '马尾区', '阳光学院西15', -1, '2026-01-23 13:20:31', '2026-01-23 13:24:28', '福建省');
INSERT INTO `drugorder` VALUES (6, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ORD17693921808891112', '2026-01-26 09:49:41', 118.00, '15260260283', '林微笑', '福州市', '马尾区', '阳光学院西15', 0, '2026-01-26 09:49:41', '2026-01-26 09:49:41', '福建省');
INSERT INTO `drugorder` VALUES (7, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ORD17731633294915486', '2026-03-11 01:22:11', 84.00, '15260260283', '林微笑', '福州市', '马尾区', '阳光学院西15', 0, '2026-03-11 01:22:11', '2026-03-11 01:22:11', '福建省');
INSERT INTO `drugorder` VALUES (8, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ORD17731633729867207', '2026-03-11 01:22:54', 84.00, '15260260283', '林微笑', '福州市', '马尾区', '阳光学院西15', 0, '2026-03-11 01:22:54', '2026-03-11 01:22:54', '福建省');
INSERT INTO `drugorder` VALUES (9, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ORD17731634313291303', '2026-03-11 01:23:52', 84.00, '15260260283', '林微笑', '福州市', '马尾区', '阳光学院西15', 0, '2026-03-11 01:23:52', '2026-03-11 01:23:52', '福建省');
INSERT INTO `drugorder` VALUES (10, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ORD17731852120613820', '2026-03-11 07:26:54', 112.00, '15260260283', '林微笑', '福州市', '仓山区', '夏沁苑', 0, '2026-03-11 07:26:54', '2026-03-11 07:26:54', '福建省');

-- ----------------------------
-- Table structure for drugorder_info
-- ----------------------------
DROP TABLE IF EXISTS `drugorder_info`;
CREATE TABLE `drugorder_info`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键',
  `order_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '关联drugOrder表的order_no',
  `drug_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '药品编码',
  `drug_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '' COMMENT '药品名称',
  `num` int NOT NULL DEFAULT 1 COMMENT '购买数量',
  `unit_price` decimal(10, 2) NOT NULL COMMENT '购买时的单价',
  `specification` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '药品单位',
  `image_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '药品图片',
  `comment` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '药品介绍',
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '药品功能',
  `manufacturer` varchar(244) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '生产地址',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_order_no`(`order_no` ASC) USING BTREE COMMENT '订单ID索引',
  INDEX `idx_drug_code`(`drug_code` ASC) USING BTREE COMMENT '药品编码索引',
  INDEX `idx_created_at`(`created_at` ASC) USING BTREE COMMENT '创建时间索引',
  CONSTRAINT `fk_drugorderinfo_order_id` FOREIGN KEY (`order_no`) REFERENCES `drugorder` (`order_no`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB AUTO_INCREMENT = 23 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of drugorder_info
-- ----------------------------
INSERT INTO `drugorder_info` VALUES (13, 'ORD1769145626747196', '43', '连花清瘟胶囊', 3, 15.00, '', 'https://picsum.photos/800/600', '中成药，抗疫', '清瘟解毒，宣肺泄热。用于治疗流行性感冒属热毒袭肺证。', '石家庄以岭药业股份有限公司', '2026-01-23 13:20:31');
INSERT INTO `drugorder_info` VALUES (14, 'ORD1769145626747196', '47', '逍遥丸', 1, 45.00, '', 'https://picsum.photos/800/600', '中成药，疏肝解郁', '疏肝健脾，养血调经。用于肝郁脾虚所致的郁闷不舒、胸胁胀痛、头晕目眩、食欲减退、月经不调。', '北京同仁堂科技发展股份有限公司', '2026-01-23 13:20:31');
INSERT INTO `drugorder_info` VALUES (15, 'ORD1769145626747196', '48', '归脾丸', 1, 28.00, '', 'https://picsum.photos/800/600', '中成药，健脾养血', '益气健脾，养血安神。用于心脾两虚，气短心悸，失眠多梦，头昏头晕，肢倦乏力，食欲不振。', '北京同仁堂科技发展股份有限公司', '2026-01-23 13:20:31');
INSERT INTO `drugorder_info` VALUES (16, 'ORD17693921808891112', '43', '连花清瘟胶囊', 3, 15.00, '', 'https://picsum.photos/800/600', '中成药，抗疫', '清瘟解毒，宣肺泄热。用于治疗流行性感冒属热毒袭肺证。', '石家庄以岭药业股份有限公司', '2026-01-26 09:49:41');
INSERT INTO `drugorder_info` VALUES (17, 'ORD17693921808891112', '47', '逍遥丸', 1, 45.00, '', 'https://picsum.photos/800/600', '中成药，疏肝解郁', '疏肝健脾，养血调经。用于肝郁脾虚所致的郁闷不舒、胸胁胀痛、头晕目眩、食欲减退、月经不调。', '北京同仁堂科技发展股份有限公司', '2026-01-26 09:49:41');
INSERT INTO `drugorder_info` VALUES (18, 'ORD17693921808891112', '48', '归脾丸', 1, 28.00, '', 'https://picsum.photos/800/600', '中成药，健脾养血', '益气健脾，养血安神。用于心脾两虚，气短心悸，失眠多梦，头昏头晕，肢倦乏力，食欲不振。', '北京同仁堂科技发展股份有限公司', '2026-01-26 09:49:41');
INSERT INTO `drugorder_info` VALUES (19, 'ORD17731633294915486', '48', '归脾丸', 3, 28.00, '', 'https://picsum.photos/800/600', '中成药，健脾养血', '益气健脾，养血安神。用于心脾两虚，气短心悸，失眠多梦，头昏头晕，肢倦乏力，食欲不振。', '北京同仁堂科技发展股份有限公司', '2026-03-11 01:22:11');
INSERT INTO `drugorder_info` VALUES (20, 'ORD17731633729867207', '48', '归脾丸', 3, 28.00, '', 'https://picsum.photos/800/600', '中成药，健脾养血', '益气健脾，养血安神。用于心脾两虚，气短心悸，失眠多梦，头昏头晕，肢倦乏力，食欲不振。', '北京同仁堂科技发展股份有限公司', '2026-03-11 01:22:54');
INSERT INTO `drugorder_info` VALUES (21, 'ORD17731634313291303', '48', '归脾丸', 3, 28.00, '', 'https://picsum.photos/800/600', '中成药，健脾养血', '益气健脾，养血安神。用于心脾两虚，气短心悸，失眠多梦，头昏头晕，肢倦乏力，食欲不振。', '北京同仁堂科技发展股份有限公司', '2026-03-11 01:23:52');
INSERT INTO `drugorder_info` VALUES (22, 'ORD17731852120613820', '48', '归脾丸', 4, 28.00, '', 'https://picsum.photos/800/600', '中成药，健脾养血', '益气健脾，养血安神。用于心脾两虚，气短心悸，失眠多梦，头昏头晕，肢倦乏力，食欲不振。', '北京同仁堂科技发展股份有限公司', '2026-03-11 07:26:54');

-- ----------------------------
-- Table structure for familyfiles
-- ----------------------------
DROP TABLE IF EXISTS `familyfiles`;
CREATE TABLE `familyfiles`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键',
  `user_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '所属用户ID（哪个用户添加的这个家庭成员）',
  `real_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '家庭成员真实姓名',
  `birthday` date NULL DEFAULT NULL COMMENT '出生日期',
  `gender` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '0' COMMENT '0-未设置，1-男，2-女',
  `id_card` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '身份证号码',
  `id_card_encryp` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '加密身份证号码',
  `created_at` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_user_id_card`(`user_id` ASC, `id_card_encryp` ASC) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_id_card_hash`(`id_card_encryp` ASC) USING BTREE,
  CONSTRAINT `familyfiles_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB AUTO_INCREMENT = 6 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '家庭成员档案表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of familyfiles
-- ----------------------------
INSERT INTO `familyfiles` VALUES (4, '8d112df6-b2fc-437d-94d3-7500dc553f34', '林笑笑', '2000-01-01', '1', 'U2FsdGVkX19i2wqI72P4NopDIUE8IFygUM8NYGPoosFuTX09RMnGdpAIKWggUud9', 'U2FsdGVkX19i2wqI72P4NopDIUE8IFygUM8NYGPoosFuTX09RMnGdpAIKWggUud9', '2025-12-09 20:26:24', '2026-01-22 10:43:03');
INSERT INTO `familyfiles` VALUES (5, '8d112df6-b2fc-437d-94d3-7500dc553f34', '林笑微', '2000-01-01', '2', 'U2FsdGVkX19cwSgTeqw/tGn/bNHG6SI2pbxwuvY+IeC476gZs8bOdrWfpeKDlZa8', 'U2FsdGVkX19cwSgTeqw/tGn/bNHG6SI2pbxwuvY+IeC476gZs8bOdrWfpeKDlZa8', '2025-12-19 12:41:39', '2025-12-19 12:41:39');

-- ----------------------------
-- Table structure for health_basic_info
-- ----------------------------
DROP TABLE IF EXISTS `health_basic_info`;
CREATE TABLE `health_basic_info`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `patient_id` int NOT NULL,
  `height` decimal(5, 2) NULL DEFAULT NULL COMMENT '身高(cm)',
  `weight` decimal(5, 2) NULL DEFAULT NULL COMMENT '体重(kg)',
  `blood_type` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '血型',
  `allergy_history` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '过敏史',
  `past_medical_history` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '既往病史',
  `family_history` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '家族病史',
  `surgery_history` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '手术史',
  `blood_pressure_sys` int NULL DEFAULT NULL COMMENT '收缩压(mmHg)',
  `blood_pressure_dia` int NULL DEFAULT NULL COMMENT '舒张压(mmHg)',
  `blood_sugar_fasting` decimal(5, 2) NULL DEFAULT NULL COMMENT '空腹血糖(mmol/L)',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `idx_patient_id`(`patient_id` ASC) USING BTREE,
  CONSTRAINT `fk_patient_id` FOREIGN KEY (`patient_id`) REFERENCES `familyfiles` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '健康基本信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of health_basic_info
-- ----------------------------

-- ----------------------------
-- Table structure for medication_records
-- ----------------------------
DROP TABLE IF EXISTS `medication_records`;
CREATE TABLE `medication_records`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `patient_id` int NOT NULL,
  `drug_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '药品名称',
  `dosage` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '剂量',
  `usage_method` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '用法',
  `start_time` date NULL DEFAULT NULL COMMENT '开始时间',
  `end_time` date NULL DEFAULT NULL COMMENT '结束时间',
  `adverse_reactions` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '不良反应',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `fk_medication_patient_id`(`patient_id` ASC) USING BTREE,
  CONSTRAINT `fk_medication_patient_id` FOREIGN KEY (`patient_id`) REFERENCES `familyfiles` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '既往用药记录表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of medication_records
-- ----------------------------

-- ----------------------------
-- Table structure for medicine_prices_stocks
-- ----------------------------
DROP TABLE IF EXISTS `medicine_prices_stocks`;
CREATE TABLE `medicine_prices_stocks`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '库存价格记录唯一标识',
  `medicine_id` int NOT NULL COMMENT '关联药品ID，外键关联 medicines.id',
  `stock_quantity` int NOT NULL DEFAULT 0 COMMENT '当前库存数量',
  `price` decimal(10, 2) NOT NULL COMMENT '当前单价 (精确到分)',
  `min_stock_threshold` int NULL DEFAULT 0 COMMENT '最低库存预警阈值 (可选)',
  `comment` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '备注信息',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间戳',
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间戳 (库存或价格变化时更新)',
  `supplier_id` int NULL DEFAULT NULL COMMENT '关联供应商ID',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `medicine_id`(`medicine_id` ASC) USING BTREE,
  CONSTRAINT `medicine_prices_stocks_ibfk_1` FOREIGN KEY (`medicine_id`) REFERENCES `medicines` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 49 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '药品库存与价格表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of medicine_prices_stocks
-- ----------------------------
INSERT INTO `medicine_prices_stocks` VALUES (1, 1, 100, 15.80, 10, '库存充足', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (2, 2, 250, 22.50, 20, '热销中', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (3, 3, 180, 8.90, 15, '基础解热镇痛', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (4, 4, 75, 45.00, 5, '抗生素需处方', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (5, 5, 120, 28.00, 10, '胃病常用药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (6, 6, 90, 35.00, 8, '降压药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (7, 7, 110, 42.00, 10, '降压药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (8, 8, 60, 38.00, 5, '糖尿病用药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (9, 9, 130, 48.00, 12, '降脂药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (10, 10, 200, 65.00, 15, '抗血栓', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (11, 11, 85, 33.00, 7, '复方降压', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (12, 12, 95, 40.00, 9, '降压药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (13, 13, 70, 30.00, 6, '胃病用药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (14, 14, 150, 18.00, 10, '抗菌药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (15, 15, 300, 12.50, 20, '止泻药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (16, 16, 40, 150.00, 2, '精神类药物', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (17, 17, 55, 25.00, 5, '抗癫痫药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (18, 18, 160, 15.00, 10, '促消化', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (19, 19, 88, 29.00, 8, '胃病用药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (20, 20, 400, 5.50, 30, '抗厌氧菌', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (21, 21, 115, 32.00, 10, '抗生素', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (22, 22, 105, 27.00, 8, '抗生素', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (23, 23, 35, 180.00, 2, '精神类药物', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (24, 24, 45, 120.00, 3, '精神类药物', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (25, 25, 78, 35.00, 6, '降糖药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (26, 26, 65, 52.00, 5, '复方降糖', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (27, 27, 125, 45.00, 10, '哮喘用药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (28, 28, 80, 180.00, 5, '哮喘控制', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (29, 29, 140, 28.00, 12, '抗过敏', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (30, 30, 170, 18.00, 15, '抗过敏', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (31, 31, 220, 8.50, 18, '抗过敏', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (32, 32, 500, 3.00, 40, '补充维生素', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (33, 33, 480, 2.50, 35, '补充维生素', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (34, 34, 400, 5.00, 30, '补充维生素', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (35, 35, 200, 12.00, 10, '备孕用药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (36, 36, 180, 25.00, 15, '补钙剂', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (37, 37, 90, 40.00, 8, '护肝药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (38, 38, 30, 350.00, 2, '抗乙肝', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (39, 39, 45, 280.00, 3, '抗乙肝', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (40, 40, 60, 180.00, 4, '抗乙肝', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (41, 41, 100, 75.00, 8, '抗流感', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (42, 42, 350, 28.00, 25, '中成药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (43, 43, 420, 15.00, 30, '中成药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (44, 44, 380, 12.00, 25, '中成药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (45, 45, 300, 22.00, 20, '中成药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (46, 46, 320, 20.00, 20, '中成药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (47, 47, 280, 45.00, 18, '中成药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);
INSERT INTO `medicine_prices_stocks` VALUES (48, 48, 190, 28.00, 15, '中成药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL);

-- ----------------------------
-- Table structure for medicine_stock_records
-- ----------------------------
DROP TABLE IF EXISTS `medicine_stock_records`;
CREATE TABLE `medicine_stock_records`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `medicine_id` int NOT NULL COMMENT '药品ID',
  `change_type` enum('IN','OUT') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '变更类型：IN 入库，OUT 出库',
  `change_quantity` int NOT NULL COMMENT '变更数量',
  `before_stock` int NOT NULL COMMENT '变更前库存',
  `after_stock` int NOT NULL COMMENT '变更后库存',
  `source_type` enum('manual','purchase','return','dispense','damage','adjustment') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'manual' COMMENT '来源类型',
  `biz_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '业务单号',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '备注',
  `operator_admin_id` int NULL DEFAULT NULL COMMENT '操作管理员ID',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_medicine_id`(`medicine_id` ASC) USING BTREE,
  INDEX `idx_change_type`(`change_type` ASC) USING BTREE,
  INDEX `idx_created_at`(`created_at` ASC) USING BTREE,
  INDEX `idx_operator_admin_id`(`operator_admin_id` ASC) USING BTREE,
  CONSTRAINT `fk_medicine_stock_records_admin` FOREIGN KEY (`operator_admin_id`) REFERENCES `admin_users` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT,
  CONSTRAINT `fk_medicine_stock_records_medicine` FOREIGN KEY (`medicine_id`) REFERENCES `medicines` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '药品出入库流水表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of medicine_stock_records
-- ----------------------------

-- ----------------------------
-- Table structure for medicines
-- ----------------------------
DROP TABLE IF EXISTS `medicines`;
CREATE TABLE `medicines`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '药品唯一标识',
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '药品名称',
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '药品详细描述',
  `manufacturer` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '生产厂家',
  `specification` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '规格 (e.g., \"10mg x 10片\")',
  `unit` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '单位 (e.g., \"盒\", \"瓶\", \"支\")',
  `image_url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '药品图片 URL',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '药品状态 (1=上架, 0=下架, 2=售罄)',
  `comment` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '备注信息',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间戳',
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间戳 (记录基本信息变更)',
  `contraindications` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '禁忌信息',
  `audit_status` tinyint NULL DEFAULT 1 COMMENT '审核状态: 0-待审, 1-过审, 2-驳回',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 49 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '药品信息主表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of medicines
-- ----------------------------
INSERT INTO `medicines` VALUES (1, '阿司匹林肠溶片', '用于缓解轻度至中度疼痛如头痛、牙痛、神经痛、肌肉痛及月经痛，也用于感冒和流感等退热。', '拜耳医药保健有限公司', '100mg*30片/盒', '盒', 'https://picsum.photos/800/600', 1, '经典解热镇痛药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (2, '布洛芬缓释胶囊', '用于缓解各种慢性关节炎的急性发作或持续性的关节肿痛症状，无活动性消化道溃疡的成人患者。', '中美天津史克制药有限公司', '0.3g*20粒/盒', '盒', 'https://picsum.photos/800/600', 1, '非甾体抗炎药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (3, '对乙酰氨基酚片', '用于普通感冒或流行性感冒引起的发热，也用于缓解轻至中度疼痛如头痛、关节痛、偏头痛、牙痛、肌肉痛、神经痛、痛经。', '西安杨森制药有限公司', '0.5g*10片/板', '盒', 'https://picsum.photos/800/600', 1, '儿童也可使用', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (4, '头孢克肟胶囊', '本品适用于敏感菌所致的咽炎、扁桃体炎、支气管炎、肺炎、中耳炎、副鼻窦炎、尿路感染、肾盂肾炎、膀胱炎、淋球菌性尿道炎、胆囊炎、胆管炎。', '第一三共制药(上海)有限公司', '50mg*12粒/盒', '盒', 'https://picsum.photos/800/600', 1, '广谱抗生素', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (5, '奥美拉唑肠溶胶囊', '适用于胃溃疡、十二指肠溃疡、应激性溃疡、反流性食管炎和卓-艾综合征（胃泌素瘤）。', '阿斯利康制药有限公司', '20mg*14粒/盒', '盒', 'https://picsum.photos/800/600', 1, '质子泵抑制剂', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (6, '硝苯地平控释片', '高血压、慢性稳定型心绞痛（劳累性心绞痛）。', '拜耳医药保健有限公司', '30mg*7片/盒', '盒', 'https://picsum.photos/800/600', 1, '钙离子拮抗剂', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (7, '缬沙坦胶囊', '治疗轻、中度原发性高血压。', '诺华制药有限公司', '80mg*7粒/盒', '盒', 'https://picsum.photos/800/600', 1, '血管紧张素II受体拮抗剂', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (8, '格列齐特缓释片', '用于2型糖尿病。', '施维雅(天津)制药有限公司', '30mg*30片/盒', '盒', 'https://picsum.photos/800/600', 1, '降糖药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (9, '阿托伐他汀钙片', '高胆固醇血症和冠心病。', '辉瑞制药有限公司', '20mg*7片/盒', '盒', 'https://picsum.photos/800/600', 1, '调血脂药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (10, '氯吡格雷硫酸氢盐片', '预防动脉粥样硬化血栓形成事件。', '赛诺菲(北京)制药有限公司', '75mg*7片/盒', '盒', 'https://picsum.photos/800/600', 1, '抗血小板药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (11, '氨氯地平贝那普利片', '用于治疗高血压。', '辉瑞制药有限公司', '5mg*7片/盒', '盒', 'https://picsum.photos/800/600', 1, '复方降压药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (12, '厄贝沙坦片', '用于治疗原发性高血压。', '赛诺菲(杭州)制药有限公司', '0.15g*7片/盒', '盒', 'https://picsum.photos/800/600', 1, 'ARB类降压药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (13, '泮托拉唑钠肠溶胶囊', '适用于十二指肠溃疡、胃溃疡、中重度反流性食管炎和幽门螺杆菌感染的治疗。', '武汉远大制药集团', '40mg*7粒/盒', '盒', 'https://picsum.photos/800/600', 1, '另一种PPI', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (14, '左氧氟沙星片', '用于治疗敏感菌株引起的感染，如呼吸道感染、泌尿生殖道感染、皮肤软组织感染等。', '扬子江药业集团', '0.1g*6片/盒', '盒', 'https://picsum.photos/800/600', 1, '喹诺酮类抗菌药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (15, '蒙脱石散', '成人及儿童急、慢性腹泻。', '博福-益普生(天津)制药有限公司', '3g*10袋/盒', '盒', 'https://picsum.photos/800/600', 1, '止泻药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (16, '奥氮平片', '精神分裂症。', '礼来苏州制药有限公司', '5mg*28片/盒', '盒', 'https://picsum.photos/800/600', 1, '抗精神病药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (17, '丙戊酸钠缓释片', '癫痫、躁狂症。', '常州四药制药有限公司', '0.5g*30片/盒', '盒', 'https://picsum.photos/800/600', 1, '抗癫痫药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (18, '多潘立酮片', '由胃排空延缓、胃食道反流、食道炎引起的消化不良症状。', '西安杨森制药有限公司', '10mg*30片/盒', '盒', 'https://picsum.photos/800/600', 1, '促胃肠动力药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (19, '雷贝拉唑钠肠溶片', '用于胃溃疡、十二指肠溃疡、吻合口溃疡、反流性食管炎、卓-艾综合征。', '重庆华邦制药有限公司', '10mg*7片/盒', '盒', 'https://picsum.photos/800/600', 1, '新一代PPI', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (20, '甲硝唑片', '用于治疗肠道和肠外阿米巴病、阴道滴虫病、小袋虫病、贾第虫病等。', '山东鲁抗医药股份有限公司', '0.2g*100片/瓶', '瓶', 'https://picsum.photos/800/600', 1, '抗厌氧菌药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (21, '阿奇霉素分散片', '用于敏感细菌所引起的感染：支气管炎、肺炎等下呼吸道感染；皮肤和软组织感染等。', '浙江亚太药业股份有限公司', '0.25g*6片/盒', '盒', 'https://picsum.photos/800/600', 1, '大环内酯类抗生素', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (22, '罗红霉素胶囊', '适用于敏感菌株引起的感染，如上呼吸道感染、下呼吸道感染、皮肤及软组织感染等。', '丽珠集团丽珠制药厂', '150mg*12粒/盒', '盒', 'https://picsum.photos/800/600', 1, '大环内酯类抗生素', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (23, '利培酮片', '用于治疗急性和慢性精神分裂症以及其它各种精神病性状态的明显的阳性症状和阴性症状。', '西安杨森制药有限公司', '1mg*20片/盒', '盒', 'https://picsum.photos/800/600', 1, '抗精神病药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (24, '富马酸喹硫平片', '精神分裂症和双相情感障碍的抑郁发作。', '阿斯利康制药有限公司', '25mg*60片/盒', '盒', 'https://picsum.photos/800/600', 1, '抗精神病药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (25, '阿卡波糖片', '配合饮食控制治疗2型糖尿病。', '拜耳医药保健有限公司', '50mg*30片/盒', '盒', 'https://picsum.photos/800/600', 1, 'α-葡萄糖苷酶抑制剂', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (26, '二甲双胍格列齐特胶囊', '用于治疗2型糖尿病。', '施维雅(天津)制药有限公司', '每粒含二甲双胍0.25g与格列齐特40mg*30粒/盒', '盒', 'https://picsum.photos/800/600', 1, '复方降糖药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (27, '沙丁胺醇气雾剂', '适用于支气管哮喘、慢性喘息性支气管炎、阻塞性肺气肿和慢性支气管炎等。', '葛兰素史克(中国)投资有限公司', '100μg*200喷/瓶', '瓶', 'https://picsum.photos/800/600', 1, '支气管扩张剂', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (28, '布地奈德福莫特罗粉吸入剂', '适用于需要联合应用吸入皮质激素和长效β2-受体激动剂的哮喘患者的常规治疗。', '阿斯利康制药有限公司', '160μg/4.5μg*60吸/盒', '盒', 'https://picsum.photos/800/600', 1, '哮喘控制药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (29, '孟鲁司特钠片', '本品适用于成人和1岁以上儿童哮喘的预防和长期治疗。', '默沙东(中国)投资有限公司', '10mg*5片/盒', '盒', 'https://picsum.photos/800/600', 1, '白三烯受体拮抗剂', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (30, '马来酸氯苯那敏片', '本品适用于过敏性鼻炎、血管舒缩性鼻炎、过敏性结膜炎、荨麻疹、枯草热等。', '天津金耀药业有限公司', '4mg*100片/瓶', '瓶', 'https://picsum.photos/800/600', 1, '抗组胺药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (31, '西替利嗪片', '季节性过敏性鼻炎、常年性过敏性鼻炎、过敏性结膜炎及过敏性荨麻疹。', '西安杨森制药有限公司', '10mg*12片/盒', '盒', 'https://picsum.photos/800/600', 1, '第二代抗组胺药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (32, '氯雷他定片', '用于缓解过敏性鼻炎有关的症状，如喷嚏、流涕、鼻痒、鼻塞以及眼部痒及烧灼感。', '拜耳医药保健有限公司', '10mg*6片/盒', '盒', 'https://picsum.photos/800/600', 1, '长效抗组胺药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (33, '维生素C片', '用于预防和治疗坏血病，也可用于各种急慢性传染性疾病及紫癜等辅助治疗。', '东北制药集团沈阳第一制药有限公司', '0.1g*100片/瓶', '瓶', 'https://picsum.photos/800/600', 1, '补充维生素C', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (34, '维生素B1片', '用于预防和治疗维生素B1缺乏症，如脚气病、神经炎等。', '东北制药集团沈阳第一制药有限公司', '10mg*100片/瓶', '瓶', 'https://picsum.photos/800/600', 1, '补充维生素B1', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (35, '复合维生素B片', '用于防治B族维生素缺乏所致的各种疾病。', '哈药集团制药总厂', '复方*100片/瓶', '瓶', 'https://picsum.photos/800/600', 1, '补充B族维生素', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (36, '叶酸片', '用于预防胎儿先天性神经管畸形。', '北大医药股份有限公司', '0.4mg*31片/盒', '盒', 'https://picsum.photos/800/600', 1, '备孕/孕期用药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (37, '碳酸钙D3片', '用于妊娠和哺乳期妇女、老年人、儿童钙的补充。', '惠氏制药有限公司', '每片含碳酸钙0.6g与维生素D3 125IU*30片/盒', '盒', 'https://picsum.photos/800/600', 1, '补钙剂', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (38, '甘草酸二铵肠溶胶囊', '本品适用于伴有谷丙转氨酶升高的急、慢性肝炎的治疗。', '正大天晴药业集团股份有限公司', '50mg*30粒/盒', '盒', 'https://picsum.photos/800/600', 1, '护肝药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (39, '恩替卡韦分散片', '本品适用于病毒复制活跃，血清转氨酶ALT持续升高或肝脏组织学显示有活动性病变的慢性成人乙型肝炎的治疗。', '中美上海施贵宝制药有限公司', '0.5mg*7片/盒', '盒', 'https://picsum.photos/800/600', 1, '抗乙肝病毒药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (40, '替比夫定片', '用于有病毒复制证据以及有血清ALT或AST持续升高或肝组织活动性病变证据的慢性乙型肝炎成人患者的治疗。', '北京诺华制药有限公司', '600mg*7片/盒', '盒', 'https://picsum.photos/800/600', 1, '抗乙肝病毒药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (41, '拉米夫定片', '用于慢性乙型肝炎的治疗。', '葛兰素史克(中国)投资有限公司', '100mg*14片/盒', '盒', 'https://picsum.photos/800/600', 1, '抗乙肝病毒药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (42, '磷酸奥司他韦颗粒', '用于成人和1岁及1岁以上儿童的甲型和乙型流感的治疗。', '宜昌长江药业有限公司', '15mg(以奥司他韦计)*10袋/盒', '盒', 'https://picsum.photos/800/600', 1, '抗流感病毒药', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (43, '连花清瘟胶囊', '清瘟解毒，宣肺泄热。用于治疗流行性感冒属热毒袭肺证。', '石家庄以岭药业股份有限公司', '0.35g*48粒/盒', '盒', 'https://picsum.photos/800/600', 1, '中成药，抗疫', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (44, '板蓝根颗粒', '清热解毒，凉血利咽。用于肺胃热盛所致的咽喉肿痛、口咽干燥。', '广州白云山中一药业有限公司', '10g*20袋/盒', '盒', 'https://picsum.photos/800/600', 1, '中成药，清热解毒', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (45, '牛黄解毒片', '清热解毒。用于火热内盛，咽喉肿痛，牙龈肿痛，口舌生疮，目赤肿痛。', '广州白云山中一药业有限公司', '0.3g*10片*2板/盒', '盒', 'https://picsum.photos/800/600', 1, '中成药，清热解毒', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (46, '六味地黄丸', '滋阴补肾。用于肾阴亏损，头晕耳鸣，腰膝酸软，骨蒸潮热，盗汗遗精。', '北京同仁堂科技发展股份有限公司', '6g*10丸/盒', '盒', 'https://picsum.photos/800/600', 1, '中成药，滋补肾阴', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (47, '逍遥丸', '疏肝健脾，养血调经。用于肝郁脾虚所致的郁闷不舒、胸胁胀痛、头晕目眩、食欲减退、月经不调。', '北京同仁堂科技发展股份有限公司', '6g*10丸/盒', '盒', 'https://picsum.photos/800/600', 1, '中成药，疏肝解郁', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);
INSERT INTO `medicines` VALUES (48, '归脾丸', '益气健脾，养血安神。用于心脾两虚，气短心悸，失眠多梦，头昏头晕，肢倦乏力，食欲不振。', '北京同仁堂科技发展股份有限公司', '6g*10丸/盒', '盒', 'https://picsum.photos/800/600', 1, '中成药，健脾养血', '2026-01-13 14:15:52', '2026-01-13 14:15:52', NULL, 1);

-- ----------------------------
-- Table structure for permissions
-- ----------------------------
DROP TABLE IF EXISTS `permissions`;
CREATE TABLE `permissions`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `perm_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '权限名',
  `perm_code` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '权限编码 (如: drug:edit)',
  `parent_id` int NULL DEFAULT 0,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `perm_code`(`perm_code` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of permissions
-- ----------------------------

-- ----------------------------
-- Table structure for prescription_items
-- ----------------------------
DROP TABLE IF EXISTS `prescription_items`;
CREATE TABLE `prescription_items`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `prescription_id` int NOT NULL COMMENT '关联处方ID',
  `medicine_id` int NOT NULL COMMENT '关联药品ID',
  `quantity` int NOT NULL DEFAULT 1 COMMENT '数量',
  `dosage` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '用药剂量，如：1片',
  `usage_method` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '用法，如：每日三次，饭后服用',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_prescription_id`(`prescription_id` ASC) USING BTREE,
  CONSTRAINT `prescription_items_ibfk_1` FOREIGN KEY (`prescription_id`) REFERENCES `prescriptions` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '处方药品明细表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of prescription_items
-- ----------------------------

-- ----------------------------
-- Table structure for prescriptions
-- ----------------------------
DROP TABLE IF EXISTS `prescriptions`;
CREATE TABLE `prescriptions`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `prescription_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '处方编号',
  `order_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '关联的问诊订单号',
  `patient_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '患者ID',
  `doctor_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '医生ID',
  `status` tinyint NULL DEFAULT 0 COMMENT '状态：0-未支付, 1-已支付, 2-已失效',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `prescription_no`(`prescription_no` ASC) USING BTREE,
  INDEX `idx_order_no`(`order_no` ASC) USING BTREE,
  INDEX `idx_patient_id`(`patient_id` ASC) USING BTREE,
  INDEX `idx_doctor_id`(`doctor_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '处方信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of prescriptions
-- ----------------------------

-- ----------------------------
-- Table structure for role_permissions
-- ----------------------------
DROP TABLE IF EXISTS `role_permissions`;
CREATE TABLE `role_permissions`  (
  `role_id` int NOT NULL,
  `permission_id` int NOT NULL,
  PRIMARY KEY (`role_id`, `permission_id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of role_permissions
-- ----------------------------

-- ----------------------------
-- Table structure for roles
-- ----------------------------
DROP TABLE IF EXISTS `roles`;
CREATE TABLE `roles`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `role_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '角色名称(如:超级管理员, 药师)',
  `role_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '角色编码',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `role_code`(`role_code` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of roles
-- ----------------------------

-- ----------------------------
-- Table structure for sub_departments
-- ----------------------------
DROP TABLE IF EXISTS `sub_departments`;
CREATE TABLE `sub_departments`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `department_id` int NOT NULL COMMENT '所属科室类别的ID',
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '子科室的名称',
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '子科室的描述',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `fk_sub_dept_to_dept`(`department_id` ASC) USING BTREE,
  CONSTRAINT `fk_sub_dept_to_dept` FOREIGN KEY (`department_id`) REFERENCES `departments` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB AUTO_INCREMENT = 18 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '存储医院的具体科室信息，并关联到 departments 表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sub_departments
-- ----------------------------
INSERT INTO `sub_departments` VALUES (1, 1, '心血管内科', '诊治心脏与血管相关疾病', '2025-12-19 10:38:02', '2025-12-19 10:38:02');
INSERT INTO `sub_departments` VALUES (2, 1, '呼吸内科', '诊治肺部及呼吸道疾病', '2025-12-19 10:38:02', '2025-12-19 10:38:02');
INSERT INTO `sub_departments` VALUES (3, 1, '消化内科', '诊治食管、胃、肠、肝胆胰等消化系统疾病', '2025-12-19 10:38:02', '2025-12-19 10:38:02');
INSERT INTO `sub_departments` VALUES (4, 1, '内分泌科', '诊治糖尿病、甲状腺疾病等内分泌代谢病', '2025-12-19 10:38:02', '2025-12-19 10:38:02');
INSERT INTO `sub_departments` VALUES (5, 1, '肾内科', '诊治肾脏疾病', '2025-12-19 10:38:02', '2025-12-19 10:38:02');
INSERT INTO `sub_departments` VALUES (6, 1, '神经内科', '诊治脑、脊髓及周围神经系统疾病', '2025-12-19 10:38:02', '2025-12-19 10:38:02');
INSERT INTO `sub_departments` VALUES (7, 2, '普通外科', '进行常规的腹部、甲状腺、乳腺等手术', '2025-12-19 10:38:02', '2025-12-19 10:38:02');
INSERT INTO `sub_departments` VALUES (8, 2, '骨科', '诊治骨折、关节疾病、脊柱疾病等', '2025-12-19 10:38:02', '2025-12-19 10:38:02');
INSERT INTO `sub_departments` VALUES (9, 2, '心胸外科', '进行心脏、胸部手术', '2025-12-19 10:38:02', '2025-12-19 10:38:02');
INSERT INTO `sub_departments` VALUES (10, 2, '神经外科', '进行脑部、脊髓手术', '2025-12-19 10:38:02', '2025-12-19 10:38:02');
INSERT INTO `sub_departments` VALUES (11, 3, '妇科', '诊治女性生殖器官疾病', '2025-12-19 10:38:02', '2025-12-19 10:38:02');
INSERT INTO `sub_departments` VALUES (12, 3, '产科', '负责孕期保健、分娩及产后护理', '2025-12-19 10:38:02', '2025-12-19 10:38:02');
INSERT INTO `sub_departments` VALUES (13, 4, '小儿内科', '诊治儿童常见病、多发病', '2025-12-19 10:38:02', '2025-12-19 10:38:02');
INSERT INTO `sub_departments` VALUES (14, 4, '新生儿科', '专门负责新生儿的医疗护理', '2025-12-19 10:38:02', '2025-12-19 10:38:02');
INSERT INTO `sub_departments` VALUES (15, 5, '放射科', '进行X光、CT、MRI等影像学检查', '2025-12-19 10:38:02', '2025-12-19 10:38:02');
INSERT INTO `sub_departments` VALUES (16, 5, '检验科', '进行血液、尿液等各种医学检验', '2025-12-19 10:38:02', '2025-12-19 10:38:02');
INSERT INTO `sub_departments` VALUES (17, 5, '药剂科', '负责药品的调配与管理', '2025-12-19 10:38:02', '2025-12-19 10:38:02');

-- ----------------------------
-- Table structure for ticket_messages
-- ----------------------------
DROP TABLE IF EXISTS `ticket_messages`;
CREATE TABLE `ticket_messages`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `ticket_id` int NOT NULL COMMENT '关联工单ID',
  `sender_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '发送者ID (管理员ID或用户ID)',
  `sender_type` enum('USER','ADMIN') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '发送者类型',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '消息内容',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_ticket_id`(`ticket_id` ASC) USING BTREE,
  INDEX `idx_created_at`(`created_at` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 9 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of ticket_messages
-- ----------------------------
INSERT INTO `ticket_messages` VALUES (1, 3, '2', 'ADMIN', '什么情况', '2026-03-01 16:59:37');
INSERT INTO `ticket_messages` VALUES (2, 3, '2', 'ADMIN', '666', '2026-03-01 21:02:30');
INSERT INTO `ticket_messages` VALUES (3, 3, '2', 'ADMIN', '🤣怎么样', '2026-03-01 21:22:43');
INSERT INTO `ticket_messages` VALUES (4, 3, '0', 'ADMIN', '本次会话已结束，感谢您的咨询。', '2026-03-01 21:31:01');
INSERT INTO `ticket_messages` VALUES (5, 4, '2', 'ADMIN', '123', '2026-03-11 00:58:38');
INSERT INTO `ticket_messages` VALUES (6, 4, '0', 'ADMIN', '本次会话已结束，感谢您的咨询。', '2026-03-11 01:17:45');
INSERT INTO `ticket_messages` VALUES (7, 5, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'USER', 'qwe', '2026-03-11 07:45:29');
INSERT INTO `ticket_messages` VALUES (8, 5, '2', 'ADMIN', 'qwe', '2026-03-11 07:45:37');

-- ----------------------------
-- Table structure for user_address
-- ----------------------------
DROP TABLE IF EXISTS `user_address`;
CREATE TABLE `user_address`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '所属用户ID，关联users表的user_id',
  `receiver_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '收货人姓名',
  `phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '收货人手机号，支持国际格式',
  `country` varchar(2) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT 'CN' COMMENT '国家代码，ISO 3166-1 alpha-2格式，默认中国',
  `province` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '省份/自治区/直辖市',
  `city` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '城市',
  `district` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '区/县',
  `street_address` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '详细地址，包含街道、门牌号等信息',
  `postal_code` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '邮政编码，国内6位，国际最长20位',
  `is_default` tinyint(1) NULL DEFAULT 0 COMMENT '是否为默认地址：true-是，false-否',
  `created_at` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '记录创建时间',
  `updated_at` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '记录最后修改时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE COMMENT '按用户ID查询地址的索引',
  INDEX `idx_user_default`(`user_id` ASC, `is_default` ASC) USING BTREE COMMENT '查询用户默认地址的联合索引',
  CONSTRAINT `user_address_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB AUTO_INCREMENT = 4 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '用户收货地址表，存储用户的配送地址信息' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of user_address
-- ----------------------------
INSERT INTO `user_address` VALUES (1, '8d112df6-b2fc-437d-94d3-7500dc553f34', '林微笑', '15260260283', 'CN', '福建省', '福州市', '马尾区', '阳光学院西15', NULL, 0, '2025-12-16 16:41:05', '2025-12-17 19:47:53');
INSERT INTO `user_address` VALUES (3, '8d112df6-b2fc-437d-94d3-7500dc553f34', '林微笑', '15260260283', 'CN', '福建省', '福州市', '仓山区', '夏沁苑', NULL, 0, '2026-01-22 11:22:52', '2026-01-22 11:22:52');

-- ----------------------------
-- Table structure for user_follow
-- ----------------------------
DROP TABLE IF EXISTS `user_follow`;
CREATE TABLE `user_follow`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键，唯一标识每一条关注关系',
  `follower_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '关注者ID (发起关注的用户)',
  `followed_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '被关注者ID (被别人关注的用户)',
  `created_at` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '关注关系建立的时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_follower_followed`(`follower_id` ASC, `followed_id` ASC) USING BTREE,
  INDEX `idx_follower_id`(`follower_id` ASC) USING BTREE,
  INDEX `idx_followed_id`(`followed_id` ASC) USING BTREE,
  CONSTRAINT `fk_follow_followed` FOREIGN KEY (`followed_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_follow_follower` FOREIGN KEY (`follower_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB AUTO_INCREMENT = 36 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '用户关注关系表，存储用户之间的关注信息' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of user_follow
-- ----------------------------
INSERT INTO `user_follow` VALUES (30, 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '8d112df6-b2fc-437d-94d3-7500dc553f34', '2026-02-28 22:48:55');
INSERT INTO `user_follow` VALUES (35, '8d112df6-b2fc-437d-94d3-7500dc553f34', 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', '2026-03-11 10:25:58');

-- ----------------------------
-- Table structure for users
-- ----------------------------
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键',
  `account` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '账号',
  `username` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `password` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '密码',
  `salt` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '随机盐',
  `email` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '邮箱',
  `avatar` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '头像',
  `user_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '用户唯一ID',
  `birthday` date NULL DEFAULT NULL COMMENT '出生日期',
  `real_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '真实名字',
  `mobile` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '手机号码',
  `gender` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '0' COMMENT '0-未设置，1-男，2-女',
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '1-启用,0-禁用',
  `role` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '0' COMMENT '0-普通用户，1-医生',
  `attention` int NULL DEFAULT NULL COMMENT '关注',
  `fens` int NOT NULL DEFAULT 0 COMMENT '被关注的人数',
  `created_at` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  `motto` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '签名',
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '医生头衔',
  `hospital_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '医院',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `account`(`account` ASC) USING BTREE,
  UNIQUE INDEX `user_id`(`user_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 5 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '用户表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of users
-- ----------------------------
INSERT INTO `users` VALUES (1, '15260260283', '林陈', '47a6cb4122cf2e0fd3a5a0b6eacdf6d649710d3ef62e0fc83a27747ada1a34fd', 'Fq00KuPg1iTwPu2g', '15260260283@163.com', '7441895a58d0eb547237948034886d0a.jpg', '8d112df6-b2fc-437d-94d3-7500dc553f34', NULL, '张三', NULL, '0', '1', '1', NULL, 1, '2025-12-03 15:18:55', '2026-03-11 00:47:39', NULL, '主任', '秀屿区医院');
INSERT INTO `users` VALUES (2, '15594841310', '15594841310', 'ab9f7df1720ebb3a986b06f46debf41c1dea17c8fbfd7d80c2b42390b957afdd', 'ENq7mrtln2sirdth', '1620239758@qq.com', '458ab43cd40b0408eefca9e0c9d12642.jpg', '382c687a-2cc9-446a-a66a-66137152b8df', NULL, NULL, NULL, '0', '1', '0', NULL, 0, '2025-12-15 14:01:46', '2025-12-30 20:19:00', NULL, NULL, NULL);
INSERT INTO `users` VALUES (3, '13950710386', '林飞凡', '2f9e064f67f4b8e5b7acd669b669593e11cb78464044960f6d9f36b1fe5c1650', 'nTZk3Fg9bLOej1Vz', '3171816300@qq.com', 'defaultavatar.png', 'ba963de5-5c2d-4f6a-9c8c-53f901cf7694', NULL, NULL, NULL, '0', '1', '1', NULL, 1, '2025-12-19 12:50:57', '2026-03-11 10:25:58', NULL, '内科主任', '北京附属医院');
INSERT INTO `users` VALUES (4, '', '测试患者-张三', '123456', '', '', NULL, 'test_user_001', NULL, NULL, NULL, '0', '1', '0', NULL, 0, '2026-03-01 16:52:04', '2026-03-01 16:52:04', NULL, NULL, NULL);

-- ----------------------------
-- Table structure for visit_records
-- ----------------------------
DROP TABLE IF EXISTS `visit_records`;
CREATE TABLE `visit_records`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `patient_id` int NOT NULL,
  `hospital` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '医院',
  `department` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '科室',
  `doctor` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '医生',
  `diagnosis` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '诊断',
  `chief_complaint` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '主诉',
  `visit_date` date NULL DEFAULT NULL COMMENT '就诊日期',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `fk_visit_patient_id`(`patient_id` ASC) USING BTREE,
  CONSTRAINT `fk_visit_patient_id` FOREIGN KEY (`patient_id`) REFERENCES `familyfiles` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '既往就诊记录表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of visit_records
-- ----------------------------

SET FOREIGN_KEY_CHECKS = 1;

# ************************************************************
# Sequel Ace SQL dump
# 版本号： 20095
#
# https://sequel-ace.com/
# https://github.com/Sequel-Ace/Sequel-Ace
#
# 主机: 127.0.0.1 (MySQL 9.5.0)
# 数据库: Anyi
# 生成时间: 2026-03-08 14:02:28 +0000
# ************************************************************


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
SET NAMES utf8mb4;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE='NO_AUTO_VALUE_ON_ZERO', SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;


# 转储表 admin_users
# ------------------------------------------------------------

DROP TABLE IF EXISTS `admin_users`;

CREATE TABLE `admin_users` (
  `id` int NOT NULL AUTO_INCREMENT,
  `username` varchar(50) NOT NULL COMMENT '登录用户名',
  `password` varchar(255) NOT NULL COMMENT '加密密码',
  `real_name` varchar(50) DEFAULT NULL COMMENT '真实姓名',
  `avatar` varchar(255) DEFAULT NULL COMMENT '头像',
  `status` tinyint DEFAULT '1' COMMENT '1-启用, 0-禁用',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

LOCK TABLES `admin_users` WRITE;
/*!40000 ALTER TABLE `admin_users` DISABLE KEYS */;

INSERT INTO `admin_users` (`id`, `username`, `password`, `real_name`, `avatar`, `status`, `created_at`)
VALUES
  (1,'testadmin','$2b$10$kbpP35TrwivoL6K0KQ.aKO3E.Z0wwkZueF61AGLLA6C680YrmmeyC','Test Admin',NULL,1,'2026-03-01 12:16:17'),
  (2,'admin','$2b$10$8sCdv5THalUiSt/7vcjQTuY5zBCK6ACoFyfRSZUdChH9aBCbA.79.','admin',NULL,1,'2026-03-01 12:56:34');

/*!40000 ALTER TABLE `admin_users` ENABLE KEYS */;
UNLOCK TABLES;


# 转储表 ai_conversations
# ------------------------------------------------------------

DROP TABLE IF EXISTS `ai_conversations`;

CREATE TABLE `ai_conversations` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '用户ID',
  `session_id` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '会话ID，用于关联多轮对话',
  `user_question` text COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '用户输入的问题',
  `ai_response` text COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'AI生成的回复',
  `timestamp_created` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT '数据创建时间',
  `timestamp_updated` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '记录更新时间',
  `user_role` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '用户角色 (e.g., free, premium, admin)',
  `user_tags` json DEFAULT NULL COMMENT '用户标签 (JSON格式, e.g., {"interests": ["tech", "sports"]})',
  `ai_model_name` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'AI模型名称',
  `ai_model_version` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT 'AI模型版本号',
  `ai_confidence_score` decimal(5,4) DEFAULT NULL COMMENT 'AI回复置信度 (0.0000 - 1.0000)',
  `request_id` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '请求唯一ID，用于系统追踪',
  `source` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '请求来源 (e.g., web_app, mobile_app, api)',
  `device_info` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '用户设备信息',
  `location` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '用户地理位置 (需注意隐私)',
  `metadata` json DEFAULT NULL COMMENT '其他元数据 (JSON格式)',
  `user_rating` tinyint DEFAULT NULL COMMENT '用户评分 (e.g., 1-5 stars)',
  `user_feedback` text COLLATE utf8mb4_unicode_ci COMMENT '用户具体反馈文本',
  `human_review_status` enum('pending','approved','rejected') COLLATE utf8mb4_unicode_ci DEFAULT 'pending' COMMENT '人工审核状态',
  `input_tokens` int unsigned DEFAULT '0' COMMENT '输入Token数量',
  `output_tokens` int unsigned DEFAULT '0' COMMENT '输出Token数量',
  `response_time_ms` int unsigned DEFAULT '0' COMMENT 'AI响应耗时 (毫秒)',
  `api_cost` decimal(10,6) DEFAULT '0.000000' COMMENT '本次API调用预估成本',
  `category` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '问题分类 (e.g., tech_support, billing, chitchat)',
  `tags` json DEFAULT NULL COMMENT '自动或手动标签 (JSON格式, e.g., ["urgent", "bug_report"])',
  `extra_info` json DEFAULT NULL COMMENT '预留JSON字段，用于存储其他可能需要的数据',
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_session_id` (`session_id`),
  KEY `idx_timestamp_created` (`timestamp_created`),
  KEY `idx_user_rating` (`user_rating`),
  KEY `idx_category` (`category`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='AI对话数据存储表';

LOCK TABLES `ai_conversations` WRITE;
/*!40000 ALTER TABLE `ai_conversations` DISABLE KEYS */;

INSERT INTO `ai_conversations` (`id`, `user_id`, `session_id`, `user_question`, `ai_response`, `timestamp_created`, `timestamp_updated`, `user_role`, `user_tags`, `ai_model_name`, `ai_model_version`, `ai_confidence_score`, `request_id`, `source`, `device_info`, `location`, `metadata`, `user_rating`, `user_feedback`, `human_review_status`, `input_tokens`, `output_tokens`, `response_time_ms`, `api_cost`, `category`, `tags`, `extra_info`)
VALUES
  (1,'anonymous',NULL,'头痛、头晕可能的原因包括什么？','头痛、头晕可能的原因较多，常见的包括：\n\n1. **紧张性头痛**：压力大、疲劳、睡眠不足引起，常表现为头部紧束感。\n2. **偏头痛**：多为单侧搏动性头痛，可伴恶心、畏光、头晕。\n3. **颈椎病**：颈椎退变压迫神经或血管，导致脑供血不足，引发头晕和头颈部疼痛。\n4. **血压异常**：高血压或低血压都可能导致头痛、头晕。\n5. **耳源性疾病**：如良性阵发性位置性眩晕（耳石症）、梅尼埃病，以眩晕为主，常伴恶心、平衡障碍。\n6. **贫血或低血糖**：供氧或能量不足引起头晕、乏力，有时伴头痛。\n7. **脑部疾病**：如脑供血不足、脑炎、脑肿瘤等，需警惕持续或加重症状。\n8. **药物副作用或脱水**：某些药物或饮水不足也可能引发。\n\n建议：若症状频繁、加重或伴视力模糊、呕吐、意识改变等，应及时就医检查，明确病因。','2025-12-26 13:49:13','2025-12-26 13:49:13',NULL,NULL,'qwen-plus',NULL,NULL,NULL,'web_app',NULL,NULL,NULL,NULL,NULL,'pending',49,237,6678,0.000000,NULL,NULL,NULL),
  (2,'anonymous',NULL,'我头有点痛痛的，可能是什么原因','头痛可能由多种原因引起，常见的包括：\n\n1. **紧张性头痛**：压力大、熬夜、长时间用眼或低头看手机/电脑容易引发，通常表现为头部紧绷感或钝痛。\n2. **偏头痛**：常为单侧搏动性头痛，可能伴随恶心、怕光、怕声，部分人有家族史。\n3. **感冒或鼻窦炎**：如果伴有鼻塞、流涕、发热，可能是上呼吸道感染或鼻窦充血引起。\n4. **脱水或低血糖**：饮水不足、没按时吃饭也可能导致头痛。\n5. **颈椎问题**：颈部肌肉紧张或颈椎不适可牵连到头部。\n\n建议：\n- 休息片刻，喝点温水，避免强光和噪音。\n- 观察是否有其他症状（如发烧、呕吐、视力模糊等）。\n- 若头痛持续不缓解或加重，建议尽早就医排查原因。\n\n如频繁发作，建议记录头痛时间、诱因和表现，便于医生诊断。','2025-12-26 14:10:00','2025-12-26 14:10:00',NULL,NULL,'qwen-plus',NULL,NULL,NULL,'web_app',NULL,NULL,NULL,NULL,NULL,'pending',51,217,5593,0.000000,NULL,NULL,NULL),
  (3,'anonymous',NULL,'我的喉咙有点痛，在吞咽的时候有刺痛感，这是什么问题','喉咙痛且吞咽时有刺痛感，常见原因包括：\n\n1. **病毒性咽炎**：如普通感冒或流感，通常伴有咳嗽、鼻塞等症状。\n2. **细菌感染**：如链球菌性咽炎（化脓性扁桃体炎），可能伴有发热、扁桃体红肿或有白色分泌物。\n3. **局部刺激**：如干燥空气、吸烟、过度用嗓或胃酸反流刺激咽喉。\n4. **过敏反应**：可导致咽喉黏膜肿胀和不适。\n\n建议：\n- 多喝温水，避免辛辣、过热或刺激性食物。\n- 保持室内湿度，避免烟酒。\n- 可尝试含服润喉片或淡盐水漱口缓解症状。\n- 若出现高热、持续疼痛超过3天、吞咽困难或呼吸不畅，请及时就医检查，排除细菌感染等需抗生素治疗的情况。','2025-12-26 14:19:02','2025-12-26 14:19:02',NULL,NULL,'qwen-plus',NULL,NULL,NULL,'web_app',NULL,NULL,NULL,NULL,NULL,'pending',57,197,5618,0.000000,NULL,NULL,NULL),
  (4,'anonymous',NULL,'我的喉咙有点痛，吞咽有疼痛感','喉咙痛且吞咽时有疼痛感，常见原因包括：\n\n- **上呼吸道感染**（如感冒或流感）：通常伴随鼻塞、咳嗽、发热等症状。  \n- **急性咽炎或扁桃体炎**：可能由病毒或细菌感染引起，若伴有高热、扁桃体化脓，需警惕链球菌感染。  \n- **干燥或刺激**：空气干燥、吸烟、过度用嗓也可能导致咽喉不适。\n\n**建议：**  \n1. 多喝温水，保持喉咙湿润，避免辛辣、过烫食物。  \n2. 淡盐水漱口，有助于缓解炎症。  \n3. 注意休息，避免疲劳和烟酒刺激。  \n4. 若症状持续超过3天，或出现高热、呼吸困难、吞咽严重困难，建议及时就医，排除细菌感染（如链球菌性咽炎），必要时进行血常规或咽拭子检查，遵医嘱使用药物。','2025-12-26 14:26:06','2025-12-26 14:26:06',NULL,NULL,'qwen-plus',NULL,NULL,NULL,'web_app',NULL,NULL,NULL,NULL,NULL,'pending',51,205,6219,0.000000,NULL,NULL,NULL),
  (5,'anonymous',NULL,'我的喉咙有点痛，吞咽有疼痛感','喉咙痛且吞咽时有疼痛感，常见原因包括：\n\n- **上呼吸道感染**：如普通感冒或流感，常伴有咳嗽、鼻塞、发热等症状。  \n- **急性咽炎或扁桃体炎**：多由病毒或细菌感染引起，可能伴随发热、咽部红肿、扁桃体上有白点等。  \n- **干燥或刺激**：空气干燥、吸烟、过度用嗓也可能导致喉咙不适。  \n\n**建议**：  \n1. 多喝温水，保持喉咙湿润。  \n2. 淡盐水漱口，有助于消炎杀菌。  \n3. 避免辛辣、过热或刺激性食物。  \n4. 注意休息，避免过度用嗓。  \n\n如果出现高热、持续疼痛超过3天、呼吸困难或吞咽严重困难，建议及时就医，排除链球菌性咽炎等需抗生素治疗的情况。','2025-12-26 14:31:33','2025-12-26 14:31:33',NULL,NULL,'qwen-plus',NULL,NULL,NULL,'web_app',NULL,NULL,NULL,NULL,NULL,'pending',51,194,5594,0.000000,NULL,NULL,NULL),
  (6,'8d112df6-b2fc-437d-94d3-7500dc553f34',NULL,'我的喉咙有点痛，吞咽有疼痛感','喉咙痛且吞咽疼痛，常见原因包括：\n\n- **病毒感染**：如普通感冒或流感，通常伴有鼻塞、咳嗽、低烧等症状。\n- **细菌感染**：如链球菌性咽炎，可能伴随高烧、扁桃体红肿或有白色分泌物。\n- **咽喉干燥或刺激**：空气干燥、吸烟或过度用嗓也可能引起。\n- **过敏反应**：过敏引起的咽喉部炎症也可能导致不适。\n\n**建议**：\n1. 多喝温水，避免辛辣、过热或刺激性食物。\n2. 用温盐水漱口（一杯温水加半茶匙盐），每日数次，有助于缓解疼痛。\n3. 可服用非处方止痛药如对乙酰氨基酚或布洛芬缓解症状。\n4. 保持室内湿度，避免烟尘刺激。\n\n⚠️ 若出现高烧（>38.5℃）、持续疼痛超过3天、呼吸困难、吞咽极度困难或扁桃体化脓，请及时就医，排除细菌感染或其他需抗生素治疗的情况。','2025-12-26 15:51:38','2025-12-26 15:51:38',NULL,NULL,'qwen-plus',NULL,NULL,NULL,'web_app',NULL,NULL,NULL,NULL,NULL,'pending',51,227,5519,0.000000,NULL,NULL,NULL),
  (7,'8d112df6-b2fc-437d-94d3-7500dc553f34',NULL,'头大大的痛','头痛可能由多种原因引起，如紧张性头痛、偏头痛、睡眠不足、压力大、用眼过度或脱水等。建议你：\n\n1. 休息片刻，保持安静、光线柔和的环境；\n2. 适量饮水，避免饥饿；\n3. 可尝试轻柔按摩太阳穴或冷敷/热敷前额；\n4. 若疼痛持续或加重，建议及时就医，排除其他病因。\n\n如频繁头痛，建议记录发作情况并咨询医生。','2025-12-27 21:31:09','2025-12-27 21:31:09',NULL,NULL,'qwen-plus',NULL,NULL,NULL,'web_app',NULL,NULL,NULL,NULL,NULL,'pending',45,102,3898,0.000000,NULL,NULL,NULL),
  (8,'8d112df6-b2fc-437d-94d3-7500dc553f34',NULL,'喉咙痛','喉咙痛可能由多种原因引起，常见原因包括：\n\n- **病毒感染**：如普通感冒或流感，通常伴有咳嗽、流鼻涕、发热等症状。\n- **细菌感染**：如链球菌性咽炎，常表现为剧烈咽痛、发热、扁桃体红肿有脓点。\n- **环境刺激**：干燥空气、吸烟、空气污染或过度用嗓。\n- **过敏**：过敏性鼻炎导致的后鼻滴漏刺激咽喉。\n\n**建议**：\n1. 多喝温水，保持喉咙湿润。\n2. 淡盐水漱口，缓解炎症。\n3. 避免辛辣、过热或刺激性食物。\n4. 保证休息，避免过度用声。\n5. 可服用非处方含片或解热镇痛药（如对乙酰氨基酚）缓解症状。\n\n⚠️ 若出现高烧不退、吞咽困难、呼吸不畅或症状持续超过3天无改善，建议及时就医，明确是否需抗生素治疗。','2025-12-30 22:29:09','2025-12-30 22:29:09',NULL,NULL,'qwen-plus',NULL,NULL,NULL,'web_app',NULL,NULL,NULL,NULL,NULL,'pending',43,217,4981,0.000000,NULL,NULL,NULL),
  (9,'8d112df6-b2fc-437d-94d3-7500dc553f34',NULL,'头晕','头晕可能由多种原因引起，常见原因包括：\n\n- **低血压或高血压**：血压异常会影响脑部供血。\n- **贫血**：尤其是缺铁性贫血，常见于女性，伴随乏力、面色苍白。\n- **内耳问题**（如良性阵发性位置性眩晕、梅尼埃病）：常伴旋转感、恶心。\n- **低血糖**：饥饿后出现，伴有心慌、出汗。\n- **颈椎病**：颈部姿势不良影响供血。\n- **过度疲劳或焦虑**：精神压力大也可能引发头晕。\n\n**建议**：\n1. 保持充足休息，避免突然起身。\n2. 规律饮食，避免空腹过久。\n3. 测量血压、血糖，初步排查。\n4. 若头晕频繁、加重或伴头痛、视力模糊、肢体无力等症状，及时就医，进行耳鼻喉科或神经科检查。\n\n注意：持续或严重头晕应尽早就诊，明确病因。','2026-01-22 11:02:51','2026-01-22 11:02:51',NULL,NULL,'qwen-plus',NULL,NULL,NULL,'web_app',NULL,NULL,NULL,NULL,NULL,'pending',42,207,8264,0.000000,NULL,NULL,NULL),
  (10,'8d112df6-b2fc-437d-94d3-7500dc553f34',NULL,'头痛','头痛可能由多种原因引起，常见的有：\n\n- **紧张性头痛**：压力、焦虑、疲劳或不良姿势导致，通常表现为双侧压迫样钝痛；\n- **偏头痛**：多为单侧搏动性疼痛，可伴恶心、畏光、畏声，部分人有先兆（如视觉异常）；\n- **感冒/鼻窦炎**：前额或面部胀痛，常伴鼻塞、流涕；\n- **血压波动、脱水、睡眠不足、咖啡因戒断、眼睛疲劳（如长时间看屏幕）等**也常见。\n\n⚠️ 需警惕的“危险信号”（建议尽快就医）：\n- 突发剧烈头痛（“一生中最痛的一次”）；\n- 伴发热、颈部僵硬、意识模糊、肢体无力或言语不清；\n- 头痛持续加重、晨起加重或伴呕吐；\n- 50岁后新发头痛，或原有头痛模式明显改变。\n\n✅ 建议：\n- 记录头痛时间、部位、性质、持续时间及可能诱因（如睡眠、饮食、月经、压力）；\n- 保证规律作息、适度饮水、减少屏幕时间、放松减压；\n- 可短期使用对乙酰氨基酚或布洛芬（若无禁忌），但避免每月超10天使用止痛药，以防药物过量性头痛。\n\n如反复发作或影响生活，建议尽早就诊神经内科进一步评估。需要我帮你梳理头痛日记模板吗？','2026-03-01 14:03:21','2026-03-01 14:03:21',NULL,NULL,'qwen-plus',NULL,NULL,NULL,'web_app',NULL,NULL,NULL,NULL,NULL,'pending',42,322,8360,0.000000,NULL,NULL,NULL);

/*!40000 ALTER TABLE `ai_conversations` ENABLE KEYS */;
UNLOCK TABLES;


# 转储表 article_like
# ------------------------------------------------------------

DROP TABLE IF EXISTS `article_like`;

CREATE TABLE `article_like` (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键',
  `user_id` varchar(255) NOT NULL COMMENT '点赞用户ID',
  `article_id` int NOT NULL COMMENT '被点赞的文章ID',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '点赞时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_article` (`user_id`,`article_id`),
  KEY `idx_user_id` (`user_id`) COMMENT '按用户ID查询点赞记录',
  KEY `idx_article_id` (`article_id`) COMMENT '按文章ID查询点赞记录',
  KEY `idx_created_at` (`created_at`) COMMENT '按时间查询点赞记录',
  CONSTRAINT `article_like_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `article_like_ibfk_2` FOREIGN KEY (`article_id`) REFERENCES `articles` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='文章点赞表，记录用户对文章的点赞关系';

LOCK TABLES `article_like` WRITE;
/*!40000 ALTER TABLE `article_like` DISABLE KEYS */;

INSERT INTO `article_like` (`id`, `user_id`, `article_id`, `created_at`)
VALUES
  (5,'8d112df6-b2fc-437d-94d3-7500dc553f34',2,'2025-12-15 13:07:43'),
  (11,'8d112df6-b2fc-437d-94d3-7500dc553f34',1,'2025-12-15 13:35:00'),
  (12,'8d112df6-b2fc-437d-94d3-7500dc553f34',4,'2025-12-15 13:35:26'),
  (13,'382c687a-2cc9-446a-a66a-66137152b8df',1,'2025-12-15 14:12:27'),
  (14,'8d112df6-b2fc-437d-94d3-7500dc553f34',5,'2026-02-26 21:52:23');

/*!40000 ALTER TABLE `article_like` ENABLE KEYS */;
UNLOCK TABLES;


# 转储表 articles
# ------------------------------------------------------------

DROP TABLE IF EXISTS `articles`;

CREATE TABLE `articles` (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '文章id',
  `user_id` varchar(255) NOT NULL COMMENT '哪个用户发表的文章',
  `title` varchar(255) NOT NULL COMMENT '标题',
  `keyword` varchar(255) NOT NULL COMMENT '关键字',
  `content` text NOT NULL COMMENT '内容',
  `type_id` int DEFAULT NULL COMMENT '文章类型id',
  `view_count` int DEFAULT '0' COMMENT '浏览量',
  `like_count` int DEFAULT '0' COMMENT '点赞数',
  `commont_count` int DEFAULT '0' COMMENT '评论数',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_keyword` (`keyword`),
  KEY `idx_title` (`title`),
  CONSTRAINT `articles_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='文章表';

LOCK TABLES `articles` WRITE;
/*!40000 ALTER TABLE `articles` DISABLE KEYS */;

INSERT INTO `articles` (`id`, `user_id`, `title`, `keyword`, `content`, `type_id`, `view_count`, `like_count`, `commont_count`, `created_at`, `updated_at`)
VALUES
  (1,'8d112df6-b2fc-437d-94d3-7500dc553f34','每天喝8杯水真的科学吗？揭秘正确的饮水方式','饮水,健康,养生,补水','很多人都听说过\"每天要喝8杯水\"的说法，但这个标准真的适合所有人吗？实际上，每个人的饮水需求因体重、活动量、气候等因素而异。一般建议成年人每天摄入1500-2000毫升水分，但这包括食物中的水分。正确的饮水方式是少量多次，不要等到口渴才喝水。早晨起床后喝一杯温水可以帮助唤醒身体，促进新陈代谢。运动前后要适当补充水分，但避免一次性大量饮水。老年人和儿童更需要注意定时饮水，因为他们的口渴感知能力相对较弱。',NULL,40,1,0,'2025-12-08 15:25:38','2026-01-23 22:03:05'),
  (2,'8d112df6-b2fc-437d-94d3-7500dc553f34','睡眠质量差？这5个习惯帮你告别失眠','睡眠,失眠,作息,健康生活','现代人失眠问题越来越普遍，长期睡眠不足会影响免疫力、记忆力，甚至增加慢性病风险。想要改善睡眠质量，首先要建立规律的作息时间，每天固定时间上床和起床。其次，睡前一小时远离电子设备，蓝光会抑制褪黑素分泌。第三，卧室保持安静、黑暗、凉爽的环境。第四，避免睡前摄入咖啡因和酒精，虽然酒精可能让你更快入睡，但会影响深度睡眠。最后，睡前可以进行放松活动，如泡脚、阅读或冥想，帮助身心从紧张状态过渡到放松状态。',NULL,10,1,0,'2025-12-08 15:25:38','2026-01-22 11:03:08'),
  (3,'8d112df6-b2fc-437d-94d3-7500dc553f34','久坐危害堪比吸烟！办公族必学的5分钟拉伸操','久坐,拉伸,办公室健康,运动','研究表明，久坐的危害堪比吸烟，每天坐超过8小时的人，患心血管疾病的风险显著增加。办公族可以每隔一小时起身活动5分钟。这里推荐几个简单的拉伸动作：颈部环绕，缓慢转动头部画圈；肩部耸肩，上提保持5秒后放松；手腕旋转，预防鼠标手；站立体前屈，拉伸腿部后侧；扩胸运动，改善含胸驼背。这些动作简单易行，不需要特殊场地，坚持做可以有效缓解肌肉紧张，促进血液循环，提高工作效率。',NULL,6,0,0,'2025-12-08 15:25:38','2026-01-25 13:52:57'),
  (4,'8d112df6-b2fc-437d-94d3-7500dc553f34','早餐怎么吃最健康？营养师推荐的黄金搭配','早餐,营养,饮食健康,膳食搭配','早餐是一天中最重要的一餐，但很多人要么不吃，要么随便应付。一份健康的早餐应该包含四类食物：优质蛋白质（鸡蛋、牛奶、豆浆）、全谷物（燕麦、全麦面包）、新鲜蔬果和适量健康脂肪。推荐搭配一：燕麦粥+水煮蛋+半个苹果；搭配二：全麦三明治+无糖豆浆+小番茄；搭配三：小米粥+蒸蛋+凉拌黄瓜。早餐时间最好在起床后一小时内，给身体补充经过一夜消耗的能量。避免空腹喝冷饮或吃过于油腻的食物。',NULL,2,1,0,'2025-12-08 15:25:38','2025-12-15 13:35:26'),
  (5,'8d112df6-b2fc-437d-94d3-7500dc553f34','压力大焦虑怎么办？心理专家教你3个减压技巧','减压,焦虑,心理健康,情绪管理','适度的压力可以提升效率，但长期高压会损害身心健康。这里分享三个科学有效的减压方法。第一，腹式呼吸法：找一个安静的地方，一手放在胸口，一手放在腹部，用鼻子深吸气让腹部鼓起，再缓慢呼出，每次练习5-10分钟。第二，正念冥想：专注于当下，观察自己的呼吸和身体感受，不评判任何想法，每天10分钟即可见效。第三，书写疗法：把困扰你的事情写下来，分析哪些可控、哪些不可控，专注于可控的部分。记住，适时寻求专业帮助也是一种勇气。',NULL,1,1,0,'2025-12-08 15:25:38','2026-02-26 21:52:23'),
  (6,'8d112df6-b2fc-437d-94d3-7500dc553f34','维生素要不要补？医生告诉你真相','维生素,营养补充,膳食,健康知识','市面上的维生素保健品琳琅满目，但真的每个人都需要额外补充吗？对于饮食均衡的健康成年人，通常不需要额外补充维生素。但某些人群确实需要：孕妇需要补充叶酸和铁；老年人可能需要补充维生素D和B12；素食者需要关注B12摄入；长期节食者可能缺乏多种营养素。补充维生素的原则是\"缺什么补什么\"，最好先做血液检查明确缺乏情况。过量补充脂溶性维生素（A、D、E、K）可能产生毒性。食补优于药补，多吃新鲜蔬果才是王道。',NULL,1,0,0,'2025-12-08 15:25:38','2025-12-16 00:03:43'),
  (7,'8d112df6-b2fc-437d-94d3-7500dc553f34','走路也能减肥？正确的走路姿势让燃脂效果翻倍','走路,减肥,有氧运动,燃脂','走路是最简单、最安全的运动方式，但想要达到减肥效果，需要掌握正确方法。首先是速度，快走的心率应该达到最大心率的60%-70%，简单判断就是走路时能说话但不能唱歌。其次是姿势，抬头挺胸、收紧腹部、手臂自然摆动、脚跟先着地再过渡到脚尖。每次走路时间建议30分钟以上，因为前20分钟主要消耗糖原，之后才开始大量燃烧脂肪。每周至少150分钟的中等强度快走，配合合理饮食，一个月减2-4斤是健康可持续的。',NULL,1,0,0,'2025-12-08 15:25:38','2025-12-15 13:35:28'),
  (8,'8d112df6-b2fc-437d-94d3-7500dc553f34','手机看多了眼睛干涩？护眼指南请收好','护眼,眼睛健康,电子屏幕,干眼症','长时间盯着电子屏幕，眨眼次数会从每分钟15-20次降低到5次左右，导致泪液蒸发加快，引发眼睛干涩、疲劳甚至干眼症。护眼第一招：遵循20-20-20法则，每看屏幕20分钟，看20英尺（约6米）外的物体20秒。第二招：调整屏幕亮度与环境光线匹配，避免在黑暗中看手机。第三招：有意识地多眨眼，或使用人工泪液缓解干涩。第四招：保持屏幕与眼睛距离40-75厘米，屏幕略低于视线水平。每年进行一次眼科检查，及早发现问题。',NULL,0,0,0,'2025-12-08 15:25:38','2025-12-08 15:25:38'),
  (9,'8d112df6-b2fc-437d-94d3-7500dc553f34','高血压患者饮食指南：这些食物要少吃','高血压,低盐饮食,心血管健康,慢性病','高血压被称为\"沉默的杀手\"，长期控制不好会损害心脑肾等重要器官。饮食控制是高血压管理的重要一环。首先要限盐，每日钠摄入不超过2000毫克（约5克盐），注意隐形盐来源如酱油、腌菜、加工食品。其次要限制高脂肪食物，减少饱和脂肪摄入。建议多吃的食物包括：富含钾的香蕉、土豆、菠菜；富含镁的坚果、全谷物；富含纤维的蔬菜水果。DASH饮食（阻止高血压膳食）被证明能有效降低血压，核心是多蔬果、低脂乳制品、全谷物、少红肉和糖。',NULL,0,0,0,'2025-12-08 15:25:38','2025-12-08 15:25:38'),
  (10,'8d112df6-b2fc-437d-94d3-7500dc553f34','免疫力下降的信号，你中了几个？','免疫力,抵抗力,健康养生,身体信号','免疫系统是人体的防御系统，免疫力下降会让我们更容易生病。以下是免疫力下降的常见信号：经常感冒且恢复缓慢、伤口愈合比别人慢、容易疲劳精神不振、肠胃经常不适、皮肤问题频发。想要提升免疫力，需要从多方面入手：保证7-8小时优质睡眠；坚持适度运动，每周150分钟中等强度有氧运动；均衡饮食，摄入足够的蛋白质和维生素；学会减压，长期压力会抑制免疫功能；戒烟限酒；保持社交，研究发现孤独会降低免疫力。健康的生活方式是最好的免疫增强剂。',NULL,0,0,0,'2025-12-08 15:25:38','2025-12-08 15:25:38'),
  (11,'8d112df6-b2fc-437d-94d3-7500dc553f34','如何保持每天运动习惯','运动,健康习惯','每天坚持30分钟运动，可以帮助提高心肺功能和代谢率。',0,0,0,0,'2024-10-01 08:00:00','2024-10-01 08:00:00'),
  (12,'8d112df6-b2fc-437d-94d3-7500dc553f34','素食者的营养搭配建议','素食,营养,健康饮食','合理搭配豆类、坚果和全谷物，确保蛋白质与微量元素摄入。',0,0,0,0,'2024-10-02 09:15:00','2024-10-02 09:15:00'),
  (13,'8d112df6-b2fc-437d-94d3-7500dc553f34','睡眠质量对健康的影响','睡眠,健康,作息','每晚7-8小时高质量睡眠有助于身体修复与记忆巩固。',0,1,0,0,'2024-10-03 14:20:00','2025-12-14 17:45:36'),
  (14,'8d112df6-b2fc-437d-94d3-7500dc553f34','冥想缓解压力的科学依据','冥想,减压,心理健康','每天10分钟冥想可显著降低皮质醇水平，提升情绪稳定性。',0,0,0,0,'2024-10-04 11:10:00','2024-10-04 11:10:00'),
  (15,'8d112df6-b2fc-437d-94d3-7500dc553f34','如何正确补充维生素D','维生素D,补钙,骨骼健康','适度日晒与食物摄入相结合，避免维生素D缺乏。',0,0,0,0,'2024-10-05 16:30:00','2024-10-05 16:30:00'),
  (16,'8d112df6-b2fc-437d-94d3-7500dc553f34','办公室人群的肩颈保健','办公室健康,肩颈,保健','每小时起身活动5分钟，配合简单拉伸动作预防颈椎病。',0,0,0,0,'2024-10-06 10:00:00','2024-10-06 10:00:00'),
  (17,'8d112df6-b2fc-437d-94d3-7500dc553f34','喝水的正确时间与量','饮水,健康,代谢','每天至少1.5升水，分次饮用，避免一次性大量饮水。',0,0,0,0,'2024-10-07 13:45:00','2024-10-07 13:45:00'),
  (18,'8d112df6-b2fc-437d-94d3-7500dc553f34','家庭健身器械推荐','健身,器械,家庭锻炼','推荐哑铃、弹力带和瑜伽垫，适合居家锻炼全身肌群。',0,0,0,0,'2024-10-08 15:20:00','2024-10-08 15:20:00'),
  (19,'8d112df6-b2fc-437d-94d3-7500dc553f34','心血管健康的饮食原则','心血管,饮食,健康','低盐低脂高纤维，多吃鱼类与橄榄油。',0,0,0,0,'2024-10-09 09:30:00','2024-10-09 09:30:00'),
  (20,'8d112df6-b2fc-437d-94d3-7500dc553f34','如何应对季节性过敏','过敏,免疫,健康防护','保持室内清洁，适时佩戴口罩，避免过敏原接触。',0,0,0,0,'2024-10-10 12:00:00','2024-10-10 12:00:00'),
  (21,'8d112df6-b2fc-437d-94d3-7500dc553f34','儿童视力保护指南','儿童健康,视力保护,眼保健','控制电子产品使用时间，多进行户外活动。',0,0,0,0,'2024-10-11 14:50:00','2024-10-11 14:50:00'),
  (22,'8d112df6-b2fc-437d-94d3-7500dc553f34','瑜伽对身心健康的益处','瑜伽,身心健康,柔韧性','增强柔韧性、平衡感，同时缓解焦虑与压力。',0,0,0,0,'2024-10-12 17:00:00','2024-10-12 17:00:00'),
  (23,'8d112df6-b2fc-437d-94d3-7500dc553f34','如何科学减重不反弹','减重,健康减肥,代谢','合理控制热量摄入，结合有氧与力量训练。',0,0,0,0,'2024-10-13 08:45:00','2024-10-13 08:45:00'),
  (24,'8d112df6-b2fc-437d-94d3-7500dc553f34','老年人关节保养方法','老年人健康,关节保养,运动','适度低冲击运动如游泳、太极，补充钙质与胶原蛋白。',0,0,0,0,'2024-10-14 11:30:00','2024-10-14 11:30:00'),
  (25,'8d112df6-b2fc-437d-94d3-7500dc553f34','心理健康自测与调适','心理健康,自测,情绪管理','定期进行心理评估，学会正念与情绪表达。',0,0,0,0,'2024-10-15 13:15:00','2024-10-15 13:15:00'),
  (26,'8d112df6-b2fc-437d-94d3-7500dc553f34','早餐的重要性与搭配建议','早餐,营养,健康生活','早餐应包含蛋白质、碳水化合物与蔬果，避免高糖食品。',0,0,0,0,'2024-10-16 10:10:00','2024-10-16 10:10:00'),
  (27,'8d112df6-b2fc-437d-94d3-7500dc553f34','如何预防感冒与流感','感冒预防,免疫力,健康防护','勤洗手、保持通风、适度锻炼，接种流感疫苗。',0,0,0,0,'2024-10-17 14:00:00','2024-10-17 14:00:00'),
  (28,'8d112df6-b2fc-437d-94d3-7500dc553f34','工作压力大如何放松','工作压力,放松,心理健康','合理安排工作时间，学会深呼吸与短暂休息。',0,0,0,0,'2024-10-18 16:20:00','2024-10-18 16:20:00'),
  (29,'8d112df6-b2fc-437d-94d3-7500dc553f34','肠道健康与益生菌','肠道健康,益生菌,消化','多吃发酵食品，合理补充益生菌促进肠道菌群平衡。',0,0,0,0,'2024-10-19 09:50:00','2024-10-19 09:50:00'),
  (30,'8d112df6-b2fc-437d-94d3-7500dc553f34','户外运动的安全注意事项','户外运动,安全,健康锻炼','注意天气变化，携带必要防护装备，避免运动损伤。',0,0,0,0,'2024-10-20 12:40:00','2024-10-20 12:40:00'),
  (31,'ba963de5-5c2d-4f6a-9c8c-53f901cf7694','为什么会太过肥胖？','#肥胖','吃太多了',1,4,0,0,'2026-02-28 22:13:29','2026-03-01 16:29:13');

/*!40000 ALTER TABLE `articles` ENABLE KEYS */;
UNLOCK TABLES;


# 转储表 articles_comment
# ------------------------------------------------------------

DROP TABLE IF EXISTS `articles_comment`;

CREATE TABLE `articles_comment` (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键',
  `user_id` varchar(255) NOT NULL COMMENT '哪个用户发的评论',
  `article_id` int DEFAULT NULL COMMENT '关联的文章id',
  `content` varchar(255) NOT NULL COMMENT '发送的内容',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  PRIMARY KEY (`id`),
  KEY `idx_comment_user_id` (`user_id`),
  KEY `idx_comment_article_id` (`article_id`),
  CONSTRAINT `articles_comment_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `articles_comment_ibfk_2` FOREIGN KEY (`article_id`) REFERENCES `articles` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='文章评论表';

LOCK TABLES `articles_comment` WRITE;
/*!40000 ALTER TABLE `articles_comment` DISABLE KEYS */;

INSERT INTO `articles_comment` (`id`, `user_id`, `article_id`, `content`, `created_at`, `updated_at`)
VALUES
  (1,'8d112df6-b2fc-437d-94d3-7500dc553f34',1,'真的假的','2025-12-14 10:58:02','2025-12-14 10:58:02'),
  (2,'8d112df6-b2fc-437d-94d3-7500dc553f34',2,'666','2025-12-14 16:21:19','2025-12-14 16:21:19'),
  (3,'8d112df6-b2fc-437d-94d3-7500dc553f34',1,'讲的很对','2025-12-16 00:03:59','2025-12-16 00:03:59'),
  (4,'8d112df6-b2fc-437d-94d3-7500dc553f34',31,'少吃多动','2026-03-01 16:29:07','2026-03-01 16:29:07');

/*!40000 ALTER TABLE `articles_comment` ENABLE KEYS */;
UNLOCK TABLES;


# 转储表 articles_image
# ------------------------------------------------------------

DROP TABLE IF EXISTS `articles_image`;

CREATE TABLE `articles_image` (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键',
  `article_id` int DEFAULT NULL COMMENT '关联的文章id',
  `url` varchar(255) DEFAULT NULL COMMENT '图片地址',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  PRIMARY KEY (`id`),
  KEY `idx_article_id` (`article_id`),
  CONSTRAINT `articles_image_ibfk_1` FOREIGN KEY (`article_id`) REFERENCES `articles` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='文章图片表';

LOCK TABLES `articles_image` WRITE;
/*!40000 ALTER TABLE `articles_image` DISABLE KEYS */;

INSERT INTO `articles_image` (`id`, `article_id`, `url`, `created_at`, `updated_at`)
VALUES
  (1,1,'c1.png','2025-12-14 14:55:58','2025-12-14 14:57:26'),
  (2,1,'c2.png','2025-12-14 15:06:43','2025-12-14 15:06:56'),
  (3,31,'images-1772288009983-123156532.png','2026-02-28 22:13:29','2026-02-28 22:13:29');

/*!40000 ALTER TABLE `articles_image` ENABLE KEYS */;
UNLOCK TABLES;


# 转储表 chat_messages
# ------------------------------------------------------------

DROP TABLE IF EXISTS `chat_messages`;

CREATE TABLE `chat_messages` (
  `message_id` int NOT NULL AUTO_INCREMENT COMMENT '消息的唯一标识符 (自增整数)',
  `session_id` int NOT NULL COMMENT '消息所属的聊天会话ID，关联 chat_sessions 表的 id 字段',
  `sender_id` varchar(255) NOT NULL COMMENT '消息发送者的ID（用户或医生），关联 users 表的 user_id 字段',
  `sender_type` enum('USER','DOCTOR') NOT NULL COMMENT '发送者类型：USER 或 DOCTOR',
  `message_type` enum('TEXT','IMAGE','FILE','SYSTEM') DEFAULT 'TEXT' COMMENT '消息类型',
  `content` text COMMENT '消息内容（文本/URL/路径）',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '消息发送时间',
  `is_read` tinyint(1) DEFAULT '0' COMMENT '是否已读标记',
  PRIMARY KEY (`message_id`),
  KEY `idx_session_created` (`session_id`,`created_at`) COMMENT '按会话+时间排序，用于加载历史消息',
  KEY `idx_sender_id` (`sender_id`) COMMENT '按发送者查询所有消息',
  CONSTRAINT `fk_chat_messages_sender_id` FOREIGN KEY (`sender_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_chat_messages_session_id` FOREIGN KEY (`session_id`) REFERENCES `chat_sessions` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='聊天消息表';

LOCK TABLES `chat_messages` WRITE;
/*!40000 ALTER TABLE `chat_messages` DISABLE KEYS */;

INSERT INTO `chat_messages` (`message_id`, `session_id`, `sender_id`, `sender_type`, `message_type`, `content`, `created_at`, `is_read`)
VALUES
  (46,2,'8d112df6-b2fc-437d-94d3-7500dc553f34','USER','TEXT','123','2026-01-26 15:33:33',0),
  (47,2,'8d112df6-b2fc-437d-94d3-7500dc553f34','USER','TEXT','1213213213213213213213213132132131321231','2026-01-26 15:44:01',0),
  (48,2,'8d112df6-b2fc-437d-94d3-7500dc553f34','USER','TEXT','            123','2026-01-26 15:48:32',0),
  (49,2,'ba963de5-5c2d-4f6a-9c8c-53f901cf7694','DOCTOR','TEXT','666','2026-01-26 15:51:12',0),
  (50,3,'ba963de5-5c2d-4f6a-9c8c-53f901cf7694','DOCTOR','TEXT','123123','2026-03-01 14:00:08',0);

/*!40000 ALTER TABLE `chat_messages` ENABLE KEYS */;
UNLOCK TABLES;


# 转储表 chat_sessions
# ------------------------------------------------------------

DROP TABLE IF EXISTS `chat_sessions`;

CREATE TABLE `chat_sessions` (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '聊天会话的唯一标识符 (自增整数)',
  `order_no` varchar(255) NOT NULL COMMENT '关联的订单ID，一个订单对应一个聊天会话',
  `user_id` varchar(255) NOT NULL COMMENT '发起咨询的用户ID，关联 users 表中的 user_id 字段',
  `doctor_id` varchar(255) DEFAULT NULL COMMENT '接诊的医生ID，关联 users 表中的 user_id 字段，等待医生接诊时为空',
  `status` enum('待接入','接诊中','接诊结束') NOT NULL DEFAULT '待接入' COMMENT '会话当前状态',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '会话创建时间（支付成功后首次进入聊天室）',
  `ended_at` datetime DEFAULT NULL COMMENT '会话结束时间（当状态为“接诊结束”时记录）',
  `start_time` datetime DEFAULT NULL COMMENT '记录医生接诊时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `order_no` (`order_no`),
  KEY `idx_status` (`status`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_doctor_id` (`doctor_id`),
  KEY `idx_order_no` (`order_no`),
  CONSTRAINT `fk_chat_sessions_doctor_id` FOREIGN KEY (`doctor_id`) REFERENCES `users` (`user_id`) ON DELETE SET NULL,
  CONSTRAINT `fk_chat_sessions_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='问诊聊天会话表';

LOCK TABLES `chat_sessions` WRITE;
/*!40000 ALTER TABLE `chat_sessions` DISABLE KEYS */;

INSERT INTO `chat_sessions` (`id`, `order_no`, `user_id`, `doctor_id`, `status`, `created_at`, `ended_at`, `start_time`)
VALUES
  (2,'ORD17694119470311163','8d112df6-b2fc-437d-94d3-7500dc553f34','ba963de5-5c2d-4f6a-9c8c-53f901cf7694','接诊结束','2026-01-26 15:19:09','2026-01-26 16:07:05','2026-01-26 15:27:26'),
  (3,'ORD17723447717516531','8d112df6-b2fc-437d-94d3-7500dc553f34','ba963de5-5c2d-4f6a-9c8c-53f901cf7694','接诊中','2026-03-01 13:59:33',NULL,'2026-03-01 14:00:01');

/*!40000 ALTER TABLE `chat_sessions` ENABLE KEYS */;
UNLOCK TABLES;


# 转储表 consultation_info
# ------------------------------------------------------------

DROP TABLE IF EXISTS `consultation_info`;

CREATE TABLE `consultation_info` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '问诊信息ID',
  `user_id` varchar(255) NOT NULL COMMENT '用户ID',
  `order_no` varchar(255) DEFAULT NULL COMMENT '订单号',
  `real_name` varchar(50) NOT NULL COMMENT '患者姓名',
  `gender` enum('male','female','unknown') NOT NULL DEFAULT 'unknown' COMMENT '患者性别',
  `age` int DEFAULT NULL COMMENT '患者年龄',
  `birthday` date DEFAULT NULL COMMENT '患者出生日期',
  `id_card_hash` varchar(255) DEFAULT NULL COMMENT '患者身份证哈希（加密存储）',
  `illness` text NOT NULL COMMENT '病情描述',
  `illnessFlag` int NOT NULL COMMENT '是否就诊过(1就诊，0没就诊过)',
  `illnessTime` varchar(255) DEFAULT NULL COMMENT '病程时间',
  `has_medical_history` tinyint(1) DEFAULT '0' COMMENT '是否有相关病史',
  `medical_history` text COMMENT '相关病史描述',
  `allergies` text COMMENT '过敏史',
  `attachments` json DEFAULT NULL COMMENT '附件信息，JSON格式存储图片/文件路径',
  `contact_phone` varchar(20) DEFAULT NULL COMMENT '联系电话',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `department` varchar(255) DEFAULT NULL,
  `subdepartment` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_created_at` (`created_at`),
  CONSTRAINT `consultation_info_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='问诊信息表（患者病情信息）';

LOCK TABLES `consultation_info` WRITE;
/*!40000 ALTER TABLE `consultation_info` DISABLE KEYS */;

INSERT INTO `consultation_info` (`id`, `user_id`, `order_no`, `real_name`, `gender`, `age`, `birthday`, `id_card_hash`, `illness`, `illnessFlag`, `illnessTime`, `has_medical_history`, `medical_history`, `allergies`, `attachments`, `contact_phone`, `created_at`, `updated_at`, `department`, `subdepartment`)
VALUES
  (162,'8d112df6-b2fc-437d-94d3-7500dc553f34','ORD17690482409229265','林笑微','female',NULL,'2000-01-01','U2FsdGVkX19cwSgTeqw/tGn/bNHG6SI2pbxwuvY+IeC476gZs8bOdrWfpeKDlZa8','头痛',0,'1',0,NULL,NULL,'[]',NULL,'2026-01-22 10:17:20','2026-01-22 10:17:20',NULL,NULL),
  (163,'8d112df6-b2fc-437d-94d3-7500dc553f34','ORD17693961012702934','林笑微','female',NULL,'2000-01-01','U2FsdGVkX19cwSgTeqw/tGn/bNHG6SI2pbxwuvY+IeC476gZs8bOdrWfpeKDlZa8','头痛',0,'3',0,NULL,NULL,'[]',NULL,'2026-01-26 10:55:01','2026-01-26 10:55:01',NULL,NULL),
  (164,'8d112df6-b2fc-437d-94d3-7500dc553f34','ORD17693961239637661','林笑微','female',NULL,'2000-01-01','U2FsdGVkX19cwSgTeqw/tGn/bNHG6SI2pbxwuvY+IeC476gZs8bOdrWfpeKDlZa8','头痛',0,'3',0,NULL,NULL,'[]',NULL,'2026-01-26 10:55:23','2026-01-26 10:55:23',NULL,NULL),
  (165,'8d112df6-b2fc-437d-94d3-7500dc553f34','ORD1769396129680742','林笑微','female',NULL,'2000-01-01','U2FsdGVkX19cwSgTeqw/tGn/bNHG6SI2pbxwuvY+IeC476gZs8bOdrWfpeKDlZa8','头痛',0,'3',0,NULL,NULL,'[]',NULL,'2026-01-26 10:55:29','2026-01-26 10:55:29',NULL,NULL),
  (166,'8d112df6-b2fc-437d-94d3-7500dc553f34','ORD17693961911642898','林笑微','female',NULL,'2000-01-01','U2FsdGVkX19cwSgTeqw/tGn/bNHG6SI2pbxwuvY+IeC476gZs8bOdrWfpeKDlZa8','头痛',0,'3',0,NULL,NULL,'[]',NULL,'2026-01-26 10:56:31','2026-01-26 10:56:31',NULL,NULL),
  (167,'8d112df6-b2fc-437d-94d3-7500dc553f34','ORD17693962173388247','林笑微','female',NULL,'2000-01-01','U2FsdGVkX19cwSgTeqw/tGn/bNHG6SI2pbxwuvY+IeC476gZs8bOdrWfpeKDlZa8','头痛',0,'3',0,NULL,NULL,'[]',NULL,'2026-01-26 10:56:57','2026-01-26 10:56:57',NULL,NULL),
  (168,'8d112df6-b2fc-437d-94d3-7500dc553f34','ORD17694012280481027','林笑微','female',NULL,'2000-01-01','U2FsdGVkX19cwSgTeqw/tGn/bNHG6SI2pbxwuvY+IeC476gZs8bOdrWfpeKDlZa8','头痛',0,'1',0,NULL,NULL,'[]',NULL,'2026-01-26 12:20:28','2026-01-26 12:20:28',NULL,NULL),
  (170,'8d112df6-b2fc-437d-94d3-7500dc553f34','ORD17694114321484071','林笑笑','male',NULL,'2000-01-01','U2FsdGVkX19i2wqI72P4NopDIUE8IFygUM8NYGPoosFuTX09RMnGdpAIKWggUud9','头痛',0,'1',0,NULL,NULL,NULL,NULL,'2026-01-26 15:10:32','2026-01-26 15:10:32','内科','心血管内科'),
  (171,'8d112df6-b2fc-437d-94d3-7500dc553f34','ORD17694119470311163','林笑笑','male',NULL,'2000-01-01','U2FsdGVkX19i2wqI72P4NopDIUE8IFygUM8NYGPoosFuTX09RMnGdpAIKWggUud9','头痛',0,'1',0,NULL,NULL,NULL,NULL,'2026-01-26 15:19:07','2026-01-26 15:19:07','内科','心血管内科'),
  (172,'8d112df6-b2fc-437d-94d3-7500dc553f34','ORD17723447717516531','林笑微','female',NULL,'2000-01-01','U2FsdGVkX19cwSgTeqw/tGn/bNHG6SI2pbxwuvY+IeC476gZs8bOdrWfpeKDlZa8','111',1,'1',0,NULL,NULL,NULL,NULL,'2026-03-01 13:59:31','2026-03-01 13:59:31','内科','心血管内科');

/*!40000 ALTER TABLE `consultation_info` ENABLE KEYS */;
UNLOCK TABLES;


# 转储表 consultation_orders
# ------------------------------------------------------------

DROP TABLE IF EXISTS `consultation_orders`;

CREATE TABLE `consultation_orders` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '订单ID',
  `order_no` varchar(32) NOT NULL COMMENT '订单号，格式: ORD+时间戳+随机数',
  `user_id` varchar(255) NOT NULL COMMENT '用户ID',
  `service_type` enum('text_consultation','quick_consultation') NOT NULL COMMENT '服务类型：图文问诊、快速问诊',
  `service_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '服务名称，如"图文问诊"',
  `price` decimal(10,2) NOT NULL DEFAULT '39.00' COMMENT '价格，固定39元',
  `order_status` enum('pending_payment','paid') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'pending_payment' COMMENT '待付款，已付款',
  `pay_method` enum('alipay','wechat','balance','moke') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'alipay' COMMENT '支付方式',
  `pay_time` datetime DEFAULT NULL COMMENT '支付时间',
  `payment_transaction_id` varchar(100) DEFAULT NULL COMMENT '支付平台交易号',
  `consultation_info_id` bigint DEFAULT NULL COMMENT '关联的问诊信息ID',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_order_no` (`order_no`),
  UNIQUE KEY `uk_consultation_info` (`consultation_info_id`) COMMENT '一个问诊信息对应一个订单',
  KEY `idx_user_id` (`user_id`),
  KEY `idx_order_status` (`order_status`),
  KEY `idx_created_at` (`created_at`),
  KEY `idx_pay_time` (`pay_time`),
  CONSTRAINT `consultation_orders_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='问诊订单表';

LOCK TABLES `consultation_orders` WRITE;
/*!40000 ALTER TABLE `consultation_orders` DISABLE KEYS */;

INSERT INTO `consultation_orders` (`id`, `order_no`, `user_id`, `service_type`, `service_name`, `price`, `order_status`, `pay_method`, `pay_time`, `payment_transaction_id`, `consultation_info_id`, `created_at`, `updated_at`)
VALUES
  (159,'ORD17690482409229265','8d112df6-b2fc-437d-94d3-7500dc553f34','text_consultation','在线咨询',39.00,'pending_payment','alipay',NULL,NULL,162,'2026-01-22 10:17:20','2026-01-22 10:17:20'),
  (160,'ORD17693961012702934','8d112df6-b2fc-437d-94d3-7500dc553f34','text_consultation','在线咨询',39.00,'pending_payment','alipay',NULL,NULL,163,'2026-01-26 10:55:01','2026-01-26 10:55:01'),
  (161,'ORD17693961239637661','8d112df6-b2fc-437d-94d3-7500dc553f34','text_consultation','在线咨询',39.00,'pending_payment','alipay',NULL,NULL,164,'2026-01-26 10:55:23','2026-01-26 10:55:23'),
  (162,'ORD1769396129680742','8d112df6-b2fc-437d-94d3-7500dc553f34','text_consultation','在线咨询',39.00,'pending_payment','alipay',NULL,NULL,165,'2026-01-26 10:55:29','2026-01-26 10:55:29'),
  (163,'ORD17693961911642898','8d112df6-b2fc-437d-94d3-7500dc553f34','text_consultation','在线咨询',39.00,'pending_payment','alipay',NULL,NULL,166,'2026-01-26 10:56:31','2026-01-26 10:56:31'),
  (164,'ORD17693962173388247','8d112df6-b2fc-437d-94d3-7500dc553f34','text_consultation','在线咨询',39.00,'paid','alipay',NULL,NULL,167,'2026-01-26 10:56:57','2026-01-26 12:10:58'),
  (165,'ORD17694012280481027','8d112df6-b2fc-437d-94d3-7500dc553f34','text_consultation','在线咨询',39.00,'pending_payment','alipay',NULL,NULL,168,'2026-01-26 12:20:28','2026-01-26 12:20:28'),
  (166,'ORD17694114321484071','8d112df6-b2fc-437d-94d3-7500dc553f34','text_consultation','图文问诊',39.00,'pending_payment','moke','2026-01-26 15:10:32',NULL,170,'2026-01-26 15:10:32','2026-01-26 15:13:02'),
  (167,'ORD17694119470311163','8d112df6-b2fc-437d-94d3-7500dc553f34','text_consultation','图文问诊',39.00,'paid','moke','2026-01-26 15:19:09',NULL,171,'2026-01-26 15:19:07','2026-01-26 15:19:09'),
  (168,'ORD17723447717516531','8d112df6-b2fc-437d-94d3-7500dc553f34','text_consultation','图文问诊',39.00,'paid','moke','2026-03-01 13:59:33',NULL,172,'2026-03-01 13:59:31','2026-03-01 13:59:33');

/*!40000 ALTER TABLE `consultation_orders` ENABLE KEYS */;
UNLOCK TABLES;


# 转储表 customer_service_tickets
# ------------------------------------------------------------

DROP TABLE IF EXISTS `customer_service_tickets`;

CREATE TABLE `customer_service_tickets` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` varchar(255) NOT NULL COMMENT '关联APP用户',
  `type` enum('咨询','纠纷','投诉','建议') NOT NULL,
  `title` varchar(200) NOT NULL,
  `content` text NOT NULL,
  `status` enum('待处理','处理中','已解决','已关闭') DEFAULT '待处理',
  `priority` enum('低','中','高','紧急') DEFAULT '中',
  `assigned_admin_id` int DEFAULT NULL COMMENT '指派的处理人',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

LOCK TABLES `customer_service_tickets` WRITE;
/*!40000 ALTER TABLE `customer_service_tickets` DISABLE KEYS */;

INSERT INTO `customer_service_tickets` (`id`, `user_id`, `type`, `title`, `content`, `status`, `priority`, `assigned_admin_id`, `created_at`, `updated_at`)
VALUES
  (1,'test_user_001','咨询','关于药品用量的咨询','你好，我想问一下感冒灵颗粒一天吃几次？','待处理','中',NULL,'2026-03-01 16:52:05','2026-03-01 16:52:05'),
  (2,'test_user_001','投诉','物流配送太慢','我的药品已经下单3天了还没送到。','处理中','高',2,'2026-03-01 16:52:05','2026-03-01 21:42:50'),
  (3,'test_user_001','建议','增加更多科室','希望增加中医科的在线问诊功能。','已解决','低',2,'2026-03-01 16:52:05','2026-03-01 21:31:01');

/*!40000 ALTER TABLE `customer_service_tickets` ENABLE KEYS */;
UNLOCK TABLES;


# 转储表 departments
# ------------------------------------------------------------

DROP TABLE IF EXISTS `departments`;

CREATE TABLE `departments` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '科室类别的名称',
  `description` text COLLATE utf8mb4_unicode_ci COMMENT '科室类别的描述',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='存储医院科室的大类信息';

LOCK TABLES `departments` WRITE;
/*!40000 ALTER TABLE `departments` DISABLE KEYS */;

INSERT INTO `departments` (`id`, `name`, `description`, `created_at`, `updated_at`)
VALUES
  (1,'内科','负责诊断和治疗各种内科疾病','2025-12-19 10:38:02','2025-12-19 10:38:02'),
  (2,'外科','负责手术及创伤处理等','2025-12-19 10:38:02','2025-12-19 10:38:02'),
  (3,'妇产科','专注于女性生殖健康、妊娠分娩等','2025-12-19 10:38:02','2025-12-19 10:38:02'),
  (4,'儿科','专门为儿童提供医疗服务','2025-12-19 10:38:02','2025-12-19 10:38:02'),
  (5,'医技科室','提供医学检验、影像诊断等辅助服务','2025-12-19 10:38:02','2025-12-19 10:38:02');

/*!40000 ALTER TABLE `departments` ENABLE KEYS */;
UNLOCK TABLES;


# 转储表 drugOrder
# ------------------------------------------------------------

DROP TABLE IF EXISTS `drugOrder`;

CREATE TABLE `drugOrder` (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '订单主键ID',
  `user_id` varchar(255) DEFAULT NULL COMMENT '关联用户表的用户ID',
  `order_no` varchar(50) NOT NULL COMMENT '订单号',
  `order_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '下单时间',
  `total_price` decimal(12,2) NOT NULL COMMENT '订单总金额',
  `phone` varchar(20) DEFAULT NULL COMMENT '下单用户手机号',
  `receiver_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '收货人姓名',
  `city` varchar(100) DEFAULT NULL COMMENT '收货城市',
  `district` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '收货区域',
  `street_address` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci COMMENT '收货详细地址',
  `status` tinyint DEFAULT '0' COMMENT '订单状态 (0-待支付, 1-已支付, 2-配送中, 3-已完成, -1-已取消)',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT '记录创建时间',
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '记录更新时间',
  `province` varchar(100) DEFAULT NULL COMMENT '收货省',
  PRIMARY KEY (`id`),
  UNIQUE KEY `order_no` (`order_no`),
  KEY `idx_user_id` (`user_id`) COMMENT '用户ID索引',
  KEY `idx_order_no` (`order_no`) COMMENT '订单号索引',
  KEY `idx_order_time` (`order_time`) COMMENT '下单时间索引',
  KEY `idx_status` (`status`) COMMENT '订单状态索引',
  KEY `idx_phone` (`phone`) COMMENT '手机号索引',
  KEY `idx_consignee` (`receiver_name`) COMMENT '收货人姓名索引',
  KEY `idx_city` (`city`) COMMENT '收货城市索引',
  KEY `idx_created_at` (`created_at`) COMMENT '创建时间索引',
  CONSTRAINT `fk_drugorder_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

LOCK TABLES `drugOrder` WRITE;
/*!40000 ALTER TABLE `drugOrder` DISABLE KEYS */;

INSERT INTO `drugOrder` (`id`, `user_id`, `order_no`, `order_time`, `total_price`, `phone`, `receiver_name`, `city`, `district`, `street_address`, `status`, `created_at`, `updated_at`, `province`)
VALUES
  (5,'8d112df6-b2fc-437d-94d3-7500dc553f34','ORD1769145626747196','2026-01-23 13:20:31',118.00,'15260260283','林微笑','福州市','马尾区','阳光学院西15',-1,'2026-01-23 13:20:31','2026-01-23 13:24:28','福建省'),
  (6,'8d112df6-b2fc-437d-94d3-7500dc553f34','ORD17693921808891112','2026-01-26 09:49:41',118.00,'15260260283','林微笑','福州市','马尾区','阳光学院西15',0,'2026-01-26 09:49:41','2026-01-26 09:49:41','福建省');

/*!40000 ALTER TABLE `drugOrder` ENABLE KEYS */;
UNLOCK TABLES;


# 转储表 drugOrder_info
# ------------------------------------------------------------

DROP TABLE IF EXISTS `drugOrder_info`;

CREATE TABLE `drugOrder_info` (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键',
  `order_no` varchar(50) NOT NULL COMMENT '关联drugOrder表的order_no',
  `drug_code` varchar(50) NOT NULL COMMENT '药品编码',
  `num` int NOT NULL DEFAULT '1' COMMENT '购买数量',
  `unit_price` decimal(10,2) NOT NULL COMMENT '购买时的单价',
  `specification` varchar(255) NOT NULL COMMENT '药品单位',
  `image_url` varchar(255) NOT NULL COMMENT '药品图片',
  `comment` varchar(255) NOT NULL COMMENT '药品介绍',
  `description` varchar(255) NOT NULL COMMENT '药品功能',
  `manufacturer` varchar(244) NOT NULL COMMENT '生产地址',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`),
  KEY `idx_order_no` (`order_no`) COMMENT '订单ID索引',
  KEY `idx_drug_code` (`drug_code`) COMMENT '药品编码索引',
  KEY `idx_created_at` (`created_at`) COMMENT '创建时间索引',
  CONSTRAINT `fk_drugorderinfo_order_id` FOREIGN KEY (`order_no`) REFERENCES `drugOrder` (`order_no`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

LOCK TABLES `drugOrder_info` WRITE;
/*!40000 ALTER TABLE `drugOrder_info` DISABLE KEYS */;

INSERT INTO `drugOrder_info` (`id`, `order_no`, `drug_code`, `num`, `unit_price`, `specification`, `image_url`, `comment`, `description`, `manufacturer`, `created_at`)
VALUES
  (13,'ORD1769145626747196','43',3,15.00,'','https://picsum.photos/800/600','中成药，抗疫','清瘟解毒，宣肺泄热。用于治疗流行性感冒属热毒袭肺证。','石家庄以岭药业股份有限公司','2026-01-23 13:20:31'),
  (14,'ORD1769145626747196','47',1,45.00,'','https://picsum.photos/800/600','中成药，疏肝解郁','疏肝健脾，养血调经。用于肝郁脾虚所致的郁闷不舒、胸胁胀痛、头晕目眩、食欲减退、月经不调。','北京同仁堂科技发展股份有限公司','2026-01-23 13:20:31'),
  (15,'ORD1769145626747196','48',1,28.00,'','https://picsum.photos/800/600','中成药，健脾养血','益气健脾，养血安神。用于心脾两虚，气短心悸，失眠多梦，头昏头晕，肢倦乏力，食欲不振。','北京同仁堂科技发展股份有限公司','2026-01-23 13:20:31'),
  (16,'ORD17693921808891112','43',3,15.00,'','https://picsum.photos/800/600','中成药，抗疫','清瘟解毒，宣肺泄热。用于治疗流行性感冒属热毒袭肺证。','石家庄以岭药业股份有限公司','2026-01-26 09:49:41'),
  (17,'ORD17693921808891112','47',1,45.00,'','https://picsum.photos/800/600','中成药，疏肝解郁','疏肝健脾，养血调经。用于肝郁脾虚所致的郁闷不舒、胸胁胀痛、头晕目眩、食欲减退、月经不调。','北京同仁堂科技发展股份有限公司','2026-01-26 09:49:41'),
  (18,'ORD17693921808891112','48',1,28.00,'','https://picsum.photos/800/600','中成药，健脾养血','益气健脾，养血安神。用于心脾两虚，气短心悸，失眠多梦，头昏头晕，肢倦乏力，食欲不振。','北京同仁堂科技发展股份有限公司','2026-01-26 09:49:41');

/*!40000 ALTER TABLE `drugOrder_info` ENABLE KEYS */;
UNLOCK TABLES;


# 转储表 familyfiles
# ------------------------------------------------------------

DROP TABLE IF EXISTS `familyfiles`;

CREATE TABLE `familyfiles` (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键',
  `user_id` varchar(255) NOT NULL COMMENT '所属用户ID（哪个用户添加的这个家庭成员）',
  `real_name` varchar(50) NOT NULL COMMENT '家庭成员真实姓名',
  `birthday` date DEFAULT NULL COMMENT '出生日期',
  `gender` char(1) DEFAULT '0' COMMENT '0-未设置，1-男，2-女',
  `id_card` varchar(255) DEFAULT NULL COMMENT '身份证号码',
  `id_card_encryp` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '加密身份证号码',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_id_card` (`user_id`,`id_card_encryp`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_id_card_hash` (`id_card_encryp`),
  CONSTRAINT `familyfiles_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='家庭成员档案表';

LOCK TABLES `familyfiles` WRITE;
/*!40000 ALTER TABLE `familyfiles` DISABLE KEYS */;

INSERT INTO `familyfiles` (`id`, `user_id`, `real_name`, `birthday`, `gender`, `id_card`, `id_card_encryp`, `created_at`, `updated_at`)
VALUES
  (4,'8d112df6-b2fc-437d-94d3-7500dc553f34','林笑笑','2000-01-01','1','U2FsdGVkX19i2wqI72P4NopDIUE8IFygUM8NYGPoosFuTX09RMnGdpAIKWggUud9','U2FsdGVkX19i2wqI72P4NopDIUE8IFygUM8NYGPoosFuTX09RMnGdpAIKWggUud9','2025-12-09 20:26:24','2026-01-22 10:43:03'),
  (5,'8d112df6-b2fc-437d-94d3-7500dc553f34','林笑微','2000-01-01','2','U2FsdGVkX19cwSgTeqw/tGn/bNHG6SI2pbxwuvY+IeC476gZs8bOdrWfpeKDlZa8','U2FsdGVkX19cwSgTeqw/tGn/bNHG6SI2pbxwuvY+IeC476gZs8bOdrWfpeKDlZa8','2025-12-19 12:41:39','2025-12-19 12:41:39');

/*!40000 ALTER TABLE `familyfiles` ENABLE KEYS */;
UNLOCK TABLES;


# 转储表 medicine_prices_stocks
# ------------------------------------------------------------

DROP TABLE IF EXISTS `medicine_prices_stocks`;

CREATE TABLE `medicine_prices_stocks` (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '库存价格记录唯一标识',
  `medicine_id` int NOT NULL COMMENT '关联药品ID，外键关联 medicines.id',
  `stock_quantity` int NOT NULL DEFAULT '0' COMMENT '当前库存数量',
  `price` decimal(10,2) NOT NULL COMMENT '当前单价 (精确到分)',
  `min_stock_threshold` int DEFAULT '0' COMMENT '最低库存预警阈值 (可选)',
  `comment` text COLLATE utf8mb4_unicode_ci COMMENT '备注信息',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间戳',
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间戳 (库存或价格变化时更新)',
  `supplier_id` int DEFAULT NULL COMMENT '关联供应商ID',
  PRIMARY KEY (`id`),
  KEY `medicine_id` (`medicine_id`),
  CONSTRAINT `medicine_prices_stocks_ibfk_1` FOREIGN KEY (`medicine_id`) REFERENCES `medicines` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='药品库存与价格表';

LOCK TABLES `medicine_prices_stocks` WRITE;
/*!40000 ALTER TABLE `medicine_prices_stocks` DISABLE KEYS */;

INSERT INTO `medicine_prices_stocks` (`id`, `medicine_id`, `stock_quantity`, `price`, `min_stock_threshold`, `comment`, `created_at`, `updated_at`, `supplier_id`)
VALUES
  (1,1,100,15.80,10,'库存充足','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (2,2,250,22.50,20,'热销中','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (3,3,180,8.90,15,'基础解热镇痛','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (4,4,75,45.00,5,'抗生素需处方','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (5,5,120,28.00,10,'胃病常用药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (6,6,90,35.00,8,'降压药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (7,7,110,42.00,10,'降压药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (8,8,60,38.00,5,'糖尿病用药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (9,9,130,48.00,12,'降脂药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (10,10,200,65.00,15,'抗血栓','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (11,11,85,33.00,7,'复方降压','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (12,12,95,40.00,9,'降压药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (13,13,70,30.00,6,'胃病用药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (14,14,150,18.00,10,'抗菌药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (15,15,300,12.50,20,'止泻药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (16,16,40,150.00,2,'精神类药物','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (17,17,55,25.00,5,'抗癫痫药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (18,18,160,15.00,10,'促消化','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (19,19,88,29.00,8,'胃病用药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (20,20,400,5.50,30,'抗厌氧菌','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (21,21,115,32.00,10,'抗生素','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (22,22,105,27.00,8,'抗生素','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (23,23,35,180.00,2,'精神类药物','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (24,24,45,120.00,3,'精神类药物','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (25,25,78,35.00,6,'降糖药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (26,26,65,52.00,5,'复方降糖','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (27,27,125,45.00,10,'哮喘用药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (28,28,80,180.00,5,'哮喘控制','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (29,29,140,28.00,12,'抗过敏','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (30,30,170,18.00,15,'抗过敏','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (31,31,220,8.50,18,'抗过敏','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (32,32,500,3.00,40,'补充维生素','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (33,33,480,2.50,35,'补充维生素','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (34,34,400,5.00,30,'补充维生素','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (35,35,200,12.00,10,'备孕用药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (36,36,180,25.00,15,'补钙剂','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (37,37,90,40.00,8,'护肝药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (38,38,30,350.00,2,'抗乙肝','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (39,39,45,280.00,3,'抗乙肝','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (40,40,60,180.00,4,'抗乙肝','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (41,41,100,75.00,8,'抗流感','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (42,42,350,28.00,25,'中成药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (43,43,420,15.00,30,'中成药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (44,44,380,12.00,25,'中成药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (45,45,300,22.00,20,'中成药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (46,46,320,20.00,20,'中成药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (47,47,280,45.00,18,'中成药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL),
  (48,48,190,28.00,15,'中成药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL);

/*!40000 ALTER TABLE `medicine_prices_stocks` ENABLE KEYS */;
UNLOCK TABLES;


# 转储表 medicines
# ------------------------------------------------------------

DROP TABLE IF EXISTS `medicines`;

CREATE TABLE `medicines` (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '药品唯一标识',
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '药品名称',
  `description` text COLLATE utf8mb4_unicode_ci COMMENT '药品详细描述',
  `manufacturer` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '生产厂家',
  `specification` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '规格 (e.g., "10mg x 10片")',
  `unit` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '单位 (e.g., "盒", "瓶", "支")',
  `image_url` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '药品图片 URL',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '药品状态 (1=上架, 0=下架, 2=售罄)',
  `comment` text COLLATE utf8mb4_unicode_ci COMMENT '备注信息',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间戳',
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间戳 (记录基本信息变更)',
  `contraindications` text COLLATE utf8mb4_unicode_ci COMMENT '禁忌信息',
  `audit_status` tinyint DEFAULT '1' COMMENT '审核状态: 0-待审, 1-过审, 2-驳回',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='药品信息主表';

LOCK TABLES `medicines` WRITE;
/*!40000 ALTER TABLE `medicines` DISABLE KEYS */;

INSERT INTO `medicines` (`id`, `name`, `description`, `manufacturer`, `specification`, `unit`, `image_url`, `status`, `comment`, `created_at`, `updated_at`, `contraindications`, `audit_status`)
VALUES
  (1,'阿司匹林肠溶片','用于缓解轻度至中度疼痛如头痛、牙痛、神经痛、肌肉痛及月经痛，也用于感冒和流感等退热。','拜耳医药保健有限公司','100mg*30片/盒','盒','https://picsum.photos/800/600',1,'经典解热镇痛药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (2,'布洛芬缓释胶囊','用于缓解各种慢性关节炎的急性发作或持续性的关节肿痛症状，无活动性消化道溃疡的成人患者。','中美天津史克制药有限公司','0.3g*20粒/盒','盒','https://picsum.photos/800/600',1,'非甾体抗炎药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (3,'对乙酰氨基酚片','用于普通感冒或流行性感冒引起的发热，也用于缓解轻至中度疼痛如头痛、关节痛、偏头痛、牙痛、肌肉痛、神经痛、痛经。','西安杨森制药有限公司','0.5g*10片/板','盒','https://picsum.photos/800/600',1,'儿童也可使用','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (4,'头孢克肟胶囊','本品适用于敏感菌所致的咽炎、扁桃体炎、支气管炎、肺炎、中耳炎、副鼻窦炎、尿路感染、肾盂肾炎、膀胱炎、淋球菌性尿道炎、胆囊炎、胆管炎。','第一三共制药(上海)有限公司','50mg*12粒/盒','盒','https://picsum.photos/800/600',1,'广谱抗生素','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (5,'奥美拉唑肠溶胶囊','适用于胃溃疡、十二指肠溃疡、应激性溃疡、反流性食管炎和卓-艾综合征（胃泌素瘤）。','阿斯利康制药有限公司','20mg*14粒/盒','盒','https://picsum.photos/800/600',1,'质子泵抑制剂','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (6,'硝苯地平控释片','高血压、慢性稳定型心绞痛（劳累性心绞痛）。','拜耳医药保健有限公司','30mg*7片/盒','盒','https://picsum.photos/800/600',1,'钙离子拮抗剂','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (7,'缬沙坦胶囊','治疗轻、中度原发性高血压。','诺华制药有限公司','80mg*7粒/盒','盒','https://picsum.photos/800/600',1,'血管紧张素II受体拮抗剂','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (8,'格列齐特缓释片','用于2型糖尿病。','施维雅(天津)制药有限公司','30mg*30片/盒','盒','https://picsum.photos/800/600',1,'降糖药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (9,'阿托伐他汀钙片','高胆固醇血症和冠心病。','辉瑞制药有限公司','20mg*7片/盒','盒','https://picsum.photos/800/600',1,'调血脂药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (10,'氯吡格雷硫酸氢盐片','预防动脉粥样硬化血栓形成事件。','赛诺菲(北京)制药有限公司','75mg*7片/盒','盒','https://picsum.photos/800/600',1,'抗血小板药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (11,'氨氯地平贝那普利片','用于治疗高血压。','辉瑞制药有限公司','5mg*7片/盒','盒','https://picsum.photos/800/600',1,'复方降压药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (12,'厄贝沙坦片','用于治疗原发性高血压。','赛诺菲(杭州)制药有限公司','0.15g*7片/盒','盒','https://picsum.photos/800/600',1,'ARB类降压药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (13,'泮托拉唑钠肠溶胶囊','适用于十二指肠溃疡、胃溃疡、中重度反流性食管炎和幽门螺杆菌感染的治疗。','武汉远大制药集团','40mg*7粒/盒','盒','https://picsum.photos/800/600',1,'另一种PPI','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (14,'左氧氟沙星片','用于治疗敏感菌株引起的感染，如呼吸道感染、泌尿生殖道感染、皮肤软组织感染等。','扬子江药业集团','0.1g*6片/盒','盒','https://picsum.photos/800/600',1,'喹诺酮类抗菌药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (15,'蒙脱石散','成人及儿童急、慢性腹泻。','博福-益普生(天津)制药有限公司','3g*10袋/盒','盒','https://picsum.photos/800/600',1,'止泻药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (16,'奥氮平片','精神分裂症。','礼来苏州制药有限公司','5mg*28片/盒','盒','https://picsum.photos/800/600',1,'抗精神病药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (17,'丙戊酸钠缓释片','癫痫、躁狂症。','常州四药制药有限公司','0.5g*30片/盒','盒','https://picsum.photos/800/600',1,'抗癫痫药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (18,'多潘立酮片','由胃排空延缓、胃食道反流、食道炎引起的消化不良症状。','西安杨森制药有限公司','10mg*30片/盒','盒','https://picsum.photos/800/600',1,'促胃肠动力药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (19,'雷贝拉唑钠肠溶片','用于胃溃疡、十二指肠溃疡、吻合口溃疡、反流性食管炎、卓-艾综合征。','重庆华邦制药有限公司','10mg*7片/盒','盒','https://picsum.photos/800/600',1,'新一代PPI','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (20,'甲硝唑片','用于治疗肠道和肠外阿米巴病、阴道滴虫病、小袋虫病、贾第虫病等。','山东鲁抗医药股份有限公司','0.2g*100片/瓶','瓶','https://picsum.photos/800/600',1,'抗厌氧菌药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (21,'阿奇霉素分散片','用于敏感细菌所引起的感染：支气管炎、肺炎等下呼吸道感染；皮肤和软组织感染等。','浙江亚太药业股份有限公司','0.25g*6片/盒','盒','https://picsum.photos/800/600',1,'大环内酯类抗生素','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (22,'罗红霉素胶囊','适用于敏感菌株引起的感染，如上呼吸道感染、下呼吸道感染、皮肤及软组织感染等。','丽珠集团丽珠制药厂','150mg*12粒/盒','盒','https://picsum.photos/800/600',1,'大环内酯类抗生素','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (23,'利培酮片','用于治疗急性和慢性精神分裂症以及其它各种精神病性状态的明显的阳性症状和阴性症状。','西安杨森制药有限公司','1mg*20片/盒','盒','https://picsum.photos/800/600',1,'抗精神病药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (24,'富马酸喹硫平片','精神分裂症和双相情感障碍的抑郁发作。','阿斯利康制药有限公司','25mg*60片/盒','盒','https://picsum.photos/800/600',1,'抗精神病药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (25,'阿卡波糖片','配合饮食控制治疗2型糖尿病。','拜耳医药保健有限公司','50mg*30片/盒','盒','https://picsum.photos/800/600',1,'α-葡萄糖苷酶抑制剂','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (26,'二甲双胍格列齐特胶囊','用于治疗2型糖尿病。','施维雅(天津)制药有限公司','每粒含二甲双胍0.25g与格列齐特40mg*30粒/盒','盒','https://picsum.photos/800/600',1,'复方降糖药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (27,'沙丁胺醇气雾剂','适用于支气管哮喘、慢性喘息性支气管炎、阻塞性肺气肿和慢性支气管炎等。','葛兰素史克(中国)投资有限公司','100μg*200喷/瓶','瓶','https://picsum.photos/800/600',1,'支气管扩张剂','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (28,'布地奈德福莫特罗粉吸入剂','适用于需要联合应用吸入皮质激素和长效β2-受体激动剂的哮喘患者的常规治疗。','阿斯利康制药有限公司','160μg/4.5μg*60吸/盒','盒','https://picsum.photos/800/600',1,'哮喘控制药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (29,'孟鲁司特钠片','本品适用于成人和1岁以上儿童哮喘的预防和长期治疗。','默沙东(中国)投资有限公司','10mg*5片/盒','盒','https://picsum.photos/800/600',1,'白三烯受体拮抗剂','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (30,'马来酸氯苯那敏片','本品适用于过敏性鼻炎、血管舒缩性鼻炎、过敏性结膜炎、荨麻疹、枯草热等。','天津金耀药业有限公司','4mg*100片/瓶','瓶','https://picsum.photos/800/600',1,'抗组胺药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (31,'西替利嗪片','季节性过敏性鼻炎、常年性过敏性鼻炎、过敏性结膜炎及过敏性荨麻疹。','西安杨森制药有限公司','10mg*12片/盒','盒','https://picsum.photos/800/600',1,'第二代抗组胺药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (32,'氯雷他定片','用于缓解过敏性鼻炎有关的症状，如喷嚏、流涕、鼻痒、鼻塞以及眼部痒及烧灼感。','拜耳医药保健有限公司','10mg*6片/盒','盒','https://picsum.photos/800/600',1,'长效抗组胺药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (33,'维生素C片','用于预防和治疗坏血病，也可用于各种急慢性传染性疾病及紫癜等辅助治疗。','东北制药集团沈阳第一制药有限公司','0.1g*100片/瓶','瓶','https://picsum.photos/800/600',1,'补充维生素C','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (34,'维生素B1片','用于预防和治疗维生素B1缺乏症，如脚气病、神经炎等。','东北制药集团沈阳第一制药有限公司','10mg*100片/瓶','瓶','https://picsum.photos/800/600',1,'补充维生素B1','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (35,'复合维生素B片','用于防治B族维生素缺乏所致的各种疾病。','哈药集团制药总厂','复方*100片/瓶','瓶','https://picsum.photos/800/600',1,'补充B族维生素','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (36,'叶酸片','用于预防胎儿先天性神经管畸形。','北大医药股份有限公司','0.4mg*31片/盒','盒','https://picsum.photos/800/600',1,'备孕/孕期用药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (37,'碳酸钙D3片','用于妊娠和哺乳期妇女、老年人、儿童钙的补充。','惠氏制药有限公司','每片含碳酸钙0.6g与维生素D3 125IU*30片/盒','盒','https://picsum.photos/800/600',1,'补钙剂','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (38,'甘草酸二铵肠溶胶囊','本品适用于伴有谷丙转氨酶升高的急、慢性肝炎的治疗。','正大天晴药业集团股份有限公司','50mg*30粒/盒','盒','https://picsum.photos/800/600',1,'护肝药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (39,'恩替卡韦分散片','本品适用于病毒复制活跃，血清转氨酶ALT持续升高或肝脏组织学显示有活动性病变的慢性成人乙型肝炎的治疗。','中美上海施贵宝制药有限公司','0.5mg*7片/盒','盒','https://picsum.photos/800/600',1,'抗乙肝病毒药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (40,'替比夫定片','用于有病毒复制证据以及有血清ALT或AST持续升高或肝组织活动性病变证据的慢性乙型肝炎成人患者的治疗。','北京诺华制药有限公司','600mg*7片/盒','盒','https://picsum.photos/800/600',1,'抗乙肝病毒药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (41,'拉米夫定片','用于慢性乙型肝炎的治疗。','葛兰素史克(中国)投资有限公司','100mg*14片/盒','盒','https://picsum.photos/800/600',1,'抗乙肝病毒药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (42,'磷酸奥司他韦颗粒','用于成人和1岁及1岁以上儿童的甲型和乙型流感的治疗。','宜昌长江药业有限公司','15mg(以奥司他韦计)*10袋/盒','盒','https://picsum.photos/800/600',1,'抗流感病毒药','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (43,'连花清瘟胶囊','清瘟解毒，宣肺泄热。用于治疗流行性感冒属热毒袭肺证。','石家庄以岭药业股份有限公司','0.35g*48粒/盒','盒','https://picsum.photos/800/600',1,'中成药，抗疫','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (44,'板蓝根颗粒','清热解毒，凉血利咽。用于肺胃热盛所致的咽喉肿痛、口咽干燥。','广州白云山中一药业有限公司','10g*20袋/盒','盒','https://picsum.photos/800/600',1,'中成药，清热解毒','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (45,'牛黄解毒片','清热解毒。用于火热内盛，咽喉肿痛，牙龈肿痛，口舌生疮，目赤肿痛。','广州白云山中一药业有限公司','0.3g*10片*2板/盒','盒','https://picsum.photos/800/600',1,'中成药，清热解毒','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (46,'六味地黄丸','滋阴补肾。用于肾阴亏损，头晕耳鸣，腰膝酸软，骨蒸潮热，盗汗遗精。','北京同仁堂科技发展股份有限公司','6g*10丸/盒','盒','https://picsum.photos/800/600',1,'中成药，滋补肾阴','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (47,'逍遥丸','疏肝健脾，养血调经。用于肝郁脾虚所致的郁闷不舒、胸胁胀痛、头晕目眩、食欲减退、月经不调。','北京同仁堂科技发展股份有限公司','6g*10丸/盒','盒','https://picsum.photos/800/600',1,'中成药，疏肝解郁','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1),
  (48,'归脾丸','益气健脾，养血安神。用于心脾两虚，气短心悸，失眠多梦，头昏头晕，肢倦乏力，食欲不振。','北京同仁堂科技发展股份有限公司','6g*10丸/盒','盒','https://picsum.photos/800/600',1,'中成药，健脾养血','2026-01-13 14:15:52','2026-01-13 14:15:52',NULL,1);

/*!40000 ALTER TABLE `medicines` ENABLE KEYS */;
UNLOCK TABLES;


# 转储表 permissions
# ------------------------------------------------------------

DROP TABLE IF EXISTS `permissions`;

CREATE TABLE `permissions` (
  `id` int NOT NULL AUTO_INCREMENT,
  `perm_name` varchar(100) NOT NULL COMMENT '权限名',
  `perm_code` varchar(100) NOT NULL COMMENT '权限编码 (如: drug:edit)',
  `parent_id` int DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `perm_code` (`perm_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;



# 转储表 role_permissions
# ------------------------------------------------------------

DROP TABLE IF EXISTS `role_permissions`;

CREATE TABLE `role_permissions` (
  `role_id` int NOT NULL,
  `permission_id` int NOT NULL,
  PRIMARY KEY (`role_id`,`permission_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;



# 转储表 roles
# ------------------------------------------------------------

DROP TABLE IF EXISTS `roles`;

CREATE TABLE `roles` (
  `id` int NOT NULL AUTO_INCREMENT,
  `role_name` varchar(50) NOT NULL COMMENT '角色名称(如:超级管理员, 药师)',
  `role_code` varchar(50) NOT NULL COMMENT '角色编码',
  PRIMARY KEY (`id`),
  UNIQUE KEY `role_code` (`role_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;



# 转储表 sub_departments
# ------------------------------------------------------------

DROP TABLE IF EXISTS `sub_departments`;

CREATE TABLE `sub_departments` (
  `id` int NOT NULL AUTO_INCREMENT,
  `department_id` int NOT NULL COMMENT '所属科室类别的ID',
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '子科室的名称',
  `description` text COLLATE utf8mb4_unicode_ci COMMENT '子科室的描述',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `fk_sub_dept_to_dept` (`department_id`),
  CONSTRAINT `fk_sub_dept_to_dept` FOREIGN KEY (`department_id`) REFERENCES `departments` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='存储医院的具体科室信息，并关联到 departments 表';

LOCK TABLES `sub_departments` WRITE;
/*!40000 ALTER TABLE `sub_departments` DISABLE KEYS */;

INSERT INTO `sub_departments` (`id`, `department_id`, `name`, `description`, `created_at`, `updated_at`)
VALUES
  (1,1,'心血管内科','诊治心脏与血管相关疾病','2025-12-19 10:38:02','2025-12-19 10:38:02'),
  (2,1,'呼吸内科','诊治肺部及呼吸道疾病','2025-12-19 10:38:02','2025-12-19 10:38:02'),
  (3,1,'消化内科','诊治食管、胃、肠、肝胆胰等消化系统疾病','2025-12-19 10:38:02','2025-12-19 10:38:02'),
  (4,1,'内分泌科','诊治糖尿病、甲状腺疾病等内分泌代谢病','2025-12-19 10:38:02','2025-12-19 10:38:02'),
  (5,1,'肾内科','诊治肾脏疾病','2025-12-19 10:38:02','2025-12-19 10:38:02'),
  (6,1,'神经内科','诊治脑、脊髓及周围神经系统疾病','2025-12-19 10:38:02','2025-12-19 10:38:02'),
  (7,2,'普通外科','进行常规的腹部、甲状腺、乳腺等手术','2025-12-19 10:38:02','2025-12-19 10:38:02'),
  (8,2,'骨科','诊治骨折、关节疾病、脊柱疾病等','2025-12-19 10:38:02','2025-12-19 10:38:02'),
  (9,2,'心胸外科','进行心脏、胸部手术','2025-12-19 10:38:02','2025-12-19 10:38:02'),
  (10,2,'神经外科','进行脑部、脊髓手术','2025-12-19 10:38:02','2025-12-19 10:38:02'),
  (11,3,'妇科','诊治女性生殖器官疾病','2025-12-19 10:38:02','2025-12-19 10:38:02'),
  (12,3,'产科','负责孕期保健、分娩及产后护理','2025-12-19 10:38:02','2025-12-19 10:38:02'),
  (13,4,'小儿内科','诊治儿童常见病、多发病','2025-12-19 10:38:02','2025-12-19 10:38:02'),
  (14,4,'新生儿科','专门负责新生儿的医疗护理','2025-12-19 10:38:02','2025-12-19 10:38:02'),
  (15,5,'放射科','进行X光、CT、MRI等影像学检查','2025-12-19 10:38:02','2025-12-19 10:38:02'),
  (16,5,'检验科','进行血液、尿液等各种医学检验','2025-12-19 10:38:02','2025-12-19 10:38:02'),
  (17,5,'药剂科','负责药品的调配与管理','2025-12-19 10:38:02','2025-12-19 10:38:02');

/*!40000 ALTER TABLE `sub_departments` ENABLE KEYS */;
UNLOCK TABLES;


# 转储表 ticket_messages
# ------------------------------------------------------------

DROP TABLE IF EXISTS `ticket_messages`;

CREATE TABLE `ticket_messages` (
  `id` int NOT NULL AUTO_INCREMENT,
  `ticket_id` int NOT NULL COMMENT '关联工单ID',
  `sender_id` varchar(255) NOT NULL COMMENT '发送者ID (管理员ID或用户ID)',
  `sender_type` enum('USER','ADMIN') NOT NULL COMMENT '发送者类型',
  `content` text NOT NULL COMMENT '消息内容',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_ticket_id` (`ticket_id`),
  KEY `idx_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

LOCK TABLES `ticket_messages` WRITE;
/*!40000 ALTER TABLE `ticket_messages` DISABLE KEYS */;

INSERT INTO `ticket_messages` (`id`, `ticket_id`, `sender_id`, `sender_type`, `content`, `created_at`)
VALUES
  (1,3,'2','ADMIN','什么情况','2026-03-01 16:59:37'),
  (2,3,'2','ADMIN','666','2026-03-01 21:02:30'),
  (3,3,'2','ADMIN','🤣怎么样','2026-03-01 21:22:43'),
  (4,3,'0','ADMIN','本次会话已结束，感谢您的咨询。','2026-03-01 21:31:01');

/*!40000 ALTER TABLE `ticket_messages` ENABLE KEYS */;
UNLOCK TABLES;


# 转储表 user_address
# ------------------------------------------------------------

DROP TABLE IF EXISTS `user_address`;

CREATE TABLE `user_address` (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` varchar(255) NOT NULL COMMENT '所属用户ID，关联users表的user_id',
  `receiver_name` varchar(50) NOT NULL COMMENT '收货人姓名',
  `phone` varchar(20) NOT NULL COMMENT '收货人手机号，支持国际格式',
  `country` varchar(2) DEFAULT 'CN' COMMENT '国家代码，ISO 3166-1 alpha-2格式，默认中国',
  `province` varchar(50) NOT NULL COMMENT '省份/自治区/直辖市',
  `city` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '城市',
  `district` varchar(50) NOT NULL COMMENT '区/县',
  `street_address` varchar(500) NOT NULL COMMENT '详细地址，包含街道、门牌号等信息',
  `postal_code` varchar(20) DEFAULT NULL COMMENT '邮政编码，国内6位，国际最长20位',
  `is_default` tinyint(1) DEFAULT '0' COMMENT '是否为默认地址：true-是，false-否',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '记录创建时间',
  `updated_at` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '记录最后修改时间',
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`) COMMENT '按用户ID查询地址的索引',
  KEY `idx_user_default` (`user_id`,`is_default`) COMMENT '查询用户默认地址的联合索引',
  CONSTRAINT `user_address_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='用户收货地址表，存储用户的配送地址信息';

LOCK TABLES `user_address` WRITE;
/*!40000 ALTER TABLE `user_address` DISABLE KEYS */;

INSERT INTO `user_address` (`id`, `user_id`, `receiver_name`, `phone`, `country`, `province`, `city`, `district`, `street_address`, `postal_code`, `is_default`, `created_at`, `updated_at`)
VALUES
  (1,'8d112df6-b2fc-437d-94d3-7500dc553f34','林微笑','15260260283','CN','福建省','福州市','马尾区','阳光学院西15',NULL,0,'2025-12-16 16:41:05','2025-12-17 19:47:53'),
  (3,'8d112df6-b2fc-437d-94d3-7500dc553f34','林微笑','15260260283','CN','福建省','福州市','仓山区','夏沁苑',NULL,0,'2026-01-22 11:22:52','2026-01-22 11:22:52');

/*!40000 ALTER TABLE `user_address` ENABLE KEYS */;
UNLOCK TABLES;


# 转储表 user_follow
# ------------------------------------------------------------

DROP TABLE IF EXISTS `user_follow`;

CREATE TABLE `user_follow` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '主键，唯一标识每一条关注关系',
  `follower_id` varchar(255) NOT NULL COMMENT '关注者ID (发起关注的用户)',
  `followed_id` varchar(255) NOT NULL COMMENT '被关注者ID (被别人关注的用户)',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '关注关系建立的时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_follower_followed` (`follower_id`,`followed_id`),
  KEY `idx_follower_id` (`follower_id`),
  KEY `idx_followed_id` (`followed_id`),
  CONSTRAINT `fk_follow_followed` FOREIGN KEY (`followed_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_follow_follower` FOREIGN KEY (`follower_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='用户关注关系表，存储用户之间的关注信息';

LOCK TABLES `user_follow` WRITE;
/*!40000 ALTER TABLE `user_follow` DISABLE KEYS */;

INSERT INTO `user_follow` (`id`, `follower_id`, `followed_id`, `created_at`)
VALUES
  (30,'ba963de5-5c2d-4f6a-9c8c-53f901cf7694','8d112df6-b2fc-437d-94d3-7500dc553f34','2026-02-28 22:48:55'),
  (33,'8d112df6-b2fc-437d-94d3-7500dc553f34','ba963de5-5c2d-4f6a-9c8c-53f901cf7694','2026-03-01 10:54:51');

/*!40000 ALTER TABLE `user_follow` ENABLE KEYS */;
UNLOCK TABLES;


# 转储表 users
# ------------------------------------------------------------

DROP TABLE IF EXISTS `users`;

CREATE TABLE `users` (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键',
  `account` varchar(20) NOT NULL COMMENT '账号',
  `username` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `password` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '密码',
  `salt` varchar(50) NOT NULL COMMENT '随机盐',
  `email` varchar(20) NOT NULL COMMENT '邮箱',
  `avatar` varchar(255) DEFAULT NULL COMMENT '头像',
  `user_id` varchar(255) NOT NULL COMMENT '用户唯一ID',
  `birthday` date DEFAULT NULL COMMENT '出生日期',
  `real_name` varchar(50) DEFAULT NULL COMMENT '真实名字',
  `mobile` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '手机号码',
  `gender` char(1) DEFAULT '0' COMMENT '0-未设置，1-男，2-女',
  `status` char(1) DEFAULT '1' COMMENT '1-启用,0-禁用',
  `role` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT '0' COMMENT '0-普通用户，1-医生',
  `attention` int DEFAULT NULL COMMENT '关注',
  `fens` int NOT NULL DEFAULT '0' COMMENT '被关注的人数',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  `motto` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '签名',
  `title` varchar(255) DEFAULT NULL COMMENT '医生头衔',
  `hospital_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL COMMENT '医院',
  PRIMARY KEY (`id`),
  UNIQUE KEY `account` (`account`),
  UNIQUE KEY `user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='用户表';

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;

INSERT INTO `users` (`id`, `account`, `username`, `password`, `salt`, `email`, `avatar`, `user_id`, `birthday`, `real_name`, `mobile`, `gender`, `status`, `role`, `attention`, `fens`, `created_at`, `updated_at`, `motto`, `title`, `hospital_name`)
VALUES
  (1,'15260260283','15260260283','47a6cb4122cf2e0fd3a5a0b6eacdf6d649710d3ef62e0fc83a27747ada1a34fd','Fq00KuPg1iTwPu2g','15260260283@163.com','7441895a58d0eb547237948034886d0a.jpg','8d112df6-b2fc-437d-94d3-7500dc553f34',NULL,NULL,NULL,'0','1','0',NULL,1,'2025-12-03 15:18:55','2026-02-28 22:48:55',NULL,NULL,NULL),
  (2,'15594841310','15594841310','ab9f7df1720ebb3a986b06f46debf41c1dea17c8fbfd7d80c2b42390b957afdd','ENq7mrtln2sirdth','1620239758@qq.com','458ab43cd40b0408eefca9e0c9d12642.jpg','382c687a-2cc9-446a-a66a-66137152b8df',NULL,NULL,NULL,'0','1','0',NULL,0,'2025-12-15 14:01:46','2025-12-30 20:19:00',NULL,NULL,NULL),
  (3,'13950710386','林飞凡','2f9e064f67f4b8e5b7acd669b669593e11cb78464044960f6d9f36b1fe5c1650','nTZk3Fg9bLOej1Vz','3171816300@qq.com','defaultavatar.png','ba963de5-5c2d-4f6a-9c8c-53f901cf7694',NULL,NULL,NULL,'0','1','1',NULL,1,'2025-12-19 12:50:57','2026-03-01 10:54:51',NULL,'内科主任','北京附属医院'),
  (4,'','测试患者-张三','123456','','',NULL,'test_user_001',NULL,NULL,NULL,'0','1','0',NULL,0,'2026-03-01 16:52:04','2026-03-01 16:52:04',NULL,NULL,NULL);


CREATE TABLE IF NOT EXISTS `medicine_stock_records` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `medicine_id` int NOT NULL COMMENT '药品ID',
  `change_type` enum('IN','OUT') NOT NULL COMMENT '变更类型：IN 入库，OUT 出库',
  `change_quantity` int NOT NULL COMMENT '变更数量',
  `before_stock` int NOT NULL COMMENT '变更前库存',
  `after_stock` int NOT NULL COMMENT '变更后库存',
  `source_type` enum('manual','purchase','return','dispense','damage','adjustment') NOT NULL DEFAULT 'manual' COMMENT '来源类型',
  `biz_no` varchar(64) DEFAULT NULL COMMENT '业务单号',
  `remark` varchar(255) DEFAULT NULL COMMENT '备注',
  `operator_admin_id` int DEFAULT NULL COMMENT '操作管理员ID',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`),
  KEY `idx_medicine_id` (`medicine_id`),
  KEY `idx_change_type` (`change_type`),
  KEY `idx_created_at` (`created_at`),
  KEY `idx_operator_admin_id` (`operator_admin_id`),
  CONSTRAINT `fk_medicine_stock_records_medicine` FOREIGN KEY (`medicine_id`) REFERENCES `medicines` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_medicine_stock_records_admin` FOREIGN KEY (`operator_admin_id`) REFERENCES `admin_users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='药品出入库流水表';





/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;



/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;
/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
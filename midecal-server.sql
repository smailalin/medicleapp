/*
 Navicat Premium Data Transfer

 Source Server         : newlink
 Source Server Type    : MySQL
 Source Server Version : 80039 (8.0.39)
 Source Host           : localhost:3306
 Source Schema         : midecal-server

 Target Server Type    : MySQL
 Target Server Version : 80039 (8.0.39)
 File Encoding         : 65001

 Date: 21/11/2025 13:06:53
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for articles
-- ----------------------------
DROP TABLE IF EXISTS `articles`;
CREATE TABLE `articles`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `doctor_id` int NULL DEFAULT NULL COMMENT '医生ID',
  `avatar` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '头像',
  `doctor` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '医生姓名',
  `doctor_title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '医生标签',
  `title` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '文章标题',
  `keyword` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '关键字 例：#健康',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '文章内容',
  `image` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `summary` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '文章摘要',
  `category` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '文章分类: follow-关注, recommend-推荐, diet-减脂, food-饮食',
  `status` tinyint NULL DEFAULT 1 COMMENT '状态: 0-草稿, 1-已发布, 2-已下架',
  `view_count` int NULL DEFAULT 0 COMMENT '浏览次数',
  `like_count` int NULL DEFAULT 0 COMMENT '点赞数',
  `collect_count` int NULL DEFAULT 0 COMMENT '收藏数',
  `comment_count` int NULL DEFAULT 0 COMMENT '评论数',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `doctor_id`(`doctor_id` ASC) USING BTREE,
  CONSTRAINT `articles_ibfk_1` FOREIGN KEY (`doctor_id`) REFERENCES `doctors` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 71 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of articles
-- ----------------------------
INSERT INTO `articles` VALUES (41, 1, 'avatar.jpg', '张医生', '主任医师', '如何预防心血管疾病', '#心血管 #预防 #健康', '心血管疾病是全球主要的死亡原因之一。通过健康的生活方式可以有效预防心血管疾病的发生和发展。建议保持均衡饮食、适量运动、戒烟限酒、控制体重，并定期体检监测血压、血糖和血脂水平。同时，保持良好的心理状态，避免过度压力，也是预防心血管疾病的重要因素。', '[artical.png,artical.png]', '预防心血管疾病的5个关键方法', 'recommend', 1, 1234, 89, 156, 23, '2025-10-08 15:17:50', '2025-10-26 13:28:51');
INSERT INTO `articles` VALUES (42, 2, 'avatar.jpg', '李医生', '副主任医师', '糖尿病患者的饮食管理', '#糖尿病 #饮食 #血糖', '合理的饮食管理是糖尿病治疗的重要组成部分。本文将介绍糖尿病患者的饮食原则、食物选择、餐次安排等内容。建议选择低GI食物，控制碳水化合物摄入，增加膳食纤维，合理搭配蛋白质和脂肪，帮助患者更好地控制血糖水平，提高生活质量。', '[artical.png,artical.png]', '科学管理血糖，从饮食开始', 'recommend', 1, 2341, 156, 234, 45, '2025-10-08 15:17:50', '2025-10-26 13:28:53');
INSERT INTO `articles` VALUES (43, 3, 'avatar.jpg', '王医生', '主治医师', '春季养生小贴士', '#养生 #春季 #健康', '春季是万物复苏的季节，也是养生的好时节。本文从饮食、起居、运动等方面介绍春季养生的要点。建议多吃时令蔬菜，适当春捂，避免过早减衣，保持规律作息，适度运动，帮助您顺应季节变化，保持身体健康。', '[artical.png,artical.png]', '顺应节气，健康养生', 'recommend', 1, 3456, 234, 345, 67, '2025-10-08 15:17:50', '2025-10-26 13:28:53');
INSERT INTO `articles` VALUES (44, 4, 'avatar.jpg', '刘医生', '主任医师', '肠道健康的重要性', '#肠道 #益生菌 #消化', '肠道被称为人体的第二大脑，肠道健康直接影响全身健康。本文介绍如何通过饮食和生活方式维护肠道健康，包括摄入益生菌食物、增加膳食纤维、规律排便、减少抗生素滥用等方法，预防消化系统疾病。', '[artical.png,artical.png]', '呵护肠道，健康常在', 'recommend', 1, 4567, 345, 456, 89, '2025-10-08 15:17:50', '2025-10-26 13:28:54');
INSERT INTO `articles` VALUES (45, 5, 'avatar.jpg', '陈医生', '副主任医师', '运动损伤的预防与恢复', '#运动 #损伤 #康复', '运动虽好，但不当的运动方式可能导致损伤。本文介绍常见运动损伤的预防方法，包括充分热身、选择合适装备、循序渐进增加运动强度等。同时讲解急救处理和康复训练方法，让您安全享受运动。', '[artical.png,artical.png]', '科学运动，远离损伤', 'recommend', 1, 5678, 456, 567, 90, '2025-10-08 15:17:50', '2025-10-26 13:28:55');
INSERT INTO `articles` VALUES (46, 1, 'avatar.jpg', '张医生', '主任医师', '心脏支架术后的康复指导', '#心脏支架 #康复 #术后护理', '心脏支架手术是治疗冠心病的重要方法。术后康复对于预防再狭窄、改善生活质量至关重要。本文详细介绍术后用药、饮食控制、运动康复、定期复查等注意事项，帮助患者更好地恢复健康，预防并发症的发生。', '[artical.png,artical.png]', '支架术后康复全攻略', 'follow', 1, 2234, 123, 234, 34, '2025-10-08 15:17:50', '2025-10-26 13:28:56');
INSERT INTO `articles` VALUES (47, 2, 'avatar.jpg', '李医生', '副主任医师', '糖尿病并发症的预防', '#糖尿病 #并发症 #预防', '糖尿病如果控制不当，可能引发多种并发症。本文介绍糖尿病常见并发症的预防策略，包括糖尿病视网膜病变、糖尿病肾病、糖尿病神经病变等的预防方法，强调血糖控制的重要性，以及定期筛查的必要性。', '[artical.png,artical.png]', '预防并发症，控制血糖是关键', 'follow', 1, 3345, 234, 345, 45, '2025-10-08 15:17:50', '2025-10-26 13:28:56');
INSERT INTO `articles` VALUES (48, 3, 'avatar.jpg', '王医生', '主治医师', '中医调理亚健康状态', '#亚健康 #中医 #调理', '亚健康是介于健康与疾病之间的状态。本文从中医角度介绍亚健康的调理方法，包括辨证施治、饮食调养、起居调摄、情志调节、适度运动等方面，帮助改善疲劳、失眠、消化不良等亚健康症状。', '[artical.png,artical.png]', '中医智慧，调理亚健康', 'follow', 1, 4456, 345, 456, 56, '2025-10-08 15:17:50', '2025-10-26 13:29:18');
INSERT INTO `articles` VALUES (49, 4, 'avatar.jpg', '刘医生', '主任医师', '慢性胃炎的综合治疗', '#胃炎 #消化 #治疗', '慢性胃炎需要综合治疗和长期管理。本文介绍慢性胃炎的治疗原则，包括药物治疗、饮食调理、生活方式改善等内容。强调规律饮食、避免刺激性食物、戒烟限酒、缓解压力等对胃炎康复的重要性。', '[artical.png,artical.png]', '综合治疗，告别胃炎困扰', 'follow', 1, 5567, 456, 567, 67, '2025-10-08 15:17:50', '2025-10-26 13:29:19');
INSERT INTO `articles` VALUES (50, 5, 'avatar.jpg', '陈医生', '副主任医师', '骨质疏松的预防与治疗', '#骨质疏松 #骨骼 #预防', '骨质疏松是中老年人常见疾病。本文介绍骨质疏松的危险因素、预防措施和治疗方法，包括补充钙和维生素D、适度运动、避免跌倒、药物治疗等，帮助维护骨骼健康，提高生活质量。', '[artical.png,artical.png]', '强健骨骼，预防骨质疏松', 'follow', 1, 6678, 567, 678, 78, '2025-10-08 15:17:50', '2025-10-26 13:29:20');
INSERT INTO `articles` VALUES (51, 3, 'avatar.jpg', '王医生', '主治医师', '科学减脂的基本原理', '#减脂 #科学 #健康', '减脂不仅仅是减重，更重要的是减少体脂率。本文介绍科学减脂的基本原理，包括能量平衡原理、基础代谢率计算、营养素配比、运动方式选择等。强调健康减脂应该循序渐进，避免极端节食，注重营养均衡。', '[artical.png,artical.png]', '科学减脂，健康瘦身', 'diet', 1, 3345, 234, 345, 45, '2025-10-08 15:17:50', '2025-10-26 13:29:20');
INSERT INTO `articles` VALUES (52, 5, 'avatar.jpg', '陈医生', '副主任医师', 'HIIT训练燃脂效果分析', '#HIIT #燃脂 #运动', '高强度间歇训练(HIIT)是高效的燃脂运动方式。本文详细介绍HIIT的训练原理、具体方法、注意事项和实际效果。包括如何设计HIIT计划、运动强度控制、恢复时间安排等，帮助您高效燃脂，提升心肺功能。', '[artical.png,artical.png]', 'HIIT训练，高效燃脂', 'diet', 1, 4456, 345, 456, 56, '2025-10-08 15:17:50', '2025-10-26 13:29:21');
INSERT INTO `articles` VALUES (53, 3, 'avatar.jpg', '王医生', '主治医师', '减脂期的饮食误区', '#减脂饮食 #误区 #营养', '很多人在减脂期存在饮食误区，影响减脂效果。本文揭示常见的饮食误区，如完全不吃碳水、过度节食、忽视蛋白质等，提供科学的饮食建议，包括合理的热量赤字、营养素配比、进餐时机等。', '[artical.png,artical.png]', '避开误区，科学饮食', 'diet', 1, 5567, 456, 567, 67, '2025-10-08 15:17:50', '2025-10-26 13:29:21');
INSERT INTO `articles` VALUES (54, 5, 'avatar.jpg', '陈医生', '副主任医师', '力量训练在减脂中的作用', '#力量训练 #减脂 #增肌', '力量训练不仅能增肌，还能有效促进减脂。本文介绍力量训练的减脂原理、训练计划制定、动作选择和注意事项。强调力量训练可以提高基础代谢率，改善身体成分，实现减脂不减肌的目标。', '[artical.png,artical.png]', '力量训练，塑形减脂', 'diet', 1, 6678, 567, 678, 78, '2025-10-08 15:17:50', '2025-10-26 13:29:22');
INSERT INTO `articles` VALUES (55, 3, 'avatar.jpg', '王医生', '主治医师', '间歇性断食的减脂效果', '#断食 #间歇性断食 #减脂', '间歇性断食是近年来流行的减脂方法。本文介绍16:8、5:2等常见断食模式的原理和实施方法，分析其对减脂的影响，同时提醒注意事项和适用人群，帮助您安全有效地实施间歇性断食。', '[artical.png,artical.png]', '间歇性断食，健康减脂新选择', 'diet', 1, 7789, 678, 789, 89, '2025-10-08 15:17:50', '2025-10-26 13:29:23');
INSERT INTO `articles` VALUES (56, 3, 'avatar.jpg', '王医生', '主治医师', '地中海饮食的健康益处', '#地中海饮食 #健康 #营养', '地中海饮食被认为是最健康的饮食模式之一。本文介绍地中海饮食的特点，包括大量蔬果、全谷物、橄榄油、鱼类等，分析其对心血管健康、认知功能、体重管理的益处，提供实践建议。', '[artical.png,artical.png]', '地中海饮食，健康生活', 'food', 1, 2234, 123, 234, 34, '2025-10-08 15:17:50', '2025-10-26 13:29:23');
INSERT INTO `articles` VALUES (57, 4, 'avatar.jpg', '刘医生', '主任医师', '肠道友好型食物推荐', '#肠道健康 #益生菌 #食物', '选择肠道友好型食物有助于维护消化系统健康。本文推荐各类益生菌食物如酸奶、泡菜、味噌等，高纤维食物如燕麦、豆类、蔬菜等，讲解这些食物如何促进肠道健康，改善消化功能。', '[artical.png,artical.png]', '呵护肠道，从饮食开始', 'food', 1, 3345, 234, 345, 45, '2025-10-08 15:17:50', '2025-10-26 13:29:24');
INSERT INTO `articles` VALUES (58, 3, 'avatar.jpg', '王医生', '主治医师', '抗氧化食物排行榜', '#抗氧化 #食物 #营养', '抗氧化食物可以帮助清除自由基，延缓衰老。本文介绍富含抗氧化物质的食物排行榜，包括蓝莓、绿茶、番茄、坚果等，分析各种抗氧化成分的作用，指导您科学选择抗氧化食物。', '[artical.png,artical.png]', '抗氧化饮食，延缓衰老', 'food', 1, 4456, 345, 456, 56, '2025-10-08 15:17:50', '2025-10-26 13:29:25');
INSERT INTO `articles` VALUES (59, 4, 'avatar.jpg', '刘医生', '主任医师', '发酵食品的营养价值', '#发酵食品 #营养 #健康', '发酵食品富含益生菌和多种营养素。本文介绍各类发酵食品如酸奶、纳豆、泡菜、醋等的营养价值，讲解发酵过程如何提升食物营养，以及食用建议和注意事项，帮助您科学选择发酵食品。', '[artical.png,artical.png]', '发酵食品，营养加倍', 'food', 1, 5567, 456, 567, 67, '2025-10-08 15:17:50', '2025-10-26 13:29:26');
INSERT INTO `articles` VALUES (60, 3, 'avatar.jpg', '王医生', '主治医师', '全谷物食品选择指南', '#全谷物 #主食 #营养', '全谷物比精制谷物更有营养价值。本文教您如何识别真正的全谷物食品，介绍糙米、燕麦、藜麦、全麦等的营养特点，提供烹饪建议，帮助您将全谷物融入日常饮食，改善饮食质量。', '[artical.png,artical.png]', '选对全谷物，主食更健康', 'food', 1, 6678, 567, 678, 78, '2025-10-08 15:17:50', '2025-10-26 13:29:26');
INSERT INTO `articles` VALUES (61, 1, 'avatar.jpg', '张医生', '主任医师', '心脏支架术后的康复指导', '#心脏支架 #康复 #术后护理', '心脏支架手术是治疗冠心病的重要方法。术后康复对于预防再狭窄、改善生活质量至关重要。本文详细介绍术后用药、饮食控制、运动康复、定期复查等注意事项，帮助患者更好地恢复健康，预防并发症的发生。', '[artical.png,artical.png]', '支架术后康复全攻略', 'follow', 1, 2234, 123, 234, 34, '2025-10-09 16:34:42', '2025-10-26 13:29:27');
INSERT INTO `articles` VALUES (62, 2, 'avatar.jpg', '李医生', '副主任医师', '糖尿病并发症的预防', '#糖尿病 #并发症 #预防', '糖尿病如果控制不当，可能引发多种并发症。本文介绍糖尿病常见并发症的预防策略，包括糖尿病视网膜病变、糖尿病肾病、糖尿病神经病变等的预防方法，强调血糖控制的重要性，以及定期筛查的必要性。', '[artical.png,artical.png]', '预防并发症，控制血糖是关键', 'follow', 1, 3345, 234, 345, 45, '2025-10-09 16:34:42', '2025-10-26 13:29:28');
INSERT INTO `articles` VALUES (63, 3, 'avatar.jpg', '王医生', '主治医师', '中医调理亚健康状态', '#亚健康 #中医 #调理', '亚健康是介于健康与疾病之间的状态。本文从中医角度介绍亚健康的调理方法，包括辨证施治、饮食调养、起居调摄、情志调节、适度运动等方面，帮助改善疲劳、失眠、消化不良等亚健康症状。', '[artical.png,artical.png]', '中医智慧，调理亚健康', 'follow', 1, 4456, 345, 456, 56, '2025-10-09 16:34:42', '2025-10-26 13:29:28');
INSERT INTO `articles` VALUES (66, 1, 'avatar.jpg', '张医生', '主任医师', '心脏支架术后的康复指导', '#心脏支架 #康复 #术后护理', '心脏支架手术是治疗冠心病的重要方法。术后康复对于预防再狭窄、改善生活质量至关重要。本文详细介绍术后用药、饮食控制、运动康复、定期复查等注意事项，帮助患者更好地恢复健康，预防并发症的发生。', '[artical.png,artical.png]', '支架术后康复全攻略', 'follow', 1, 2234, 123, 234, 34, '2025-10-09 23:41:31', '2025-10-26 13:29:29');
INSERT INTO `articles` VALUES (67, 2, 'avatar.jpg', '李医生', '副主任医师', '糖尿病并发症的预防', '#糖尿病 #并发症 #预防', '糖尿病如果控制不当，可能引发多种并发症。本文介绍糖尿病常见并发症的预防策略，包括糖尿病视网膜病变、糖尿病肾病、糖尿病神经病变等的预防方法，强调血糖控制的重要性，以及定期筛查的必要性。', '[artical.png,artical.png]', '预防并发症，控制血糖是关键', 'follow', 1, 3345, 234, 345, 45, '2025-10-09 23:41:31', '2025-10-26 13:29:30');
INSERT INTO `articles` VALUES (68, 3, 'avatar.jpg', '王医生', '主治医师', '中医调理亚健康状态', '#亚健康 #中医 #调理', '亚健康是介于健康与疾病之间的状态。本文从中医角度介绍亚健康的调理方法，包括辨证施治、饮食调养、起居调摄、情志调节、适度运动等方面，帮助改善疲劳、失眠、消化不良等亚健康症状。', '[artical.png,artical.png]', '中医智慧，调理亚健康', 'follow', 1, 4456, 345, 456, 56, '2025-10-09 23:41:31', '2025-10-26 13:29:30');
INSERT INTO `articles` VALUES (69, 4, 'avatar.jpg', '刘医生', '主任医师', '慢性胃炎的综合治疗', '#胃炎 #消化 #治疗', '慢性胃炎需要综合治疗和长期管理。本文介绍慢性胃炎的治疗原则，包括药物治疗、饮食调理、生活方式改善等内容。强调规律饮食、避免刺激性食物、戒烟限酒、缓解压力等对胃炎康复的重要性。', '[artical.png,artical.png]', '综合治疗，告别胃炎困扰', 'follow', 1, 5567, 456, 567, 67, '2025-10-09 23:41:31', '2025-10-26 13:29:31');
INSERT INTO `articles` VALUES (70, 5, 'avatar.jpg', '陈医生', '副主任医师', '骨质疏松的预防与治疗', '#骨质疏松 #骨骼 #预防', '骨质疏松是中老年人常见疾病。本文介绍骨质疏松的危险因素、预防措施和治疗方法，包括补充钙和维生素D、适度运动、避免跌倒、药物治疗等，帮助维护骨骼健康，提高生活质量。', '[artical.png,artical.png]', '强健骨骼，预防骨质疏松', 'follow', 1, 6678, 567, 678, 78, '2025-10-09 23:41:31', '2025-10-26 13:29:35');

-- ----------------------------
-- Table structure for department_categories
-- ----------------------------
DROP TABLE IF EXISTS `department_categories`;
CREATE TABLE `department_categories`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '大类名称(如：内科、外科、妇产科等)',
  `category` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '大类编码(如：NK、WK、FCK等)',
  `sort_order` int NULL DEFAULT 0 COMMENT '排序顺序，数字越小越靠前',
  `status` tinyint(1) NULL DEFAULT 1 COMMENT '状态：1-启用，0-禁用',
  `created_at` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_category`(`category` ASC) USING BTREE COMMENT '大类编码唯一索引',
  INDEX `idx_sort_order`(`sort_order` ASC) USING BTREE COMMENT '排序索引',
  INDEX `idx_status`(`status` ASC) USING BTREE COMMENT '状态索引'
) ENGINE = InnoDB AUTO_INCREMENT = 13 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '科室大类表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of department_categories
-- ----------------------------
INSERT INTO `department_categories` VALUES (1, '内科', 'NK', 1, 1, '2025-10-12 14:28:04', '2025-10-12 14:28:04');
INSERT INTO `department_categories` VALUES (2, '外科', 'WK', 2, 1, '2025-10-12 14:28:04', '2025-10-12 14:28:04');
INSERT INTO `department_categories` VALUES (3, '妇产科', 'FCK', 3, 1, '2025-10-12 14:28:04', '2025-10-12 14:28:04');
INSERT INTO `department_categories` VALUES (4, '儿科学', 'EKX', 4, 1, '2025-10-12 14:28:04', '2025-10-12 14:28:04');
INSERT INTO `department_categories` VALUES (5, '骨外科', 'GWK', 5, 1, '2025-10-12 14:28:04', '2025-10-12 14:28:04');
INSERT INTO `department_categories` VALUES (6, '眼科学', 'YKX', 6, 1, '2025-10-12 14:28:04', '2025-10-12 14:28:04');
INSERT INTO `department_categories` VALUES (7, '口腔科学', 'KQKX', 7, 1, '2025-10-12 14:28:04', '2025-10-12 14:28:04');
INSERT INTO `department_categories` VALUES (8, '耳鼻咽喉头颈科', 'EBYHK', 8, 1, '2025-10-12 14:28:04', '2025-10-12 14:28:04');
INSERT INTO `department_categories` VALUES (9, '肿瘤科', 'ZLK', 9, 1, '2025-10-12 14:28:04', '2025-10-12 14:28:04');
INSERT INTO `department_categories` VALUES (10, '皮肤性病科', 'PFXBK', 10, 1, '2025-10-12 14:28:04', '2025-10-12 14:28:04');
INSERT INTO `department_categories` VALUES (11, '男科', 'NANKE', 11, 1, '2025-10-12 14:28:04', '2025-10-12 14:28:04');
INSERT INTO `department_categories` VALUES (12, '皮肤美容', 'PFMR', 12, 1, '2025-10-12 14:28:04', '2025-10-12 14:28:04');

-- ----------------------------
-- Table structure for departments
-- ----------------------------
DROP TABLE IF EXISTS `departments`;
CREATE TABLE `departments`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `category` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '所属大类编码(关联department_categories表的category字段)',
  `name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '科室名称(如：妇科内分泌、骨外科等)',
  `sort_order` int NULL DEFAULT 0 COMMENT '排序顺序，数字越小越靠前',
  `status` tinyint(1) NULL DEFAULT 1 COMMENT '状态：1-启用，0-禁用',
  `created_at` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_category`(`category` ASC) USING BTREE COMMENT '大类编码索引',
  INDEX `idx_sort_order`(`sort_order` ASC) USING BTREE COMMENT '排序索引',
  INDEX `idx_status`(`status` ASC) USING BTREE COMMENT '状态索引'
) ENGINE = InnoDB AUTO_INCREMENT = 17 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '具体科室表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of departments
-- ----------------------------
INSERT INTO `departments` VALUES (1, 'FCK', '妇产科', 1, 1, '2025-10-12 14:28:04', '2025-10-12 14:28:04');
INSERT INTO `departments` VALUES (2, 'FCK', '妇科', 2, 1, '2025-10-12 14:28:04', '2025-10-12 14:28:04');
INSERT INTO `departments` VALUES (3, 'FCK', '产科', 3, 1, '2025-10-12 14:28:04', '2025-10-12 14:28:04');
INSERT INTO `departments` VALUES (4, 'FCK', '妇科内分泌', 4, 1, '2025-10-12 14:28:04', '2025-10-12 14:28:04');
INSERT INTO `departments` VALUES (5, 'FCK', '妇科肿瘤', 5, 1, '2025-10-12 14:28:04', '2025-10-12 14:28:04');
INSERT INTO `departments` VALUES (6, 'FCK', '妇泌尿科', 6, 1, '2025-10-12 14:28:04', '2025-10-12 14:28:04');
INSERT INTO `departments` VALUES (7, 'FCK', '生殖', 7, 1, '2025-10-12 14:28:04', '2025-10-12 14:28:04');
INSERT INTO `departments` VALUES (8, 'FCK', '产前诊断科', 8, 1, '2025-10-12 14:28:04', '2025-10-12 14:28:04');
INSERT INTO `departments` VALUES (9, 'FCK', '遗传咨询科', 9, 1, '2025-10-12 14:28:04', '2025-10-12 14:28:04');
INSERT INTO `departments` VALUES (10, 'FCK', '计划生育科', 10, 1, '2025-10-12 14:28:04', '2025-10-12 14:28:04');
INSERT INTO `departments` VALUES (11, 'NK', '内科', 1, 1, '2025-10-12 14:28:04', '2025-10-12 14:28:04');
INSERT INTO `departments` VALUES (12, 'WK', '外科', 1, 1, '2025-10-12 14:28:04', '2025-10-12 14:28:04');
INSERT INTO `departments` VALUES (13, 'WK', '骨外科', 2, 1, '2025-10-12 14:28:04', '2025-10-12 14:28:04');
INSERT INTO `departments` VALUES (14, 'EKX', '儿科', 1, 1, '2025-10-12 14:28:04', '2025-10-12 14:28:04');
INSERT INTO `departments` VALUES (15, 'GWK', '骨外科', 1, 1, '2025-10-12 14:28:04', '2025-10-12 14:28:04');
INSERT INTO `departments` VALUES (16, 'YKX', '眼科', 1, 1, '2025-10-12 14:28:04', '2025-10-12 14:28:04');

-- ----------------------------
-- Table structure for doctor_follows
-- ----------------------------
DROP TABLE IF EXISTS `doctor_follows`;
CREATE TABLE `doctor_follows`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `doctor_id` int NOT NULL,
  `follow_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `status` tinyint NULL DEFAULT 1 COMMENT '关注状态: 1-已关注, 0-已取消',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `unique_follow`(`user_id` ASC, `doctor_id` ASC) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_doctor_id`(`doctor_id` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE,
  INDEX `idx_follow_time`(`follow_time` ASC) USING BTREE,
  CONSTRAINT `fk_doctor` FOREIGN KEY (`doctor_id`) REFERENCES `doctors` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  CONSTRAINT `fk_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 7 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '用户关注医生关系表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of doctor_follows
-- ----------------------------
INSERT INTO `doctor_follows` VALUES (1, 2, 1, '2025-10-10 23:13:11', 0);
INSERT INTO `doctor_follows` VALUES (2, 2, 2, '2025-10-10 23:41:57', 1);
INSERT INTO `doctor_follows` VALUES (3, 2, 3, '2025-10-11 00:19:38', 1);
INSERT INTO `doctor_follows` VALUES (4, 2, 4, '2025-10-11 00:52:03', 0);
INSERT INTO `doctor_follows` VALUES (5, 2, 5, '2025-10-11 00:52:15', 1);
INSERT INTO `doctor_follows` VALUES (6, 2, 6, '2025-10-11 00:52:15', 0);

-- ----------------------------
-- Table structure for doctors
-- ----------------------------
DROP TABLE IF EXISTS `doctors`;
CREATE TABLE `doctors`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '医生姓名',
  `avatar` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '头像URL',
  `hospital` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '医院名称',
  `department` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '科室',
  `title` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '职称',
  `createdAt` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updatedAt` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 41 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of doctors
-- ----------------------------
INSERT INTO `doctors` VALUES (1, '张医生', 'https://via.placeholder.com/150/4CAF50/FFFFFF?text=张医生', '北京协和医院', '心血管内科', '主任医师', '2025-10-08 11:01:59', '2025-10-08 11:01:59');
INSERT INTO `doctors` VALUES (2, '李医生', 'https://via.placeholder.com/150/2196F3/FFFFFF?text=李医生', '上海华山医院', '神经外科', '副主任医师', '2025-10-08 11:01:59', '2025-10-08 11:01:59');
INSERT INTO `doctors` VALUES (3, '王医生', 'https://via.placeholder.com/150/FF9800/FFFFFF?text=王医生', '广州中山医院', '消化内科', '主治医师', '2025-10-08 11:01:59', '2025-10-08 11:01:59');
INSERT INTO `doctors` VALUES (4, '赵医生', 'https://via.placeholder.com/150/9C27B0/FFFFFF?text=赵医生', '深圳人民医院', '骨科', '主任医师', '2025-10-08 11:01:59', '2025-10-08 11:01:59');
INSERT INTO `doctors` VALUES (5, '陈医生', 'https://via.placeholder.com/150/E91E63/FFFFFF?text=陈医生', '杭州第一人民医院', '妇产科', '副主任医师', '2025-10-08 11:01:59', '2025-10-08 11:01:59');
INSERT INTO `doctors` VALUES (6, '刘医生', 'https://via.placeholder.com/150/00BCD4/FFFFFF?text=刘医生', '成都华西医院', '呼吸内科', '主治医师', '2025-10-08 11:01:59', '2025-10-08 11:01:59');
INSERT INTO `doctors` VALUES (7, '杨医生', 'https://via.placeholder.com/150/8BC34A/FFFFFF?text=杨医生', '西安西京医院', '眼科', '主任医师', '2025-10-08 11:01:59', '2025-10-08 11:01:59');
INSERT INTO `doctors` VALUES (8, '黄医生', 'https://via.placeholder.com/150/FF5722/FFFFFF?text=黄医生', '武汉同济医院', '皮肤科', '副主任医师', '2025-10-08 11:01:59', '2025-10-08 11:01:59');
INSERT INTO `doctors` VALUES (9, '周医生', 'https://via.placeholder.com/150/607D8B/FFFFFF?text=周医生', '南京鼓楼医院', '儿科', '主治医师', '2025-10-08 11:01:59', '2025-10-08 11:01:59');
INSERT INTO `doctors` VALUES (10, '吴医生', 'https://via.placeholder.com/150/795548/FFFFFF?text=吴医生', '天津总医院', '泌尿外科', '主任医师', '2025-10-08 11:01:59', '2025-10-08 11:01:59');
INSERT INTO `doctors` VALUES (11, '张医生', 'https://via.placeholder.com/150/4CAF50/FFFFFF?text=张医生', '北京协和医院', '心血管内科', '主任医师', '2025-10-08 11:02:11', '2025-10-08 11:02:11');
INSERT INTO `doctors` VALUES (12, '李医生', 'https://via.placeholder.com/150/2196F3/FFFFFF?text=李医生', '上海华山医院', '神经外科', '副主任医师', '2025-10-08 11:02:11', '2025-10-08 11:02:11');
INSERT INTO `doctors` VALUES (13, '王医生', 'https://via.placeholder.com/150/FF9800/FFFFFF?text=王医生', '广州中山医院', '消化内科', '主治医师', '2025-10-08 11:02:11', '2025-10-08 11:02:11');
INSERT INTO `doctors` VALUES (14, '赵医生', 'https://via.placeholder.com/150/9C27B0/FFFFFF?text=赵医生', '深圳人民医院', '骨科', '主任医师', '2025-10-08 11:02:11', '2025-10-08 11:02:11');
INSERT INTO `doctors` VALUES (15, '陈医生', 'https://via.placeholder.com/150/E91E63/FFFFFF?text=陈医生', '杭州第一人民医院', '妇产科', '副主任医师', '2025-10-08 11:02:11', '2025-10-08 11:02:11');
INSERT INTO `doctors` VALUES (16, '刘医生', 'https://via.placeholder.com/150/00BCD4/FFFFFF?text=刘医生', '成都华西医院', '呼吸内科', '主治医师', '2025-10-08 11:02:11', '2025-10-08 11:02:11');
INSERT INTO `doctors` VALUES (17, '杨医生', 'https://via.placeholder.com/150/8BC34A/FFFFFF?text=杨医生', '西安西京医院', '眼科', '主任医师', '2025-10-08 11:02:11', '2025-10-08 11:02:11');
INSERT INTO `doctors` VALUES (18, '黄医生', 'https://via.placeholder.com/150/FF5722/FFFFFF?text=黄医生', '武汉同济医院', '皮肤科', '副主任医师', '2025-10-08 11:02:11', '2025-10-08 11:02:11');
INSERT INTO `doctors` VALUES (19, '周医生', 'https://via.placeholder.com/150/607D8B/FFFFFF?text=周医生', '南京鼓楼医院', '儿科', '主治医师', '2025-10-08 11:02:11', '2025-10-08 11:02:11');
INSERT INTO `doctors` VALUES (20, '吴医生', 'https://via.placeholder.com/150/795548/FFFFFF?text=吴医生', '天津总医院', '泌尿外科', '主任医师', '2025-10-08 11:02:11', '2025-10-08 11:02:11');
INSERT INTO `doctors` VALUES (21, '张医生', 'https://via.placeholder.com/150/4CAF50/FFFFFF?text=张医生', '北京协和医院', '心血管内科', '主任医师', '2025-10-08 11:04:24', '2025-10-08 11:04:24');
INSERT INTO `doctors` VALUES (22, '李医生', 'https://via.placeholder.com/150/2196F3/FFFFFF?text=李医生', '上海华山医院', '神经外科', '副主任医师', '2025-10-08 11:04:24', '2025-10-08 11:04:24');
INSERT INTO `doctors` VALUES (23, '王医生', 'https://via.placeholder.com/150/FF9800/FFFFFF?text=王医生', '广州中山医院', '消化内科', '主治医师', '2025-10-08 11:04:24', '2025-10-08 11:04:24');
INSERT INTO `doctors` VALUES (24, '赵医生', 'https://via.placeholder.com/150/9C27B0/FFFFFF?text=赵医生', '深圳人民医院', '骨科', '主任医师', '2025-10-08 11:04:24', '2025-10-08 11:04:24');
INSERT INTO `doctors` VALUES (25, '陈医生', 'https://via.placeholder.com/150/E91E63/FFFFFF?text=陈医生', '杭州第一人民医院', '妇产科', '副主任医师', '2025-10-08 11:04:24', '2025-10-08 11:04:24');
INSERT INTO `doctors` VALUES (26, '刘医生', 'https://via.placeholder.com/150/00BCD4/FFFFFF?text=刘医生', '成都华西医院', '呼吸内科', '主治医师', '2025-10-08 11:04:24', '2025-10-08 11:04:24');
INSERT INTO `doctors` VALUES (27, '杨医生', 'https://via.placeholder.com/150/8BC34A/FFFFFF?text=杨医生', '西安西京医院', '眼科', '主任医师', '2025-10-08 11:04:24', '2025-10-08 11:04:24');
INSERT INTO `doctors` VALUES (28, '黄医生', 'https://via.placeholder.com/150/FF5722/FFFFFF?text=黄医生', '武汉同济医院', '皮肤科', '副主任医师', '2025-10-08 11:04:24', '2025-10-08 11:04:24');
INSERT INTO `doctors` VALUES (29, '周医生', 'https://via.placeholder.com/150/607D8B/FFFFFF?text=周医生', '南京鼓楼医院', '儿科', '主治医师', '2025-10-08 11:04:24', '2025-10-08 11:04:24');
INSERT INTO `doctors` VALUES (30, '吴医生', 'https://via.placeholder.com/150/795548/FFFFFF?text=吴医生', '天津总医院', '泌尿外科', '主任医师', '2025-10-08 11:04:24', '2025-10-08 11:04:24');
INSERT INTO `doctors` VALUES (31, '张医生', 'https://via.placeholder.com/150/4CAF50/FFFFFF?text=张医生', '北京协和医院', '心血管内科', '主任医师', '2025-10-08 15:16:48', '2025-10-08 15:16:48');
INSERT INTO `doctors` VALUES (32, '李医生', 'https://via.placeholder.com/150/2196F3/FFFFFF?text=李医生', '上海华山医院', '神经外科', '副主任医师', '2025-10-08 15:16:48', '2025-10-08 15:16:48');
INSERT INTO `doctors` VALUES (33, '王医生', 'https://via.placeholder.com/150/FF9800/FFFFFF?text=王医生', '广州中山医院', '消化内科', '主治医师', '2025-10-08 15:16:48', '2025-10-08 15:16:48');
INSERT INTO `doctors` VALUES (34, '赵医生', 'https://via.placeholder.com/150/9C27B0/FFFFFF?text=赵医生', '深圳人民医院', '骨科', '主任医师', '2025-10-08 15:16:48', '2025-10-08 15:16:48');
INSERT INTO `doctors` VALUES (35, '陈医生', 'https://via.placeholder.com/150/E91E63/FFFFFF?text=陈医生', '杭州第一人民医院', '妇产科', '副主任医师', '2025-10-08 15:16:48', '2025-10-08 15:16:48');
INSERT INTO `doctors` VALUES (36, '刘医生', 'https://via.placeholder.com/150/00BCD4/FFFFFF?text=刘医生', '成都华西医院', '呼吸内科', '主治医师', '2025-10-08 15:16:48', '2025-10-08 15:16:48');
INSERT INTO `doctors` VALUES (37, '杨医生', 'https://via.placeholder.com/150/8BC34A/FFFFFF?text=杨医生', '西安西京医院', '眼科', '主任医师', '2025-10-08 15:16:48', '2025-10-08 15:16:48');
INSERT INTO `doctors` VALUES (38, '黄医生', 'https://via.placeholder.com/150/FF5722/FFFFFF?text=黄医生', '武汉同济医院', '皮肤科', '副主任医师', '2025-10-08 15:16:48', '2025-10-08 15:16:48');
INSERT INTO `doctors` VALUES (39, '周医生', 'https://via.placeholder.com/150/607D8B/FFFFFF?text=周医生', '南京鼓楼医院', '儿科', '主治医师', '2025-10-08 15:16:48', '2025-10-08 15:16:48');
INSERT INTO `doctors` VALUES (40, '吴医生', 'https://via.placeholder.com/150/795548/FFFFFF?text=吴医生', '天津总医院', '泌尿外科', '主任医师', '2025-10-08 15:16:48', '2025-10-08 15:16:48');

-- ----------------------------
-- Table structure for drugs
-- ----------------------------
DROP TABLE IF EXISTS `drugs`;
CREATE TABLE `drugs`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `drug_img` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '药物图片',
  `drug_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '药物名称',
  `drug_code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '药物编码',
  `is_prescription` tinyint NULL DEFAULT 0 COMMENT '是否为处方药 1true 0false',
  `drug_price` decimal(10, 2) NULL DEFAULT NULL COMMENT '药品价格',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 61 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of drugs
-- ----------------------------
INSERT INTO `drugs` VALUES (31, 'drug.png', '阿莫西林胶囊', 'AMXL001', 1, 25.50);
INSERT INTO `drugs` VALUES (32, 'drug.png', '头孢克肟片', 'TBKW002', 1, 38.00);
INSERT INTO `drugs` VALUES (33, 'drug.png', '布洛芬缓释胶囊', 'BLF003', 0, 15.80);
INSERT INTO `drugs` VALUES (34, 'drug.png', '连花清瘟胶囊', 'LHQW004', 0, 28.50);
INSERT INTO `drugs` VALUES (35, 'drug.png', '维生素C片', 'WSSC005', 0, 12.00);
INSERT INTO `drugs` VALUES (36, 'drug.png', '盐酸左氧氟沙星片', 'YSZYFSX006', 1, 32.50);
INSERT INTO `drugs` VALUES (37, 'drug.png', '蒙脱石散', 'MTS007', 0, 18.00);
INSERT INTO `drugs` VALUES (38, 'drug.png', '阿司匹林肠溶片', 'ASPL008', 0, 8.50);
INSERT INTO `drugs` VALUES (39, 'drug.png', '硝苯地平控释片', 'XBD009', 1, 45.00);
INSERT INTO `drugs` VALUES (40, 'drug.png', '二甲双胍片', 'EJSG010', 1, 22.80);
INSERT INTO `drugs` VALUES (41, 'drug.png', '胰岛素注射液', 'YDS011', 1, 65.00);
INSERT INTO `drugs` VALUES (42, 'drug.png', '板蓝根颗粒', 'BLG012', 0, 10.50);
INSERT INTO `drugs` VALUES (43, 'drug.png', '感冒灵颗粒', 'GML013', 0, 16.80);
INSERT INTO `drugs` VALUES (44, 'drug.png', '复方甘草片', 'FFGC014', 1, 12.50);
INSERT INTO `drugs` VALUES (45, 'drug.png', '盐酸氨溴索口服液', 'YSAXS015', 0, 28.00);
INSERT INTO `drugs` VALUES (46, 'drug.png', '奥美拉唑肠溶胶囊', 'AMLZ016', 1, 35.50);
INSERT INTO `drugs` VALUES (47, 'drug.png', '氯雷他定片', 'LLTD017', 0, 24.80);
INSERT INTO `drugs` VALUES (48, 'drug.png', '甲钴胺片', 'JGA018', 1, 42.00);
INSERT INTO `drugs` VALUES (49, 'drug.png', '双氯芬酸钠肠溶片', 'SLFSN019', 0, 18.50);
INSERT INTO `drugs` VALUES (50, 'drug.png', '葡萄糖注射液', 'PTT020', 0, 6.80);
INSERT INTO `drugs` VALUES (51, 'drug.png', '丹参滴丸', 'DSDW021', 0, 32.00);
INSERT INTO `drugs` VALUES (52, 'drug.png', '盐酸二甲双胍缓释片', 'YSEJSG022', 1, 26.50);
INSERT INTO `drugs` VALUES (53, 'drug.png', '阿托伐他汀钙片', 'ATFTT023', 1, 58.00);
INSERT INTO `drugs` VALUES (54, 'drug.png', '盐酸贝那普利片', 'YSBNPL024', 1, 36.80);
INSERT INTO `drugs` VALUES (55, 'drug.png', '铝碳酸镁咀嚼片', 'LTSM025', 0, 22.00);
INSERT INTO `drugs` VALUES (56, 'drug.png', '乳果糖口服液', 'RGT026', 0, 45.50);
INSERT INTO `drugs` VALUES (57, 'drug.png', '盐酸曲马多片', 'YSQMD027', 1, 28.00);
INSERT INTO `drugs` VALUES (58, 'drug.png', '复方丹参片', 'FFDS028', 0, 15.50);
INSERT INTO `drugs` VALUES (59, 'drug.png', '盐酸西替利嗪片', 'YSXTLQ029', 0, 19.80);
INSERT INTO `drugs` VALUES (60, 'drug.png', '格列美脲片', 'GLMM030', 1, 32.50);

-- ----------------------------
-- Table structure for order
-- ----------------------------
DROP TABLE IF EXISTS `order`;
CREATE TABLE `order`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `illness` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '病情信息',
  `illnessFlag` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '是否就诊过 1就诊过，0没有就诊',
  `illnessTime` datetime NULL DEFAULT NULL COMMENT '患病时间，1一周内，2一月内，3半年内，4半年以上',
  `userID` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '用户id',
  `pic` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '图片字段',
  `patientId` int NOT NULL COMMENT '患者id根据id查找user-profiles查找对应的信息',
  `orderID` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '订单编号',
  `status` tinyint NULL DEFAULT 0 COMMENT '支付状态',
  `payment` decimal(10, 2) NULL DEFAULT NULL COMMENT '支付金额',
  `payment_time` datetime NULL DEFAULT NULL COMMENT '支付时间',
  `payment_method` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '支付方式',
  `trade_no` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '支付宝交易号',
  `orderType` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '订单类型',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 22 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of order
-- ----------------------------
INSERT INTO `order` VALUES (4, NULL, NULL, NULL, '9d859c9a-c25a-475e-a88c-a6c874a48010', NULL, 24, '176104469816724', 0, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `order` VALUES (5, NULL, NULL, NULL, '9d859c9a-c25a-475e-a88c-a6c874a48010', NULL, 24, '176104475155024', 0, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `order` VALUES (6, NULL, NULL, NULL, '9d859c9a-c25a-475e-a88c-a6c874a48010', NULL, 24, '176104479331124', 0, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `order` VALUES (7, NULL, NULL, NULL, '9d859c9a-c25a-475e-a88c-a6c874a48010', NULL, 24, '176104553949824', 0, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `order` VALUES (8, NULL, NULL, NULL, '9d859c9a-c25a-475e-a88c-a6c874a48010', NULL, 24, '176104568896124', 0, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `order` VALUES (9, NULL, NULL, NULL, '9d859c9a-c25a-475e-a88c-a6c874a48010', NULL, 23, '176105743352723', 0, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `order` VALUES (10, NULL, NULL, NULL, '9d859c9a-c25a-475e-a88c-a6c874a48010', NULL, 23, '176105760525323', 0, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `order` VALUES (11, NULL, NULL, NULL, '9d859c9a-c25a-475e-a88c-a6c874a48010', NULL, 23, '176105822289823', 0, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `order` VALUES (12, NULL, NULL, NULL, '9d859c9a-c25a-475e-a88c-a6c874a48010', NULL, 23, '176105971625123', 0, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `order` VALUES (13, NULL, NULL, NULL, '9d859c9a-c25a-475e-a88c-a6c874a48010', NULL, 23, '176105974996023', 0, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `order` VALUES (14, NULL, NULL, NULL, '9d859c9a-c25a-475e-a88c-a6c874a48010', NULL, 23, '176106001157923', 0, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `order` VALUES (15, NULL, NULL, NULL, '9d859c9a-c25a-475e-a88c-a6c874a48010', NULL, 23, '176106028344023', 0, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `order` VALUES (16, NULL, NULL, NULL, '9d859c9a-c25a-475e-a88c-a6c874a48010', NULL, 23, '176106037437723', 0, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `order` VALUES (17, NULL, NULL, NULL, '9d859c9a-c25a-475e-a88c-a6c874a48010', NULL, 23, '176106085410823', 0, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `order` VALUES (18, NULL, NULL, NULL, '9d859c9a-c25a-475e-a88c-a6c874a48010', NULL, 23, '176106096746923', 0, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `order` VALUES (19, NULL, NULL, NULL, '9d859c9a-c25a-475e-a88c-a6c874a48010', NULL, 23, '176106117706623', 0, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `order` VALUES (20, NULL, NULL, NULL, '9d859c9a-c25a-475e-a88c-a6c874a48010', NULL, 23, '176106175073523', 0, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `order` VALUES (21, NULL, NULL, NULL, '9d859c9a-c25a-475e-a88c-a6c874a48010', NULL, 23, '176174369981823', 0, NULL, NULL, NULL, NULL, NULL);

-- ----------------------------
-- Table structure for upload
-- ----------------------------
DROP TABLE IF EXISTS `upload`;
CREATE TABLE `upload`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `files` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 7 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of upload
-- ----------------------------
INSERT INTO `upload` VALUES (2, 'd373fc3247b915500920e949fea25948.jpg', NULL);
INSERT INTO `upload` VALUES (3, 'c179a849f311237ebf6d7b7ab3eaee75.jpg', NULL);
INSERT INTO `upload` VALUES (4, 'd48797e14720c289bd8a1a1797bd3609.jpg', NULL);
INSERT INTO `upload` VALUES (5, 'b3aaad1a97c490e1023400c95b7915f1.jpg', NULL);
INSERT INTO `upload` VALUES (6, '5738c366761325ddeb1cc56b0ec33a56.jpg', NULL);

-- ----------------------------
-- Table structure for user-profiles
-- ----------------------------
DROP TABLE IF EXISTS `user-profiles`;
CREATE TABLE `user-profiles`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `userId` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '光联用户id',
  `real_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '真实姓名',
  `birth_date` datetime NULL DEFAULT NULL COMMENT '出生日期',
  `gender` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '性别',
  `id_card` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '加密后的身份证号',
  `id_card_hash` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '脱敏后的身份证号',
  `createdAt` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建时间',
  `updatedAt` datetime NULL DEFAULT NULL COMMENT '修改时间',
  PRIMARY KEY (`id`, `userId`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 25 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of user-profiles
-- ----------------------------
INSERT INTO `user-profiles` VALUES (9, '', '张三', '2000-01-01 00:00:00', '男', '350***********2338', '$2b$10$W/9EthuKk2pXdVRxY8Bz/.XZUqOEFlMtLbK.JT4tEDQRfkA.3ZcF6', '2025-10-07 15:38:07.1650', '2025-10-07 15:38:07');
INSERT INTO `user-profiles` VALUES (10, '', '张三', '2000-01-01 00:00:00', '男', '350***********2338', '$2b$10$vjxos5W9DD/Fu6FCWmvwmOkhbPxQzLD4uUDGd3DfdTNw4K7DBbDMK', '2025-10-07 15:38:21.6860', '2025-10-07 15:38:22');
INSERT INTO `user-profiles` VALUES (11, '', '张三', '2000-01-01 00:00:00', '男', '350***********2338', '$2b$10$.jJAUD5NRXC6ZrZ.Cs4U9uCfssF20DXPLL/holLrlt6xLDRkWIkU.', '2025-10-07 15:39:59.3910', '2025-10-07 15:39:59');
INSERT INTO `user-profiles` VALUES (23, '9d859c9a-c25a-475e-a88c-a6c874a48010', '张三', '2000-01-01 00:00:00', '男', '350***********2338', '$2b$10$txgzMiQQXRyZo0rUIvp.pOSi9Tao0PEL1l3HpjNlx3Zxz84zWrs4a', '2025-10-15 14:12:07.6840', '2025-10-15 14:12:08');
INSERT INTO `user-profiles` VALUES (24, '9d859c9a-c25a-475e-a88c-a6c874a48010', '张三', '2000-01-01 00:00:00', '男', '350***********2338', '$2b$10$1dSHEElJk5bf48fNWAT7aO8qdaSPFDNJfk84lkXTwjdnKooCii.EO', '2025-10-15 14:18:53.7670', '2025-10-15 14:18:54');

-- ----------------------------
-- Table structure for users
-- ----------------------------
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `username` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `password` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `userId` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `avatar` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `mobile` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `account` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `createdAt` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `collect` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `attention` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `score` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `discountCoupon` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 3 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of users
-- ----------------------------
INSERT INTO `users` VALUES (2, 'account', '$2b$10$LIHlX.TuehN7Op3TBKHCkOTN2PHPK8Zv1dVsLQkmDfy5YZNbDToj.', '9d859c9a-c25a-475e-a88c-a6c874a48010', '03632d702b5ceec8946827630879b819.jpg', NULL, '纯情打仗蓝', '2025-09-25 16:34:21', NULL, NULL, NULL, '2');

SET FOREIGN_KEY_CHECKS = 1;

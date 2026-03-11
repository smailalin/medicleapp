const express = require('express');
const router = express.Router();
const doctorAuthController = require('../controller/doctorAuth');
const adminDoctorController = require('../controller/adminDoctor');
const { authMiddleware } = require('../middleware/auth');
const multer = require('multer');
const upload = multer({ dest: 'uploads/' });

// 用户提交医生认证申请
router.post('/submit', authMiddleware, upload.single('certificate'), doctorAuthController.submitAuth);

// 用户获取自己的认证状态
router.get('/status', authMiddleware, doctorAuthController.getAuthStatus);

// 管理员获取待审核列表 (可以加上管理员权限校验，如果需要的话)
router.get('/admin/list', authMiddleware, doctorAuthController.getAdminAuthList);

// 管理员审核申请
router.post('/admin/review', authMiddleware, doctorAuthController.reviewAuth);

// 管理员获取医生列表
router.get('/admin/doctor/list', authMiddleware, adminDoctorController.getAdminDoctorList);

// 管理员更新医生状态
router.post('/admin/doctor/status', authMiddleware, adminDoctorController.updateDoctorStatus);

module.exports = router;

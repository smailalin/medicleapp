const express = require('express');
const router = express.Router();
const { authMiddleware, optionalAuth } = require('../middleware/auth');
const doctorController = require('../controller/doctor')

// 获取推荐医生列表 (可选鉴权，用于同步关注状态)
router.get('/getrecommenddoctor', optionalAuth, doctorController.getrecommenddoctor)

// 关注医生
router.post('/followdoctor',authMiddleware,doctorController.followdoctor)


// 获取我关注的医生
router.get('/getfollowdoctors',authMiddleware,doctorController.getfollowdoctors)

// 获取关注医生的文章
router.get('/getfollowdoctorarticle',authMiddleware,doctorController.getfollowdoctorarticle)

// 获取医生详情 (包含文章列表)
router.get('/getdoctordetail/:id', optionalAuth, doctorController.getdoctordetail)

module.exports = router;
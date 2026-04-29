const express = require('express');
const router = express.Router();
const adminController = require('../controller/admin');

// 管理端登录
router.post('/login', adminController.login);

// 管理端注册
router.post('/register', adminController.register);

// 验证 Token 有效性
router.get('/verify', adminController.verifyToken);

module.exports = router;

const express = require('express');
const router = express.Router();
const dashboardController = require('../controller/dashboard');

// 获取仪表盘核心指标
router.get('/metrics', dashboardController.getMetrics);

module.exports = router;

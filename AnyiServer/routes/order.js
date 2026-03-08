const express = require('express');
const router = express.Router();
const { authMiddleware } = require('../middleware/auth');
const orderController = require('../controller/order');

// 获取用户订单包括药品订单和问诊订单
router.get('/getorder',authMiddleware,orderController.getorder);

// 获取药品订单
router.get('/getdrugorder',authMiddleware,orderController.getdrugorder);

// 获取个人历史问诊的订单
router.get('/historyconsult',authMiddleware,orderController.historyconsult);

module.exports = router;
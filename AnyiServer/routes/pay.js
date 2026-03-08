const express = require('express');
const router = express.Router();

const payController = require('../controller/pay')

// 创建订单
router.post('/createOrder',payController.createOrder)

// 支付宝异步通知（不需要身份验证）
router.post('/alipay/notify', payController.alipayNotify)

router.get('/order/status', payController.getOrderStatus);
module.exports = router;
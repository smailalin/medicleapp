const express = require('express');
const router = express.Router();
const { generateOrder, confirmOrder } = require('../controller/drugorder');



//1.生成订单号，和下单时间，和金额，存储本地数据库
// 前端要发送药品信息，然后后端计算真实金额返回前端
router.post('/generateOrder',generateOrder)

// 2.确定订单，前端手机订单信息，收货地址，订单号，下单时间，药品信息，金额
// 创建订单生成订单号，存储本地数据库
router.post('/confirmOrder',confirmOrder)

module.exports = router;

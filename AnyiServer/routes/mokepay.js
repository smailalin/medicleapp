const express = require('express');
const router = express.Router();
const mokepayController = require('../controller/mokepay');
const OrderGenerator = require('../utils/orderGenerator')

// 生成订单
router.post('/generate', (req, res) => {
    const orderId = OrderGenerator()
    res.send({
        code: 200,
        message: '订单生成成功',
        data: {
            orderId
        }
    })
})



// 创建支付订单,提问订单的基本信息
router.post('/create', mokepayController.createPayOrder);

// 模拟支付
router.post('/pay', mokepayController.payOrder);


module.exports = router;
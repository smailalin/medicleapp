const express = require('express');
const router = express.Router();
const { authMiddleware } = require('../middleware/auth');

const addressController = require('../controller/address');

// 获取用户收货地址
router.get('/getaddress',authMiddleware,addressController.getaddress);

// 新增收货地址
router.post('/addaddress',authMiddleware,addressController.addaddress);

// 编辑收货地址
router.post('/updateaddress',authMiddleware,addressController.updateaddress)

// 删除收货地址
router.post('/deleteaddress',authMiddleware,addressController.deleteaddress)

module.exports = router;
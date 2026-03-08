const express = require('express');
const router = express.Router();
const { getMedicines } = require('../controller/medicines')

// 获取所有药品
router.get('/getMedicines', getMedicines)

module.exports = router;
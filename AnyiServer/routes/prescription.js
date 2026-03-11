const express = require('express');
const router = express.Router();
const prescriptionController = require('../controller/prescription');

// 创建处方
router.post('/create', prescriptionController.createPrescription);

// 获取处方详情
router.get('/:id', prescriptionController.getPrescription);

module.exports = router;

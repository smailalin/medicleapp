const express = require('express');
const router = express.Router();
const medicineStockController = require('../controller/medicineStock');

router.get('/summary', medicineStockController.getSummary);
router.get('/list', medicineStockController.getStockList);
router.get('/records', medicineStockController.getStockRecords);
router.post('/operate', medicineStockController.operateStock);

module.exports = router;

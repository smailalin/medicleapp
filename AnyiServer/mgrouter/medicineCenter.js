const express = require('express');
const router = express.Router();
const medicineCenterController = require('../controller/medicineCenter');

router.get('/summary', medicineCenterController.getSummary);
router.get('/list', medicineCenterController.getList);
router.patch('/shelf', medicineCenterController.updateShelfStatus);

module.exports = router;

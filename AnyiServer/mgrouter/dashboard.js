const express = require('express');
const router = express.Router();
const dashboardController = require('../controller/dashboard');

router.get('/metrics', dashboardController.getMetrics);
router.get('/panels', dashboardController.getPanels);

module.exports = router;

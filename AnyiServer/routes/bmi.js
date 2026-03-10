const express = require('express');
const router = express.Router();

const { createRecord, getRecords } = require('../controller/bmi');

router.post('/records', createRecord);
router.get('/records', getRecords);

module.exports = router;

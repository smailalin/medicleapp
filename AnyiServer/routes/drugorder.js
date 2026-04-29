const express = require('express');
const router = express.Router();
const { generateOrder, confirmOrder, getOrderList, shipOrder, payOrder, applyRefund, cancelOrder, getCancelRequests, approveCancel, rejectCancel } = require('../controller/drugorder');

router.post('/generateOrder', generateOrder)

router.post('/confirmOrder', confirmOrder)

router.get('/list', getOrderList)

router.post('/ship', shipOrder)

router.post('/payOrder', payOrder)

router.post('/applyRefund', applyRefund)

router.post('/cancelOrder', cancelOrder)

router.get('/cancelRequests', getCancelRequests)

router.post('/approveCancel', approveCancel)

router.post('/rejectCancel', rejectCancel)

module.exports = router;
const express = require('express');
const router = express.Router();
const consultationController = require('../controller/consultation');

// 发起问诊
router.post('/create', consultationController.createConsultation);

// 获取等待队列（医生端）
router.get('/pending', consultationController.getPendingConsultations);

// 医生接单
router.post('/accept', consultationController.acceptConsultation);

// 获取我的问诊列表
router.get('/my', consultationController.getMyConsultations);

// 获取问诊详情
router.get('/:consultation_id', consultationController.getConsultationDetail);

// 获取问诊历史消息
router.get('/:consultation_id/messages', consultationController.getConsultationMessages);

// 结束问诊
router.post('/:consultation_id/end', consultationController.endConsultation);

// 取消问诊（患者在未接单前可取消）
router.post('/:consultation_id/cancel', consultationController.cancelConsultation);

module.exports = router;


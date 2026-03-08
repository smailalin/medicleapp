const express = require('express');
const router = express.Router();
const customerServiceController = require('../controller/customerService');

// 获取待处理工单列表
router.get('/waiting-tickets', customerServiceController.getWaitingTickets);

// 接入工单
router.post('/access-ticket', customerServiceController.accessTicket);

// 分页获取聊天记录
router.get('/messages', customerServiceController.getTicketMessages);

// 发送消息
router.post('/send-message', customerServiceController.sendMessage);

// 结束会话
router.post('/resolve-ticket', customerServiceController.resolveTicket);

module.exports = router;

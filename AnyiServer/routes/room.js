const express = require('express');
const router = express.Router();

const patientRoom = require('../controller/patientRoom');
const doctorRoom = require('../controller/doctorRoom');
// 共享或未重构逻辑
const { upload } = require('../middleware/multer');
const { sendMessage, getChatMessages, uploadImage } = require('../controller/room');

// 用户端接口
// 查看用户的问诊列表
router.get('/userSessions', patientRoom.getUserSessions);
// 获取当前问诊的信息
router.post('/getconsultationinfo', patientRoom.getconsultationinfo);
// 创建会话表
router.post('/chatSessions', patientRoom.chatSessions);

// 获取会话消息
router.get('/getChatMessages/:session_id', getChatMessages);

// 图片上传
router.post('/upload', upload.single('file'), uploadImage);





// 医生端接口
router.get('/pendingSessions', doctorRoom.getPendingSessions); // 获取等待接入列表
router.post('/acceptSession', doctorRoom.acceptSession);     // 医生接诊
// 获取接诊列表
router.get('/acceptSessions', doctorRoom.getAcceptSessions);
// 发送消息
router.post('/sendMessage', sendMessage);
module.exports = router;
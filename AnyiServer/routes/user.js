const express = require('express');
const router = express.Router();

// 用户自身相关
const {
  getcode,
  getresetcode,
  register,
  resetpassword,
  login,
  getsalt,
  getuserinfo,
  upavatar,
  updateuserinfo,
  updatepassword,
  getfamilyfiles,
  addfamilyfiles,
  delfamilyfiles,
  upfamilyfiles,
  applyForHumanService,
  userSendMessage,
  getTicketMessages,
  getUserActiveTicket,
} = require('../controller/user');

// 引入multer接受图片
const multer = require('multer');
const upload = multer({ dest: 'uploads/' });

// 获取验证码（注册）
router.post('/getcode', getcode);
// 获取验证码（忘记密码）
router.post('/getresetcode', getresetcode);
// 注册
router.post('/register', register);
// 忘记密码-重置
router.post('/resetpassword', resetpassword);
// 登入
router.post('/login', login);
// 获取随机盐
router.post('/getsalt', getsalt);

// 获取用户信息 (需要认证)
router.post('/getuserinfo', getuserinfo);

// 更新用户信息
router.post('/updateuserinfo', updateuserinfo);

// 修改密码
router.post('/updatepassword', updatepassword);

// 更换头像接口
router.post('/upavatar', upload.single('avatar'), upavatar);

// 新增用户家庭档案个人信息
router.post('/addfamilyfiles', addfamilyfiles);

// 删除用户家庭档案个人信息
router.post('/delfamilyfiles', delfamilyfiles);

// 修改用户家庭档案的个人信息
router.post('/upfamilyfiles', upfamilyfiles);

// 获取用户的家庭档案
router.get('/familyfiles', getfamilyfiles);

// 人工客服相关
router.post('/customer-service/apply', applyForHumanService);
router.post('/customer-service/send', userSendMessage);
router.get('/customer-service/messages', getTicketMessages);
router.get('/customer-service/active-ticket', getUserActiveTicket);

module.exports = router;

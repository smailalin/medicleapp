const express = require('express');
const router = express.Router();
// 用户自身相关
const { getcode, register, login, getsalt, getuserinfo, upavatar } = require('../controller/user');
// 家庭档案相关 addfamilyfiles
const { getfamilyfiles,addfamilyfiles,delfamilyfiles, upfamilyfiles } = require('../controller/user');

// 引入multer接受图片
const multer = require("multer");
const upload = multer({ dest: "uploads/" });
// 获取验证码
router.post('/getcode', getcode);
// 注册
router.post('/register', register);
// 登入
router.post('/login', login);
// 获取随机盐
router.post('/getsalt', getsalt);

// 获取用户信息 (需要认证)
router.post('/getuserinfo', getuserinfo);

// 更新用户信息
router.post('/updateuserinfo', require('../controller/user').updateuserinfo);

// 更换头像接口
router.post('/upavatar', upload.single("avatar"), upavatar)



// 新增用户家庭档案个人信息
router.post('/addfamilyfiles', addfamilyfiles)

// 删除用户家庭档案个人信息
router.post('/delfamilyfiles',delfamilyfiles)

// 修改用户家庭档案的个人信息
router.post('/upfamilyfiles',upfamilyfiles)

// 获取用户的家庭档案
router.get('/familyfiles', getfamilyfiles)
module.exports = router;

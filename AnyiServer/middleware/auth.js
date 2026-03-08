const { expressjwt: jwt } = require('express-jwt');
const pool = require('../config/database');

// 鉴权中间件
const authMiddleware = jwt({
  secret: process.env.JWT_SECRET, // 必须与生成 token 时的密钥一致
  algorithms: ["HS256"], // 必须与生成 token 时的算法一致
}).unless({
  // 排除不需要 token 认证的接口
  // 使用正则表达式匹配，因为前端可能发送 //users/getsalt（双斜杠）
  path: [
    /^\/+users\/getcode$/,    // 匹配 /users/getcode 
    /^\/+users\/register$/,   // 匹配 /users/register 
    /^\/+users\/login$/,      // 匹配 /users/login 
    /^\/+users\/getsalt$/,    // 匹配 /users/getsalt 
    /^\/+article\/getarticles$/,    // 匹配 /article/getarticles 
    /^\/+article\/getarticleDetail$/,    // 匹配 /article/getarticleDetail 
    /^\/+article\/getarticleComment$/,
    /^\/+article\/addview$/,
    /^\/+doctor\/getrecommenddoctor$/,
    /^\/+pay\/alipay\/notify$/,
    /^\/+admin\/login$/,
    /^\/+admin\/register$/,
  ],
})

// 医生权限验证中间件
const requireDoctor = async (req, res, next) => {
  try {
    const { user_id } = req.auth;
    
    // 查询用户角色
    const [userResult] = await pool.query('SELECT role FROM users WHERE user_id = ?', [user_id]);
    
    if (userResult.length === 0) {
      return res.status(404).send({ code: 404, message: '用户不存在' });
    }
    
    // 统一判定逻辑：0 为患者，1 为医生 (兼容字符串和数字)
    const role = userResult[0].role;
    if (role === 0 || role === '0' || role === 'patient') {
      return res.status(403).send({ code: 403, message: '需要医生权限' });
    }
    
    next();
  } catch (err) {
    console.error('Doctor auth error:', err);
    return res.status(500).send({ code: 500, message: '权限验证失败' });
  }
};

// 患者权限验证中间件（如需要）
const requirePatient = async (req, res, next) => {
  try {
    const { user_id } = req.auth;
    
    // 查询用户角色
    const [userResult] = await pool.query('SELECT role FROM users WHERE user_id = ?', [user_id]);
    
    if (userResult.length === 0) {
      return res.status(404).send({ code: 404, message: '用户不存在' });
    }
    
    const role = userResult[0].role;
    if (role !== 0 && role !== '0' && role !== 'patient') {
      return res.status(403).send({ code: 403, message: '需要患者权限' });
    }
    
    next();
  } catch (err) {
    console.error('Patient auth error:', err);
    return res.status(500).send({ code: 500, message: '权限验证失败' });
  }
};

// 可选鉴权中间件（如果带了 token 就解析，不带也不报错）
const optionalAuth = jwt({
  secret: process.env.JWT_SECRET,
  algorithms: ["HS256"],
  credentialsRequired: false,
});

module.exports = { authMiddleware, optionalAuth, requireDoctor, requirePatient };


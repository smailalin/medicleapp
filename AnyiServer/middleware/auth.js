const { expressjwt: jwt } = require('express-jwt');
const pool = require('../config/database');

const authMiddleware = jwt({
  secret: process.env.JWT_SECRET,
  algorithms: ['HS256'],
}).unless({
  path: [
    /^\/+users\/getcode$/,
    /^\/+users\/register$/,
    /^\/+users\/login$/,
    /^\/+users\/getsalt$/,
    /^\/+users\/getresetcode$/,
    /^\/+users\/resetpassword$/,
    /^\/+article\/getarticles$/,
    /^\/+article\/getarticleDetail$/,
    /^\/+article\/getarticleComment$/,
    /^\/+article\/addview$/,
    /^\/+article\/getcategories$/,
    /^\/+article\/getarticlesByCategory$/,
    /^\/+article\/searcharticles$/,
    /^\/+home\/+homeData\/articles\/page$/,
    /^\/+doctor\/getrecommenddoctor$/,
    /^\/+pay\/alipay\/notify$/,
    /^\/+admin\/login$/,
    /^\/+admin\/register$/,
  ],
});

const requireDoctor = async (req, res, next) => {
  try {
    const { user_id } = req.auth;
    const [userResult] = await pool.query('SELECT role FROM users WHERE user_id = ?', [user_id]);

    if (userResult.length === 0) {
      return res.status(404).send({ code: 404, message: '用户不存在' });
    }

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

const requirePatient = async (req, res, next) => {
  try {
    const { user_id } = req.auth;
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

const optionalAuth = jwt({
  secret: process.env.JWT_SECRET,
  algorithms: ['HS256'],
  credentialsRequired: false,
});

module.exports = { authMiddleware, optionalAuth, requireDoctor, requirePatient };

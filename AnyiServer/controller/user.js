const crypto = require('crypto');
const bcrypt = require('bcryptjs');
const { sendMail, emailSignUp } = require('../utils/emailServer.js');
const pool = require('../config/database.js');
const { redisClient } = require('../config/redis');
const { sign } = require('../utils/jwt');
const { decryptedData } = require('../utils/decryptedData')
const { encryptedData } = require('../utils/encryptedData')
const path = require('path');
const fs = require('fs');

const { userRouter,doctorRouter } = require('../utils/returnRoutes.js')
const customerServiceController = require('./customerService');

// 导出客服相关方法
exports.applyForHumanService = customerServiceController.applyForHumanService;
exports.userSendMessage = customerServiceController.userSendMessage;
exports.getTicketMessages = customerServiceController.getTicketMessages;
exports.getUserActiveTicket = customerServiceController.getUserActiveTicket;

// 验证码存储
const codes = new Map();
const CODE_TYPES = {
    REGISTER: 'register',
    RESET_PASSWORD: 'reset_password',
};
const CODE_EXPIRES_SECONDS = 5 * 60;

function getRedisCodeKey(type, email) {
    return `verification_code:${type}:${email}`;
}

function isRedisReady() {
    return Boolean(redisClient?.isOpen);
}


function generateCode() {
    const n = crypto.randomInt(0, 1000000);
    return String(n).padStart(6, '0');
}

function getCodeKey(type, email) {
    return `${type}:${email}`;
}

function isValidEmail(email) {
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    return emailRegex.test(email);
}

function sendCode({ email, type, account, res }) {
    const key = getCodeKey(type, email);
    const existingData = codes.get(key);
    const now = Date.now();

    if (existingData && existingData.lastSentAt) {
        const timeDiff = now - existingData.lastSentAt;
        if (timeDiff < 60 * 1000) {
            const waitSeconds = Math.ceil((60 * 1000 - timeDiff) / 1000);
            return res.status(429).send({ code: 429, message: `请等待 ${waitSeconds} 秒后再重试` });
        }
    }

    const code = generateCode();
    const codeData = {
        email,
        account: account || null,
        type,
        code,
        expires: now + CODE_EXPIRES_SECONDS * 1000,
        lastSentAt: now,
        attempts: 0,
        maxAttempts: 3,
        createdAt: now,
    };
    codes.set(key, codeData);

    if (isRedisReady()) {
        redisClient
            .set(getRedisCodeKey(type, email), JSON.stringify(codeData), { EX: CODE_EXPIRES_SECONDS })
            .catch((err) => {
                console.error('Write verification code to Redis error:', err);
            });
    }

    console.log(`Generated verification code [${type}] for ${email}: ${code}`);
    return emailSignUp(email, code, res);
}

exports.getcode = (req, res) => {
    const { email } = req.body;
    if (!email) {
        return res.status(400).send({ code: 400, message: '请输入邮箱地址' });
    }
    if (!isValidEmail(email)) {
        return res.status(400).send({ code: 400, message: '邮箱格式不正确' });
    }
    return sendCode({ email, type: CODE_TYPES.REGISTER, res });
}

exports.getresetcode = async (req, res) => {
    const { account, email } = req.body;
    if (!account || !email) {
        return res.status(400).send({ code: 400, message: '请输入账号和邮箱' });
    }
    if (!isValidEmail(email)) {
        return res.status(400).send({ code: 400, message: '邮箱格式不正确' });
    }

    try {
        const [results] = await pool.query('SELECT user_id FROM users WHERE account = ? AND email = ?', [account, email]);
        if (results.length === 0) {
            return res.status(400).send({ code: 400, message: '账号或邮箱不正确' });
        }
        return sendCode({ email, type: CODE_TYPES.RESET_PASSWORD, account, res });
    } catch (err) {
        console.error('Get reset code error:', err);
        return res.status(500).send({ code: 500, message: '服务器错误，请稍后再试' });
    }
}

exports.register = async (req, res) => {
    const { account, email, password, code, salt } = req.body;
    if (!account || !email || !password || !code || !salt) {
        return res.status(400).send({ code: 400, message: '请填写完整的注册信息' });
    }

    const registerCodeKey = getCodeKey(CODE_TYPES.REGISTER, email);
    const entry = codes.get(registerCodeKey);
    if (!entry) {
        return res.status(400).send({ code: 400, message: '请先获取验证码' });
    }

    if (Date.now() > entry.expires) {
        codes.delete(registerCodeKey);
        return res.status(400).send({ code: 400, message: '验证码已过期，请重新获取' });
    }

    if (entry.attempts >= entry.maxAttempts) {
        codes.delete(registerCodeKey);
        return res.status(400).send({ code: 400, message: '验证码错误次数过多，请重新获取' });
    }

    if (entry.code !== String(code).trim()) {
        entry.attempts += 1;
        codes.set(registerCodeKey, entry);
        return res.status(400).send({ code: 400, message: '验证码错误' });
    }

    codes.delete(registerCodeKey);

    const checkSql = 'SELECT * FROM users WHERE email = ?';
    try {
        const [results] = await pool.query(checkSql, [email]);

        if (results.length > 0) {
            return res.status(400).send({ code: 400, message: '该邮箱已被注册' });
        }

        const user_id = crypto.randomUUID();
        const sql = 'INSERT INTO users (account, user_id, email, password, username, salt,avatar) VALUES (?, ?, ?, ?, ?, ?,?)';
        const defaultAvatar = 'defaultavatar.png';
        const defaultName = `用户_${account}`;

        await pool.query(sql, [account, user_id, email, password, defaultName, salt, defaultAvatar]);
        return res.send({ code: 200, message: '注册成功' });
    } catch (err) {
        console.error('Registration error:', err);
        return res.status(500).send({ code: 500, message: '注册失败，请稍后再试' });
    }
}

exports.resetpassword = async (req, res) => {
    const { account, email, code, password, salt } = req.body;
    if (!account || !email || !code || !password || !salt) {
        return res.status(400).send({ code: 400, message: '请填写完整信息' });
    }

    if (!isValidEmail(email)) {
        return res.status(400).send({ code: 400, message: '邮箱格式不正确' });
    }

    const resetCodeKey = getCodeKey(CODE_TYPES.RESET_PASSWORD, email);
    const entry = codes.get(resetCodeKey);
    if (!entry) {
        return res.status(400).send({ code: 400, message: '请先获取验证码' });
    }

    if (entry.account && entry.account !== account) {
        return res.status(400).send({ code: 400, message: '账号不匹配' });
    }

    if (Date.now() > entry.expires) {
        codes.delete(resetCodeKey);
        return res.status(400).send({ code: 400, message: '验证码已过期' });
    }

    if (entry.attempts >= entry.maxAttempts) {
        codes.delete(resetCodeKey);
        return res.status(400).send({ code: 400, message: '验证码错误次数过多' });
    }

    if (entry.code !== String(code).trim()) {
        entry.attempts += 1;
        codes.set(resetCodeKey, entry);
        return res.status(400).send({ code: 400, message: '验证码错误' });
    }

    try {
        const [results] = await pool.query('SELECT user_id FROM users WHERE account = ? AND email = ?', [account, email]);
        if (results.length === 0) {
            return res.status(400).send({ code: 400, message: '账号或邮箱不正确' });
        }

        await pool.query('UPDATE users SET password = ?, salt = ?, updated_at = NOW() WHERE account = ? AND email = ?', [
            password,
            salt,
            account,
            email,
        ]);

        codes.delete(resetCodeKey);
        return res.send({ code: 200, message: '重置密码成功' });
    } catch (err) {
        console.error('Reset password error:', err);
        return res.status(500).send({ code: 500, message: '重置密码失败' });
    }
}
exports.getsalt = async (req, res) => {
    const { account } = req.body;

    const sql = 'SELECT salt FROM users WHERE account = ?';
    try {
        const [results] = await pool.query(sql, [account]);
        if (results.length === 0) {
            return res.status(400).send({ code: 400, message: '用户不存在' });
        }
        const salt = results[0].salt;
        return res.send({ code: 200, message: '获取成功', data: { salt } });
    } catch (err) {
        console.error('Get salt error:', err);
        return res.status(500).send({ code: 500, message: '服务器错误' });
    }
}

exports.login = async (req, res) => {
    const { account, password, clientType } = req.body; // clientType: 'user' 或 'doctor'
    if (!account || !password) {
        return res.status(400).send({ code: 400, message: '请输入账号和密码' });
    }

    const checkSql = 'SELECT * FROM users WHERE account = ?';
    try {
        const [results] = await pool.query(checkSql, [account]);

        if (results.length === 0) {
            return res.status(400).send({ code: 400, message: '用户不存在' });
        }

        const user = results[0];
        
        user.avatar = `http://${process.env.DB_HOST}:${process.env.PORT}/uploads/${user.avatar}` 
        
        // 如果是用户端登录且用户是医生，允许登录并返回用户端路由
        const isDoctorLoginToUser = clientType === 'user' && (user.role === 1 || user.role === '1');
        const routes = (user.role === 0 || user.role === '0' || isDoctorLoginToUser) ? userRouter() : doctorRouter();

        const isPasswordValid = password === user.password;
        if (!isPasswordValid) {
            return res.status(400).send({ code: 400, message: '密码不正确' });
        }

        // 医生账号状态校验：如果被禁用，禁止登录
        if (user.role === 1 || user.role === '1') {
            const status = String(user.status);
            if (status === '0') {
                return res.status(403).send({ code: 403, message: '账号已被封禁，请联系管理员' });
            }
        }

        const token = sign({ user_id: user.user_id, account: user.account, email: user.email, loginType: clientType });
        return res.send({
            code: 200,
            message: '登录成功',
            data: {
                token,
                account: user.account,
                username:user.username,
                email:user.email,
                avatar: user.avatar,
                user_id: user.user_id,
                birthday: user.birthday,
                real_name: user.real_name,
                mobile: user.mobile,
                gender: user.gender,
                motto: user.motto,
                role: String(user.role), 
                loginType: clientType, // 返回登录端类型
                routes
            }
        });
    } catch (err) {
        console.error('Login error:', err);
        return res.status(500).send({ code: 500, message: '登录失败，请稍后再试' });
    }
}


exports.getuserinfo = async (req, res) => {
    const { user_id, loginType } = req.auth;
    try {
        const sql = 'SELECT account,username,email,avatar,user_id,birthday,real_name,mobile,gender,motto,role FROM users WHERE user_id = ?';
        const [results] = await pool.query(sql, [user_id]);
        if (results.length === 0) {
            return res.status(400).send({ code: 400, message: '用户不存在' });
        }
        const userinfo = results[0];

        // --- 获取用户统计信息 ---
        const [followResult] = await pool.query('SELECT COUNT(*) as count FROM user_follow WHERE follower_id = ?', [user_id]);
        userinfo.follow_count = followResult[0].count;

        const [fansResult] = await pool.query('SELECT COUNT(*) as count FROM user_follow WHERE followed_id = ?', [user_id]);
        userinfo.fans_count = fansResult[0].count;

        const [likeResult] = await pool.query('SELECT COUNT(*) as count FROM article_like WHERE user_id = ?', [user_id]);
        userinfo.like_count = likeResult[0].count;

        const [collectResult] = await pool.query('SELECT COUNT(*) as count FROM article_collect WHERE user_id = ?', [user_id]);
        userinfo.collect_count = collectResult[0].count;

        userinfo.role = String(userinfo.role); 
        userinfo.avatar = `http://${process.env.DB_HOST}:${process.env.PORT}/uploads/${userinfo.avatar}` 
        
        // 根据登录端类型返回路由
        userinfo.loginType = loginType;
        const isDoctorLoginToUser = loginType === 'user' && (userinfo.role === '1');
        userinfo.routes = (userinfo.role === '0' || isDoctorLoginToUser) ? userRouter() : doctorRouter();
        
        return res.send({ code: 200, message: '获取用户信息成功', data: userinfo });
    } catch (err) {
        console.error('Get user info error:', err);
        return res.status(500).send({ code: 500, message: '获取用户信息失败' });
    }
}

exports.upavatar = async (req, res) => {
    const { user_id } = req.auth;
    if (!req.file) {
        return res.status(400).send({ code: 400, message: "请上传头像图片" });
    }
    if (req.file) {
        const ext = path.extname(req.file.originalname);
        const newPath = req.file.path + ext;
        fs.renameSync(req.file.path, newPath);
        const filename = path.basename(newPath);

        try {
            const sql = "UPDATE users SET avatar = ? WHERE user_id = ?";
            await pool.query(sql, [filename, user_id]);
            const avatar = `http://${process.env.DB_HOST}:${process.env.PORT}/uploads/${filename}`;
            return res.send({ code: 200, message: '头像更新成功', data: { avatar } });
        } catch (err) {
            console.error('Update avatar error:', err);
            return res.status(500).send({ code: 500, message: '更新失败' });
        }
    }
}

exports.addfamilyfiles = async(req,res) =>{
    const { user_id } =req.auth;
    const { familyUserInfo } = req.body;
    const { real_name,birthday,gender,id_card } = decryptedData(familyUserInfo);

    const id_card_encryp = encryptedData(id_card);
    if(!real_name || !birthday || !gender || !id_card) {
        return res.send({code:401,message:'请填写完整的家庭成员信息'});
    }
    try {
        const sql = 'SELECT * FROM familyfiles WHERE (real_name = ? AND user_id = ?) OR id_card = ?';
        const [results] = await pool.query(sql, [real_name, user_id, id_card_encryp]);
        if (results.length > 0) {
            return res.send({ code: 400, message: '该家庭成员已存在', data:{results}});
        }
        const sql2 = 'INSERT INTO familyfiles (user_id,real_name,birthday,gender,id_card, id_card_encryp) VALUES (?, ?, ?, ?, ?, ?)';
        await pool.query(sql2, [user_id,real_name,birthday,gender,id_card_encryp,id_card_encryp]);
        return res.send({ code: 200, message: '添加家庭成员成功' });
    } catch (err) {
        console.error('Add family files error:', err);
        return res.status(500).send({ code: 500, message: '添加失败' });
    }
}

exports.getfamilyfiles = async (req, res) => {
    const { user_id } = req.auth;
    try {
        const sql = 'SELECT id, real_name, DATE_FORMAT(birthday, "%Y-%m-%d") as birthday, gender, id_card FROM familyfiles WHERE user_id = ?';
        const [results] = await pool.query(sql, [user_id]);
        
        if (results.length === 0) {
            return res.send({ code: 200, message: '暂无家庭成员信息', data:{results}});
        }
        return res.send({ code: 200, message: '获取成功', data: {results} });
    } catch (err) {
        console.error('Get family files error:', err);
        return res.status(500).send({ code: 500, message: '获取失败' });
    }
}

exports.delfamilyfiles = async (req,res) =>{
    const { user_id } = req.auth;
    const { deleteid } = req.body;
    const id = decryptedData(deleteid);
    try{
        const sql = 'SELECT id,real_name FROM familyfiles WHERE user_id = ? and id = ?';
        const [results] = await pool.query(sql, [user_id,id]);
        if(results.length === 0){
            return res.send({code:400,message:'该家庭成员不存在'})
        }
        const sql2 = 'DELETE FROM familyfiles WHERE user_id = ? and id = ?;' 
        await pool.query(sql2, [user_id,id]);
        return res.send({code:200,message:'删除成功'})
    }catch(err){
        console.error('Delete family files error:', err);
        return res.status(500).send({ code: 500, message: '删除失败' });
    }
}

exports.upfamilyfiles = async (req,res) =>{
    const {user_id}=req.auth;
    const {updateinfo} = req.body;
    const { id,real_name,gender,birthday} = decryptedData(updateinfo);
    try {
        if(!user_id || !id || !real_name || !gender || !birthday){
            return res.send({code:400,message:'请提供完整的更新信息'})
        }
        const sql = 'SELECT id,real_name FROM familyfiles WHERE user_id = ? and id = ?';
        const [results] = await pool.query(sql, [user_id,id]);
        if(results.length === 0){
            return res.send({code:400,message:'该家庭成员不存在'})
        }
        const sql2 = 'UPDATE familyfiles SET real_name = ?, gender = ?, birthday = ? WHERE user_id = ? and id = ?;'
        await pool.query(sql2, [real_name, gender, birthday, user_id, id]);
        return res.send({code:200,message:'更新成功'})
    }catch(err){
        console.error('Update family files error:', err);
        return res.status(500).send({ code: 500, message: '更新失败' });
    }
}

exports.updateuserinfo = async (req, res) => {
    const { user_id } = req.auth;
    const { username, mobile, birthday, gender, motto } = req.body;
    
    try {
        let sql = 'UPDATE users SET ';
        const params = [];
        const updates = [];

        if (username !== undefined) {
            updates.push('username = ?');
            params.push(username);
        }
        if (mobile !== undefined) {
            updates.push('mobile = ?');
            params.push(mobile);
        }
        if (birthday !== undefined) {
            updates.push('birthday = ?');
            params.push(birthday);
        }
        if (gender !== undefined) {
            updates.push('gender = ?');
            params.push(gender);
        }
        if (motto !== undefined) {
            updates.push('motto = ?');
            params.push(motto);
        }

        if (updates.length === 0) {
            return res.status(400).send({ code: 400, message: '请提供要更新的信息' });
        }

        sql += updates.join(', ') + ' WHERE user_id = ?';
        params.push(user_id);

        await pool.query(sql, params);
        return res.send({ code: 200, message: '更新成功' });
    } catch (err) {
        console.error('Update user info error:', err);
        return res.status(500).send({ code: 500, message: '更新失败' });
    }
}

exports.updatepassword = async (req, res) => {
    const { user_id } = req.auth;
    const { oldPassword, newPassword } = req.body;

    if (!oldPassword || !newPassword) {
        return res.status(400).send({ code: 400, message: '请提供完整信息' });
    }

    try {
        const [results] = await pool.query('SELECT password FROM users WHERE user_id = ?', [user_id]);
        if (results.length === 0) {
            return res.status(404).send({ code: 404, message: '用户不存在' });
        }

        const user = results[0];
        if (oldPassword !== user.password) {
            return res.status(400).send({ code: 400, message: '旧密码不正确' });
        }

        await pool.query('UPDATE users SET password = ? WHERE user_id = ?', [newPassword, user_id]);
        return res.send({ code: 200, message: '修改密码成功' });
    } catch (err) {
        console.error('Update password error:', err);
        return res.status(500).send({ code: 500, message: '修改密码失败' });
    }
}

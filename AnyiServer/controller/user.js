const crypto = require('crypto');
const bcrypt = require('bcryptjs');
const { sendMail, emailSignUp } = require('../utils/emailServer.js');
const pool = require('../config/database.js');
const { sign } = require('../utils/jwt');
//导入解密函数
const { decryptedData } = require('../utils/decryptedData')
const { encryptedData } = require('../utils/encryptedData')
const path = require('path');
const fs = require('fs');

const { userRouter,doctorRouter } = require('../utils/returnRoutes.js')

// 简单内存存储（仅开发用）: Map<email, { code, expiresAt, attempts, lastSentAt }>
const codes = new Map();
function generateCode() {
    const n = crypto.randomInt(0, 1000000);
    return String(n).padStart(6, '0');
}
exports.getcode = (req, res) => {
    // 接受到邮箱
    const { email } = req.body;
    if (!email) res.cc(400, "邮箱不能为空");

    // 简单的邮箱格式验证
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!emailRegex.test(email)) {
        return res.cc(400, "邮箱格式不正确");
    }

    // 检查是否在一分钟内重复请求
    const existingData = codes.get(email);
    const now = Date.now();

    if (existingData && existingData.lastSentAt) {
        const timeDiff = now - existingData.lastSentAt;
        if (timeDiff < 60 * 1000) { // 60秒内只能发一次
            const waitSeconds = Math.ceil((60 * 1000 - timeDiff) / 1000);
            return res.status(429).send(`请等待 ${waitSeconds} 秒后再试`);
        }
    }

    // 当邮箱不为空时，发送验证码
    const code = generateCode();
    codes.set(email, {
        email: email,
        code,
        expires: Date.now() + 5 * 60 * 1000,
        lastSentAt: now, // 记录本次发送时间
        attempts: 0, // 验证尝试次数
        maxAttempts: 3, // 最多尝试3次
        createdAt: now,
    });
    // 开发环境打印验证码以便调试（上线请移除）
    console.log(`Generated verification code for ${email}: ${code}`);
    // 将验证码传入邮件发送函数用于模板显示
    emailSignUp(email, code, res);
}

exports.register = async (req, res) => {
    const { account, email, password, code, salt } = req.body;
    if (!account || !email || !password || !code || !salt) {
        return res.status(400).send({ code: 400, message: '参数不完整' });
    }

    const entry = codes.get(email);
    if (!entry) {
        return res.status(400).send({ code: 400, message: '请先获取验证码' });
    }

    if (Date.now() > entry.expires) {
        codes.delete(email);
        return res.status(400).send({ code: 400, message: '验证码已过期' });
    }

    if (entry.attempts >= 3) {
        codes.delete(email);
        return res.status(400).send({ code: 400, message: '验证码尝试次数过多，请重新获取' });
    }

    if (entry.code !== String(code).trim()) {
        entry.attempts += 1;
        codes.set(email, entry);
        return res.status(400).send({ code: 400, message: '验证码错误' });
    }

    // 验证通过
    // 验证通过
    codes.delete(email);

    // 检查邮箱是否已注册
    const checkSql = 'SELECT * FROM users WHERE email = ?';
    try {
        const [results] = await pool.query(checkSql, [email]);

        if (results.length > 0) {
            return res.status(400).send({ code: 400, message: '该邮箱已注册' });
        }

        const user_id = crypto.randomUUID();

        const sql = 'INSERT INTO users (account, user_id, email, password, username, salt,avatar) VALUES (?, ?, ?, ?, ?, ?,?)'
        const defaultAvatar = 'defaultavatar.png';
        const defaultName = `用户${account}`
        await pool.query(sql, [account, user_id, email, password, defaultName, salt,defaultAvatar]);
        return res.send({ code: 200, message: '注册成功' });
    } catch (err) {
        console.error('Registration error:', err);
        return res.status(500).send({ code: 500, message: '注册失败' });
    }
}

exports.getsalt = async (req, res) => {
    const { account } = req.body;

    const sql = 'SELECT salt FROM users WHERE account = ?';
    try {
        const [results] = await pool.query(sql, [account]);
        if (results.length === 0) {
            return res.status(400).send({ code: 400, message: '账号不存在' });
        }
        const salt = results[0].salt;
        return res.send({ code: 200, message: '获取成功', data: { salt } });
    } catch (err) {
        console.error('Get salt error:', err);
        return res.status(500).send({ code: 500, message: '获取失败' });
    }
}

exports.login = async (req, res) => {
    const { account, password } = req.body;
    console.log(account, password)
    // 判断是否有完整的参数
    if (!account || !password) {
        return res.status(400).send({ code: 400, message: '请填写账号和密码' });
    }

    // 检查账号是否存在
    const checkSql = 'SELECT * FROM users WHERE account = ?';
    try {
        const [results] = await pool.query(checkSql, [account]);

        if (results.length === 0) {
            return res.status(400).send({ code: 400, message: '账号不存在' });
        }

        const user = results[0];
        
        user.avatar = `http://${process.env.DB_HOST}:${process.env.PORT}/uploads/${user.avatar}` 
        // 按角色生成动态路由
        // role 为 0 用 userRouter()，其他角色暂时也返回同样的路由
        const routes = user.role === 0 || user.role === '0' ? userRouter() : doctorRouter();

        // 验证密码
        const isPasswordValid = password === user.password;
        if (!isPasswordValid) {
            return res.status(400).send({ code: 400, message: '密码错误' });
        }

        const token = sign({ user_id: user.user_id, account: user.account, email: user.email });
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
                role: String(user.role), // 强制转为字符串
                routes
            }
        });
    } catch (err) {
        console.error('Login error:', err);
        return res.status(500).send({ code: 500, message: '登录失败' });
    }
}


exports.getuserinfo = async (req, res) => {
    const { user_id } = req.auth;
    console.log(user_id)
    // 根据获取的唯一id 去数据库拿相应的数据
    try {
        const sql = 'SELECT account,username,email,avatar,user_id,birthday,real_name,mobile,gender,motto,role FROM users WHERE user_id = ?';
        const [results] = await pool.query(sql, [user_id]);
        if (results.length === 0) {
            return res.status(400).send({ code: 400, message: '用户不存在' });
        }
        const userinfo = results[0];

        // --- 统计数据 ---
        // 1. 关注数 (当前用户关注了多少人)
        const [followResult] = await pool.query('SELECT COUNT(*) as count FROM user_follow WHERE follower_id = ?', [user_id]);
        userinfo.follow_count = followResult[0].count;

        // 2. 粉丝数 (多少人关注了当前用户)
        const [fansResult] = await pool.query('SELECT COUNT(*) as count FROM user_follow WHERE followed_id = ?', [user_id]);
        userinfo.fans_count = fansResult[0].count;

        // 3. 喜欢数 (当前用户点赞了多少文章)
        const [likeResult] = await pool.query('SELECT COUNT(*) as count FROM article_like WHERE user_id = ?', [user_id]);
        userinfo.like_count = likeResult[0].count;

        userinfo.role = String(userinfo.role); // 强制转为字符串
        userinfo.avatar = `http://${process.env.DB_HOST}:${process.env.PORT}/uploads/${userinfo.avatar}` 
        
        // 动态添加路由信息，确保刷新页面后前端能拿到路由
        userinfo.routes = userinfo.role === '0' ? userRouter() : doctorRouter();
        
        return res.send({ code: 200, message: '获取成功', data: userinfo });
    } catch (err) {
        console.log(err)
        return res.status(500).send({ code: 500, message: '获取用户信息失败' });
    }
}

exports.upavatar = async (req, res) => {
    const { user_id } = req.auth;
    console.log(req.file);
    // 检查是否有文件上传
    if (!req.file) {
        return res.cc(400, "没有上传文件");
    }
    // 将文件重新命名加上后缀
    if (req.file) {
        const ext = path.extname(req.file.originalname);
        const newPath = req.file.path + ext;
        fs.renameSync(req.file.path, newPath);
        const filename = path.basename(newPath);
        console.log("重命名后的文件名：", filename);

        try {
            const sql = "UPDATE users SET avatar = ? WHERE user_id = ?";
            await pool.query(sql, [filename, user_id]);
            const avatar = `${process.env.DB_HOST}:${process.env.PORT}/uploads/${filename}`;
            return res.send({ code: 200, message: '更新成功', data: { avatar } });
        } catch (err) {
            console.log(err)
        }
    }
}




exports.addfamilyfiles = async(req,res) =>{
    //1.从token获取id
    const { user_id } =req.auth;
    const { familyUserInfo } = req.body;
    // console.log(decryptedData(familyUserInfo)) // 解密后的信息
    const { real_name,birthday,gender,id_card } = decryptedData(familyUserInfo);

    const id_card_encryp = encryptedData(id_card);
    if(!real_name | !birthday | !gender | !id_card) {
        return res.send({code:401,message:'请填写完整身份信息'});
    }
    try {
        // 2.在插入之前要查看数据库已经是否有同样的名字了，身份证重复也不行
        // 注意：数据库中存储的是加密后的身份证，所以查询时也要用加密后的值
        const sql = 'SELECT * FROM familyfiles WHERE (real_name = ? AND user_id = ?) OR id_card = ?';
        const [results] = await pool.query(sql, [real_name, user_id, id_card_encryp]);
        if (results.length > 0) {
            return res.send({ code: 400, message: '当前家庭档案成员已存在' ,data:{results}});
        }
        // 3.没有则插入数据库
        const sql2 = 'INSERT INTO familyfiles (user_id,real_name,birthday,gender,id_card, id_card_encryp) VALUES (?, ?, ?, ?, ?, ?)';
        await pool.query(sql2, [user_id,real_name,birthday,gender,id_card_encryp,id_card_encryp]);
        return res.send({ code: 200, message: '添加成功' });
    } catch (err) {
        console.log(err)
    }
}



exports.getfamilyfiles = async (req, res) => {
    const { user_id } = req.auth;
    try {
        // 使用 DATE_FORMAT 将日期格式化为字符串，避免时区问题
        const sql = 'SELECT id, real_name, DATE_FORMAT(birthday, "%Y-%m-%d") as birthday, gender, id_card FROM familyfiles WHERE user_id = ?';
        const [results] = await pool.query(sql, [user_id]);
        // 返回完了要对加密的字段进行解密
        
        if (results.length === 0) {
            return res.send({ code: 200, message: '当前用户家庭档案信息为空' ,data:{results}});
        }
        return res.send({ code: 200, message: '获取成功', data: {results} });
    } catch (err) {
        console.log(err)
    }
}



exports.delfamilyfiles = async (req,res) =>{
    // 1.先从token拿到用户的id
    const { user_id } = req.auth;
    // 2.获取要删除的对应的家庭档案成员
    const { deleteid } = req.body;
    console.log(deleteid)
    // 3.将用户要删除的档案id加密
    const id = decryptedData(deleteid);
    console.log(id)
    try{
        // 先查看用户要删除的id是否存在
        const sql = 'SELECT id,real_name FROM familyfiles WHERE user_id = ? and id = ?';
        const [results] = await pool.query(sql, [user_id,id]);
        if(results.length === 0){
            return res.send({code:200,message:'删除的用户不存在'})
        }
        // 存在则删除
        const sql2 = 'DELETE FROM familyfiles WHERE user_id = ? and id = ?;' 
        await pool.query(sql2, [user_id,id]);
        return res.send({code:200,message:'删除成功'})
    }catch(err){
        console.log(err)
    }
}

exports.upfamilyfiles = async (req,res) =>{
    // 1.先从token拿到用户的id
    const {user_id}=req.auth;
    // 2.获取要更改的信息
    const {updateinfo} = req.body;
    // 3.解密获取要修改的值
    const { id,real_name,gender,birthday} = decryptedData(updateinfo);
    console.log(decryptedData(updateinfo))
    try {
        if(!user_id || !id || !real_name || !gender || !birthday){
            return res.send({code:400,message:'请填写完整信息'})
        }
        // 判断用户要修改的家庭档案成员是否存在
        const sql = 'SELECT id,real_name FROM familyfiles WHERE user_id = ? and id = ?';
        const [results] = await pool.query(sql, [user_id,id]);
        if(results.length === 0){
            return res.send({code:200,message:'修改的用户不存在'})
        }
        // 存在则修改
        const sql2 = 'UPDATE familyfiles SET real_name = ?, gender = ?, birthday = ? WHERE user_id = ? and id = ?;'
        await pool.query(sql2, [real_name, gender, birthday, user_id, id]);
        return res.send({code:200,message:'修改成功'})
    }catch{

    }
}

exports.updateuserinfo = async (req, res) => {
    const { user_id } = req.auth;
    const { username } = req.body;
    
    if (!username) {
        return res.send({ code: 400, message: '用户名不能为空' });
    }

    try {
        const sql = 'UPDATE users SET username = ? WHERE user_id = ?';
        await pool.query(sql, [username, user_id]);
        return res.send({ code: 200, message: '更新成功' });
    } catch (err) {
        console.error('Update user info error:', err);
        return res.status(500).send({ code: 500, message: '更新失败' });
    }
}
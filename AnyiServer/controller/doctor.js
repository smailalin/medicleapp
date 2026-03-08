const pool = require('../config/database');
const {joinImgPath,joinImgPaths} = require('../utils/imgjoin.js');


exports.getrecommenddoctor = async (req, res) => {
    try {
        // 获取当前用户ID（通过 optionalAuth 中间件解析 token）
        const currentUserId = req.auth?.user_id;
        
        // 获取推荐医生列表：role = 1 (医生)，按照粉丝数排序
        // 使用 IFNULL 处理 fens 为空的情况，确保排序准确
        const sql = `SELECT 
                        id,
                        user_id,
                        username,
                        avatar,
                        role,
                        title,
                        hospital_name,
                        IFNULL(fens, 0) as fens 
                     FROM users 
                     WHERE role = 1
                     ORDER BY fens DESC
                     LIMIT 10`;
        
        const [rows] = await pool.query(sql);
        
        // 处理图片路径并初始化状态
        rows.forEach(item => {
            item.avatar = joinImgPath(item.avatar);
            item.isFollowing = false; // 默认不关注
        });

        // 如果用户已登录，查询该用户关注的医生
        if (currentUserId) {
            const followSql = 'SELECT followed_id FROM user_follow WHERE follower_id = ?';
            const [followedRows] = await pool.query(followSql, [currentUserId]);
            
            // 将关注列表转为 Set 方便 O(1) 查找
            const followedSet = new Set(followedRows.map(f => f.followed_id));
            
            rows.forEach(item => {
                // 这里的 item.user_id 是 UUID 字符串
                if (followedSet.has(item.user_id)) {
                    item.isFollowing = true;
                }
            });
        }
        
        res.send({ code: 200, message: '获取推荐用户列表成功', data: rows });
    } catch (error) {
        console.error('获取推荐列表失败:', error);
        res.send({ code: 500, message: '服务器内部错误' });
    }
}

exports.followdoctor = async(req,res)=>{
    const { user_id } = req.auth; // 当前登录用户 UUID
    const { doctor_id } = req.body; // 目标医生 UUID
    
    if (user_id === doctor_id) {
        return res.send({ code: 400, message: '不能关注自己' });
    }

    try{
        // 1. 检查是否已关注
        const checkSql = 'SELECT id FROM user_follow WHERE follower_id = ? AND followed_id = ?';
        const [existingFollow] = await pool.query(checkSql, [user_id, doctor_id]);
        
        if (existingFollow.length > 0) {
            // 已关注 -> 取消关注
            await pool.query('DELETE FROM user_follow WHERE follower_id = ? AND followed_id = ?', [user_id, doctor_id]);
            // 更新粉丝数 (使用 IFNULL 兼容 NULL 数据)
            await pool.query('UPDATE users SET fens = IFNULL(fens, 1) - 1 WHERE user_id = ?', [doctor_id]);
            
            res.send({
                code: 200,
                message: '已取消关注',
                data: { isFollowing: false }
            });
        } else {
            // 未关注 -> 添加关注
            await pool.query('INSERT INTO user_follow (follower_id, followed_id, created_at) VALUES (?, ?, NOW())', [user_id, doctor_id]);
            // 更新粉丝数
            await pool.query('UPDATE users SET fens = IFNULL(fens, 0) + 1 WHERE user_id = ?', [doctor_id]);
            
            res.send({
                code: 200,
                message: '关注成功',
                data: { isFollowing: true }
            });
        }
    } catch(err) {
        console.error('操作关注失败:', err);
        res.send({ code: 500, message: '操作失败' });
    }
}

exports.getfollowdoctors = async (req, res) => {
    const { user_id } = req.auth;
    try {
        // Query to get followed doctors' details by joining user_follow and users tables
        const sql = `
            SELECT u.user_id, u.username, u.avatar 
            FROM user_follow uf 
            JOIN users u ON uf.followed_id = u.user_id 
            WHERE uf.follower_id = ?
        `;
        
        const [rows] = await pool.query(sql, [user_id]);

        // Process avatar paths
        rows.forEach(item => {
            item.avatar = joinImgPath(item.avatar);
        });

        res.send({
            code: 200,
            message: '获取关注医生列表成功',
            data: rows
        });

    } catch (err) {
        console.log(err);
        res.send({
            code: 500,
            message: '获取关注医生列表失败',
            error: err.message
        });
    }
}


exports.getfollowdoctorarticle = async (req, res) => {
    const { user_id } = req.auth;
    const current = parseInt(req.query.current) || 1; // 当前页码，默认为1
    const pageSize = parseInt(req.query.pageSize) || 10; // 每页显示数量，默认为10
    const offset = (current - 1) * pageSize; // 计算偏移量

    try {
        // 1. 联表查询：articles + user_follow + users
        // 查询不仅仅是文章信息，还包括作者的用户信息（如头像、用户名）
        const articleSql = `
            SELECT a.*, u.username, u.avatar, u.user_id as author_user_id
            FROM articles a
            JOIN user_follow uf ON a.user_id = uf.followed_id
            JOIN users u ON a.user_id = u.user_id
            WHERE uf.follower_id = ?
            ORDER BY a.created_at DESC
            LIMIT ? OFFSET ?
        `;
        
        const [articles] = await pool.query(articleSql, [user_id, pageSize, offset]);

        // 2. 遍历每一篇文章，查询其对应的图片，并未头像拼接路径
        const list = await Promise.all(articles.map(async (item) => {
            // 处理头像路径
            item.avatar = joinImgPath(item.avatar);
            
            // 查询该文章的图片
            const imgSql = 'SELECT url FROM articles_image WHERE article_id = ?';
            const [images] = await pool.query(imgSql, [item.id]);
            
            // 处理图片路径，将数组中的对象转为 URL 字符串数组
            item.images = images.map(img => joinImgPath(img.url));
            
            return item;
        }));

        res.send({
            code: 200,
            message: '获取关注医生文章成功',
            data: list
        });

    } catch (err) {
        console.log(err);
        res.send({
            code: 500,
            message: '获取关注医生文章失败',
            error: err.message
        });
    }
}

// 获取医生详情（包含基本信息和发表的文章）
exports.getdoctordetail = async (req, res) => {
    const { id } = req.params; // 医生的 user_id
    try {
        // 1. 查询医生基本信息
        const doctorSql = `
            SELECT 
                user_id, username, avatar, role, birthday, real_name, 
                gender, fens, motto, title, hospital_name 
            FROM users 
            WHERE user_id = ? AND role = 1
        `;
        const [doctorRows] = await pool.query(doctorSql, [id]);

        if (doctorRows.length === 0) {
            return res.send({ code: 404, message: '该医生不存在' });
        }

        const doctorInfo = doctorRows[0];
        doctorInfo.avatar = joinImgPath(doctorInfo.avatar);

        // 2. 查询医生发表的文章
        const articleSql = `
            SELECT * FROM articles 
            WHERE user_id = ? 
            ORDER BY created_at DESC
        `;
        const [articles] = await pool.query(articleSql, [id]);

        // 3. 为文章查询对应的图片
        const articleList = await Promise.all(articles.map(async (article) => {
            const imgSql = 'SELECT url FROM articles_image WHERE article_id = ?';
            const [images] = await pool.query(imgSql, [article.id]);
            // 处理文章图片路径
            article.images = images.map(img => joinImgPath(img.url));
            return article;
        }));

        res.send({
            code: 200,
            message: '获取医生详情成功',
            data: {
                ...doctorInfo,
                articles: articleList
            }
        });

    } catch (err) {
        console.error('获取医生详情接口报错:', err);
        res.send({ code: 500, message: '服务器内部错误' });
    }
}
const pool = require('../config/database.js');
const {joinImgPath,joinImgPaths} = require('../utils/imgjoin.js');
const jwt = require('jsonwebtoken');

exports.addarticle = async (req, res) => {
    const { user_id } = req.auth;
    if (!user_id) {
        return res.send({
            code: 401,
            message: '请先登录'
        });
    }
    const { title, keyword, content, type_id } = req.body;
    const files = req.files; // 获取上传的文件数组

    const connection = await pool.getConnection();
    try {
        await connection.beginTransaction();

        // 1. 插入文章基本信息
        const articleSql = 'INSERT INTO articles (user_id, title, content, keyword, type_id) VALUES (?, ?, ?, ?, ?)';
        const [articleResult] = await connection.query(articleSql, [user_id, title, content, keyword, type_id || null]);
        const articleId = articleResult.insertId;

        // 2. 如果有图片，批量插入图片表
        if (files && files.length > 0) {
            const imageSql = 'INSERT INTO articles_image (article_id, url) VALUES ?';
            const values = files.map(file => [articleId, file.filename]);
            await connection.query(imageSql, [values]);
        }

        await connection.commit();
        res.send({
            code: 200,
            message: '发表文章成功',
            data: { id: articleId }
        });
    } catch (err) {
        await connection.rollback();
        console.error('发表文章失败:', err);
        res.send({
            code: 500,
            message: '发表文章失败'
        });
    } finally {
        connection.release();
    }
}

exports.addview = async (req,res) =>{
    const { id } = req.query;
    const sql = 'UPDATE articles SET view_count = view_count + 1 WHERE id = ?';
    try {
        await pool.query(sql,[id])
        res.send({
            code:200,
            message:'增加浏览量成功'
        })
    }catch(err) {
        console.log(err)
        res.send({
            code:200,
            message:'增加浏览量失败'
        })
    }
  
}

exports.getarticles = async (req, res) => {
    //分页获取文章
    const { page, pageSize } = req.query;
    let current_user_id = null;

    // 手动验证 Token 获取用户 ID（如果存在）
    if(req.headers.authorization) {
        try {
            const token = req.headers.authorization.split(' ')[1];
            if(token){
               const decoded = jwt.verify(token, process.env.JWT_SECRET);
               current_user_id = decoded.user_id;
            }
        } catch (error) {
            console.log("Token verification failed (optional auth):", error.message);
        }
    }

    try {
        // 1. 查询总记录数
        const countSql = 'SELECT COUNT(*) as total FROM articles';
        const [countRows] = await pool.query(countSql);
        const total = countRows[0].total;

        const size = parseInt(pageSize) || 10;
        const offset = (parseInt(page) - 1) * size;
        
        // 2. 查询分页数据
        const sql = `
            SELECT 
                a.id,
                a.title,
                a.*, 
                a.user_id as author_user_id,
                u.username, 
                u.avatar,
                GROUP_CONCAT(ai.url SEPARATOR '|||') as image_urls,
                CASE 
                    WHEN ? IS NOT NULL AND EXISTS (
                        SELECT 1 FROM user_follow uf 
                        WHERE uf.follower_id = ? AND uf.followed_id = a.user_id
                    ) THEN 1 
                    ELSE 0 
                END as is_followed
            FROM articles a
            LEFT JOIN users u ON a.user_id = u.user_id
            LEFT JOIN articles_image ai ON a.id = ai.article_id
            GROUP BY a.id
            ORDER BY a.created_at DESC
            LIMIT ? OFFSET ?
        `;
        
        const [rows] = await pool.query(sql, [current_user_id, current_user_id, size, offset]);

        // 处理图片链接和头像
        rows.forEach(row => {
            if (row.image_urls) {
                // 使用自定义分隔符拆分图片URL
                const urls = row.image_urls.split('|||').filter(url => url);
                row.image_urls = urls.map(url => joinImgPath(url.trim()));
            } else {
                row.image_urls = [];
            }
            if (row.avatar) {
                row.avatar = joinImgPath(row.avatar);
            }
            // 确保 is_followed 是布尔值
            row.is_followed = Boolean(row.is_followed);
        });

        res.send({ code: 200, message: '获取文章列表成功', data: { total, list: rows } });
    } catch (err) {
        console.error(err);
        return res.send({ code: 500, message: '获取文章列表失败' });
    }

}

exports.getarticleDetail = async (req,res) =>{
    const { id } = req.query;
    let current_user_id = null;

    // 手动验证 Token 获取用户 ID（如果存在）
    if(req.headers.authorization) {
        try {
            const token = req.headers.authorization.split(' ')[1];
            if(token){
               const decoded = jwt.verify(token, process.env.JWT_SECRET);
               current_user_id = decoded.user_id;
            }
        } catch (error) {
            console.log("Token verification failed (optional auth):", error.message);
            // Token 无效时不阻断，视为未登录用户
        }
    }

    try {
        // 使用 CASE WHEN 判断当前用户是否点赞
        // 如果 current_user_id 为 null，is_liked 直接为 0 (false)
        const sql = ` SELECT 
                a.id,
                a.title,
                a.content,
                a.keyword,
                a.type_id,
                a.view_count,
                a.like_count,
                a.commont_count,
                DATE_FORMAT(a.created_at, '%Y-%m-%d %H:%i:%s') as created_at,
                u.username,
                u.avatar,
                GROUP_CONCAT(ai.url ORDER BY ai.id DESC SEPARATOR '|||') as image_urls,
                CASE 
                    WHEN ? IS NOT NULL AND EXISTS (
                        SELECT 1 FROM user_follow uf 
                        WHERE uf.follower_id = ? AND uf.followed_id = a.user_id
                    ) THEN 1 
                    ELSE 0 
                END as is_followed,
                CASE 
                    WHEN ? IS NOT NULL AND EXISTS (
                        SELECT 1 FROM article_like al 
                        WHERE al.article_id = a.id AND al.user_id = ?
                    ) THEN 1 
                    ELSE 0 
                END as is_liked
            FROM articles a
            LEFT JOIN articles_image ai ON ai.article_id = a.id
            LEFT JOIN users u ON a.user_id = u.user_id
            WHERE a.id = ?`;
        
        const [rows] = await pool.query(sql, [current_user_id, current_user_id, current_user_id, current_user_id, id]);
        
        // 处理图片URLs
        if (rows[0].image_urls) {
            const urls = rows[0].image_urls.split('|||').filter(url => url);
            rows[0].image_urls = urls.map(url => joinImgPath(url.trim()));
        } else {
            rows[0].image_urls = [];
        }
        rows[0].avatar = joinImgPath(rows[0].avatar);
        
        // 确保是布尔值
        rows[0].is_liked = Boolean(rows[0].is_liked);
        rows[0].is_followed = Boolean(rows[0].is_followed);

        res.send({ code: 200, message: '获取文章详情成功', data: rows[0] });
    }catch(err) {
        console.log(err)
        res.send({ code: 500, message: '获取文章详情失败' });
    }
}

exports.getarticleComment = async (req,res) =>{
    const { id,comment,commentSize } = req.query
    try {
        // 1. 查询总记录数
        // 1. 查询总记录数
        const countSql = 'SELECT COUNT(*) as total FROM articles_comment WHERE article_id = ?';
        const [countRows] = await pool.query(countSql, [id]);
        const total = countRows[0].total;

        const sql = `SELECT 
        c.id,
        c.content,
        DATE_FORMAT(c.created_at, '%Y-%m-%d %H:%i:%s') as created_at,
        u.username,
        u.avatar
        FROM articles_comment c
        LEFT JOIN users u ON c.user_id = u.user_id
        WHERE c.article_id = ?
        GROUP BY c.id 
        LIMIT ? OFFSET ?
        `

        const size = parseInt(commentSize) || 10;
        const offset = (parseInt(comment) - 1) * size;
        const [rows] = await pool.query(sql,[id,size,offset])
        // 处理头像路径
        rows.forEach((item) => {
            item.avatar = joinImgPath(item.avatar)
        })
        res.send({code:200,message:'获取文章评论成功',data:{list:rows,total}})
    }catch(err) {
        console.log(err)
        res.send({code:500,message:'获取文章评论失败'});
    }
}

exports.addarticleComment = async (req,res) =>{
    const { user_id } = req.auth;
    const { article_id, content } = req.body;
    try {
        const sql = 'INSERT INTO articles_comment (user_id, article_id, content) VALUES (?, ?, ?)';
        await pool.query(sql, [user_id, article_id, content]);
        res.send({ code: 200, message: '添加评论成功' });
    }catch(err) {
        console.log(err)
        res.send({ code: 500, message: '添加评论失败' });
    }
}

exports.articlelike = async (req,res) =>{
    const { user_id } = req.auth;
    const { article_id } = req.body;
    try {
        //1.收藏前先看数据库有没有这条数据，如果有就是取消收藏，将这条数据删除
        const getlike = 'select user_id,article_id from article_like where user_id = ? and article_id = ?'
        const [row] = await pool.query(getlike,[user_id,article_id]);
        
        if(row.length > 0) {
            //有这条数据，删除了返回
            const sql = 'delete from article_like where user_id = ? and article_id = ?'
            await pool.query(sql,[user_id,article_id])
            
            // 减少点赞数
            const updateCount = 'UPDATE articles SET like_count = like_count - 1 WHERE id = ?';
            await pool.query(updateCount, [article_id]);

            return res.send({code:200, message: '取消喜欢'}) 
        }

        const sql = 'insert into article_like (user_id,article_id) value (?,?)'
        await pool.query(sql,[user_id,article_id])
        
        // 增加点赞数
        const updateCount = 'UPDATE articles SET like_count = like_count + 1 WHERE id = ?';
        await pool.query(updateCount, [article_id]);

        res.send({code:200,message:'添加喜欢成功'})
    }catch(err) {
        console.log(err);
        res.send({code:500,message:'添加喜欢失败'})
    }
}


exports.getarticlelike = async (req,res) => {
    const { user_id } = req.auth;
    try {
        const sql = `
            SELECT 
                a.id,
                a.title,
                a.content,
                a.keyword,
                a.type_id,
                a.view_count,
                a.like_count,
                a.commont_count,
                DATE_FORMAT(a.created_at, '%Y-%m-%d %H:%i:%s') as created_at,
                u.username,
                u.avatar,
                GROUP_CONCAT(ai.url SEPARATOR '|||') as image_urls
            FROM article_like al
            JOIN articles a ON al.article_id = a.id
            LEFT JOIN users u ON a.user_id = u.user_id
            LEFT JOIN articles_image ai ON ai.article_id = a.id
            WHERE al.user_id = ?
            GROUP BY a.id 
        `;
        
        const [rows] = await pool.query(sql, [user_id]);

        // 处理图片链接和头像
        rows.forEach(row => {
            if (row.image_urls) {
                // 使用自定义分隔符拆分图片URL
                const urls = row.image_urls.split('|||').filter(url => url);
                row.image_urls = urls.map(url => joinImgPath(url.trim()));
            } else {
                row.image_urls = [];
            }
            if (row.avatar) {
                row.avatar = joinImgPath(row.avatar);
            }
        });

        res.send({ code: 200, message: '获取喜欢列表成功', data: rows });
    } catch (err) {
        console.error(err);
        res.send({ code: 500, message: '获取喜欢列表失败' });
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
            SELECT a.*, u.username, u.avatar 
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
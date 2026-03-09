const express = require('express');
const router = express.Router();
const upload = require('../middleware/multer').upload;
const { authMiddleware, optionalAuth } = require('../middleware/auth');

const articleController = require('../controller/article');
// 新增文章
router.post('/addarticle', authMiddleware, upload.array('images', 9), articleController.addarticle);

// 获取文章列表
router.get('/getarticles', optionalAuth, articleController.getarticles);

// 获取文章分类列表
router.get('/getcategories', articleController.getcategories);

// 按分类查询文章
router.get('/getarticlesByCategory', optionalAuth, articleController.getarticlesByCategory);

// 文章全局搜索
router.get('/searcharticles', optionalAuth, articleController.searcharticles);

// 增加文章的浏览量
router.get('/addview', articleController.addview);

// 获取详细文章信息
router.get('/getarticleDetail', articleController.getarticleDetail);

// 获取评论列表
router.get('/getarticleComment', articleController.getarticleComment);

// 文章评论
router.post('/addarticleComment', authMiddleware, articleController.addarticleComment);

// 将文章添加到喜欢
router.post('/articlelike', authMiddleware, articleController.articlelike);

// 获取我的喜欢
router.get('/getarticlelike', authMiddleware, articleController.getarticlelike);

// 获取关注医生的文章
router.get('/getfollowdoctorarticle', authMiddleware, articleController.getfollowdoctorarticle);

module.exports = router;

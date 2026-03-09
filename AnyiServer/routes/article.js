const express = require('express');
const router = express.Router();
const upload = require('../middleware/multer').upload;
const { authMiddleware, optionalAuth } = require('../middleware/auth');

const articleController = require('../controller/article');

router.post('/addarticle', authMiddleware, upload.array('images', 9), articleController.addarticle);
router.get('/getarticles', optionalAuth, articleController.getarticles);
router.get('/getcategories', articleController.getcategories);
router.get('/getarticlesByCategory', optionalAuth, articleController.getarticlesByCategory);
router.get('/searcharticles', optionalAuth, articleController.searcharticles);
router.get('/addview', articleController.addview);
router.get('/getarticleDetail', articleController.getarticleDetail);
router.get('/getarticleComment', articleController.getarticleComment);
router.post('/addarticleComment', authMiddleware, articleController.addarticleComment);
router.post('/articlelike', authMiddleware, articleController.articlelike);
router.get('/getarticlelike', authMiddleware, articleController.getarticlelike);
router.post('/articlecollect', authMiddleware, articleController.articlecollect);
router.get('/getarticlecollect', authMiddleware, articleController.getarticlecollect);
router.get('/getfollowdoctorarticle', authMiddleware, articleController.getfollowdoctorarticle);

module.exports = router;

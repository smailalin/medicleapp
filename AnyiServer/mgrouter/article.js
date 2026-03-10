const express = require('express');
const router = express.Router();
const adminArticleController = require('../controller/adminArticle');

router.get('/summary', adminArticleController.getSummary);
router.get('/list', adminArticleController.getList);
router.patch('/visibility', adminArticleController.updateVisibility);

module.exports = router;

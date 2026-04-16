const express = require('express');
const router = express.Router();
const { optionalAuth } = require('../middleware/auth');
const homeController = require('../controller/home');

router.get('/homeData/articles/page', optionalAuth, homeController.getHomeArticles);

module.exports = router;

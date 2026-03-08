const express = require('express');
const router = express.Router();
const departmentController = require('../controller/department')

// 获取全部科室
router.get('/getdepartment',departmentController.getDepartment)

// 获取子科室
router.get('/getsubdepartment',departmentController.getsubdepartment)

module.exports = router;
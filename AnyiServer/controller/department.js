const pool = require('../config/database');


exports.getDepartment = async(req,res) =>{
    try {
        const sql = 'SELECT id,name,description FROM departments';
        const [rows] = await pool.query(sql);
        res.send({code:200,message:'获取科室成功',data:rows})
    }catch(err) {
        console.log(err);
        res.send({code:500,message:'获取科室失败'})
    }
}


exports.getsubdepartment = async(req,res)=>{
    try {
        const sql = 'SELECT id,department_id,name,description FROM sub_departments';
        const [rows] = await pool.query(sql);
        res.send({code:200,message:'获取子科室成功',data:rows})
    }catch(err) {
        console.log(err);
        res.send({code:500,message:'获取子科室失败'})
    }
}
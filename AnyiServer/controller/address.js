const pool = require('../config/database.js');
const { encryptedData } = require('../utils/encryptedData.js')
const {decryptedData} = require('../utils/decryptedData.js')
exports.getaddress = async (req,res) =>{
    const { user_id } = req.auth;

    try {
        const sql = `SELECT id,
        receiver_name,
        phone,
        province,
        city,
        district,
        street_address,
        is_default FROM user_address WHERE user_id = ?`;
        const [rows] = await pool.query(sql,[user_id]);
        // 对查找的数据进行加密发送给前端
        const address = encryptedData(rows)
        res.send({code:200,message:'获取用户地址成功',data:address})
    }catch(err) {
        console.log(err);
        res.send({code:500,message:'获取用户地址失败'});
    }
}

exports.addaddress = async (req,res)=>{
    const { user_id } = req.auth;
    const { encrypeaddress } = req.body;
    // 添加数据验证
    if (!encrypeaddress) {
        return res.send({ code: 400, message: '加密地址数据不能为空' });
    }
    console.log(decryptedData(encrypeaddress));
    let { receiver_name,phone,province,city,district,street_address,is_default} = decryptedData(encrypeaddress);
    is_default = is_default == '1' ? true :false;
    try {
        if(is_default) {
            const sql = 'UPDATE user_address SET is_default = 0 WHERE user_id = ?'
            await pool.query(sql,[user_id])
        }

        // 如果这是用户的第一个地址，自动设为默认
        const checkSql = 'SELECT COUNT(*) as count FROM user_address WHERE user_id = ?';
        const [checkResult] = await pool.query(checkSql, [user_id]);
        
        if (checkResult[0].count === 0) {
            is_default = true;
        }

        const sql = `INSERT INTO user_address (user_id,receiver_name,phone,province,city,district,street_address,is_default) VALUES (?,?,?,?,?,?,?,?)`;
        const [rows] = await pool.query(sql,[user_id,receiver_name,phone,province,city,district,street_address,is_default]);
        res.send({code:200,message:'添加用户地址成功',data:rows})
    }catch(err) {
        console.log(err);
        res.send({code:500,message:'添加用户地址失败'});
    }
}

exports.updateaddress = async (req,res)=>{
    const { user_id } = req.auth;
    // 1.接受加密数据
    const { encrypeaddress } = req.body;
    // 2.解密加密的数据
    let { id,receiver_name,phone,province,city,district,street_address,is_default} = decryptedData(encrypeaddress);
    is_default = is_default == '1' ? true :false;
    try {
        // 3.将解密的数据进行更改替换到数据库
        const sql = `UPDATE user_address SET receiver_name = ?,phone = ?,province = ?,city = ?,district = ?,street_address = ?,is_default = ? WHERE id = ? and user_id = ?`;
        const [rows] = await pool.query(sql,[receiver_name,phone,province,city,district,street_address,is_default,id,user_id]);
        res.send({code:200,message:'更新用户地址成功',data:rows})
    }catch(err) {
        console.log(err)
    }
}

exports.deleteaddress = async(req,res)=>{
    const {user_id} = req.auth;
    const {id} = req.body;
    try{
        // 根据用户id和id删除地址
        const sql = 'DELETE FROM user_address WHERE user_id = ? and id = ?';
        await pool.query(sql,[user_id,id])
        res.send({code:200,message:'删除用户地址成功'})
    }catch(err) {
        console.log(err);
        res.send({code:500,message:'删除用户地址失败'})

    }
}
const pool = require('../config/database');
const OrderGenerator = require('../utils/orderGenerator');
const formatDateTime = require('../utils/formatTime');
exports.generateOrder = (req,res) =>{
    // 生成订单
    const orderNo = OrderGenerator();
    // 当前时间
    const createTime = formatDateTime(new Date());
    res.send({code:200,msg:'订单生成成功',data:{orderNo,createTime}})
}


exports.confirmOrder = async (req, res) => {
  const { user_id } = req.auth
  const { currentAddress, totalPrice, selectedMedicines, orderNo } = req.body

  const { city, district, phone, province, receiver_name, street_address } = currentAddress || {}

  const connection = await pool.getConnection()

  try {
    await connection.beginTransaction()

    const insertOrderSql =
      'INSERT INTO drugorder (order_no,user_id,total_price,city,district,phone,province,receiver_name,street_address,status) VALUES (?,?,?,?,?,?,?,?,?,?)'

    await connection.query(insertOrderSql, [
      orderNo,
      user_id,
      totalPrice,
      city,
      district,
      phone,
      province,
      receiver_name,
      street_address,
      '0',
    ])

    const insertItemSql =
      'INSERT INTO drugOrder_info (order_no,drug_code,num,unit_price,specification,manufacturer,image_url,comment,description) VALUES (?,?,?,?,?,?,?,?,?)'

    for (const item of selectedMedicines || []) {
      await connection.query(insertItemSql, [
        orderNo,
        item.id,
        item.quantity,
        item.price,
        item.specs || '',
        item.manufacturer || '',
        item.image_url || item.imageUrl || '',
        item.comment || '',
        item.description || '',
      ])
    }

    await connection.commit()

    res.send({ code: 200, msg: '订单创建成功', data: { orderNo } })
  } catch (err) {
    await connection.rollback()
    console.log(err)
    res.send({ code: 500, msg: '订单创建失败' })
  } finally {
    connection.release()
  }
}
const pool = require('../config/database');
const OrderGenerator = require('../utils/orderGenerator');
const formatDateTime = require('../utils/formatTime');

exports.generateOrder = (req,res) =>{
    const orderNo = OrderGenerator();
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

exports.getOrderList = async (req, res) => {
  const { status, page = 1, pageSize = 10 } = req.query
  const connection = await pool.getConnection()

  try {
    let countSql = 'SELECT COUNT(*) as total FROM drugorder'
    let dataSql = 'SELECT * FROM drugorder'
    const params = []

    if (status !== undefined && status !== '') {
      countSql += ' WHERE status = ?'
      dataSql += ' WHERE status = ?'
      params.push(status)
    }

    const countResult = await connection.query(countSql, params)
    const total = countResult[0].total

    dataSql += ' ORDER BY created_at DESC LIMIT ? OFFSET ?'
    const offset = (parseInt(page) - 1) * parseInt(pageSize)
    params.push(parseInt(pageSize), offset)

    const result = await connection.query(dataSql, params)
    
    const orderNos = result.map(order => order.order_no)
    
    if (orderNos.length > 0) {
      const placeholders = orderNos.map(() => '?').join(',')
      const itemsSql = `SELECT * FROM drugOrder_info WHERE order_no IN (${placeholders})`
      const itemsResult = await connection.query(itemsSql, orderNos)
      
      const orderItemsMap = {}
      itemsResult.forEach(item => {
        if (!orderItemsMap[item.order_no]) {
          orderItemsMap[item.order_no] = []
        }
        orderItemsMap[item.order_no].push({
          id: item.drug_code,
          drug_code: item.drug_code,
          name: item.drug_name || '',
          num: item.num,
          unit_price: item.unit_price,
          specification: item.specification,
          manufacturer: item.manufacturer,
          image_url: item.image_url,
          comment: item.comment,
          description: item.description,
        })
      })

      const ordersWithItems = result.map(order => ({
        ...order,
        items: orderItemsMap[order.order_no] || [],
      }))

      res.send({
        code: 200,
        msg: '获取成功',
        list: ordersWithItems,
        total,
      })
    } else {
      res.send({
        code: 200,
        msg: '获取成功',
        list: [],
        total: 0,
      })
    }
  } catch (err) {
    console.error('获取订单列表失败:', err)
    res.send({ code: 500, msg: '获取订单列表失败' })
  } finally {
    connection.release()
  }
}

exports.shipOrder = async (req, res) => {
  const { orderNo, expressCompany, expressNo } = req.body
  const connection = await pool.getConnection()

  try {
    const updateSql = `
      UPDATE drugorder 
      SET status = '2', 
          express_company = ?, 
          express_no = ?, 
          ship_time = ?
      WHERE order_no = ?
    `
    
    const shipTime = formatDateTime(new Date())
    await connection.query(updateSql, [expressCompany, expressNo, shipTime, orderNo])

    res.send({ code: 200, msg: '发货成功' })
  } catch (err) {
    console.error('发货失败:', err)
    res.send({ code: 500, msg: '发货失败' })
  } finally {
    connection.release()
  }
}
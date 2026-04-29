const pool = require('../config/database');
const OrderGenerator = require('../utils/orderGenerator');
const formatDateTime = require('../utils/formatTime');

exports.generateOrder = (req,res) =>{
    const orderNo = OrderGenerator();
    const createTime = formatDateTime(new Date());
    res.send({ code: 200, message: '订单生成成功', data: { orderNo, createTime } })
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
      'INSERT INTO drugOrder_info (order_no,drug_code,drug_name,num,unit_price,specification,manufacturer,image_url,comment,description) VALUES (?,?,?,?,?,?,?,?,?,?)'

    for (const item of selectedMedicines || []) {
      await connection.query(insertItemSql, [
        orderNo,
        item.id,
        item.name || item.drug_name || '',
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

    res.send({ code: 200, message: '订单创建成功', data: { orderNo } })
  } catch (err) {
    await connection.rollback()
    console.log(err)
    res.send({ code: 200, message: '订单创建失败' })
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

    const [countRows] = await connection.query(countSql, params)
    const total = countRows[0].total

    dataSql += ' ORDER BY created_at DESC LIMIT ? OFFSET ?'
    const offset = (parseInt(page) - 1) * parseInt(pageSize)
    params.push(parseInt(pageSize), offset)

    const [rows] = await connection.query(dataSql, params)
    
    const orderNos = rows.map(order => order.order_no)
    
    if (orderNos.length > 0) {
      const placeholders = orderNos.map(() => '?').join(',')
      const itemsSql = `SELECT * FROM drugOrder_info WHERE order_no IN (${placeholders})`
      const [itemsRows] = await connection.query(itemsSql, orderNos)
      
      const orderItemsMap = {}
      itemsRows.forEach(item => {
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

      const ordersWithItems = rows.map(order => ({
        ...order,
        items: orderItemsMap[order.order_no] || [],
      }))

      res.send({
        code: 200,
        message: '获取成功',
        data: {
          list: ordersWithItems,
          total,
        }
      })
    } else {
      res.send({
        code: 200,
        message: '获取成功',
        data: {
          list: [],
          total: 0,
        }
      })
    }
  } catch (err) {
    console.error('获取订单列表失败:', err)
    res.send({ code: 200, message: '获取订单列表失败' })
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

    res.send({ code: 200, message: '发货成功' })
  } catch (err) {
    console.error('发货失败:', err)
    res.send({ code: 200, message: '发货失败' })
  } finally {
    connection.release()
  }
}

// 模拟支付药品订单
exports.payOrder = async (req, res) => {
  const { orderNo } = req.body
  const connection = await pool.getConnection()

  try {
    // 检查订单是否存在且状态为待支付
    const [orderRows] = await connection.query(
      'SELECT order_no, status FROM drugorder WHERE order_no = ?',
      [orderNo]
    )

    if (orderRows.length === 0) {
      return res.send({ code: 404, message: '订单不存在' })
    }

    const order = orderRows[0]
    if (order.status !== 0 && order.status !== '0') {
      return res.send({ code: 400, message: '订单状态不允许支付' })
    }

    // 更新订单状态为已支付(1)，并记录支付时间
    const payTime = formatDateTime(new Date())
    await connection.query(
      'UPDATE drugorder SET status = 1, pay_time = ? WHERE order_no = ?',
      [payTime, orderNo]
    )

    res.send({
      code: 200,
      message: '支付成功',
      data: { orderNo, status: 1, payTime }
    })
  } catch (err) {
    console.error('模拟支付失败:', err)
    res.send({ code: 500, message: '支付失败' })
  } finally {
    connection.release()
  }
}

// 用户申请取消订单
exports.cancelOrder = async (req, res) => {
  const { orderNo, orderType } = req.body
  const { user_id } = req.auth
  const connection = await pool.getConnection()

  try {
    // 查询订单是否存在
    const [orderRows] = await connection.query(
      'SELECT order_no, status, user_id FROM drugorder WHERE order_no = ?',
      [orderNo]
    )

    if (orderRows.length === 0) {
      return res.send({ code: 404, message: '订单不存在' })
    }

    const order = orderRows[0]

    // 校验是否为自己的订单
    if (user_id && order.user_id !== user_id) {
      return res.send({ code: 403, message: '无权操作该订单' })
    }

    const status = String(order.status)
    // 只允许待付款(0)、待发货(1)、待收货(2)、已完成(3)的订单申请取消
    if (!['0', '1', '2', '3'].includes(status)) {
      return res.send({ code: 400, message: '当前订单状态不允许申请取消' })
    }

    // 待付款订单直接取消，无需审核
    if (status === '0') {
      await connection.query(
        `UPDATE drugorder SET status = '-1' WHERE order_no = ?`,
        [orderNo]
      )
      return res.send({
        code: 200,
        message: '订单已取消',
        data: { orderNo, status: '-1' }
      })
    }

    // 已支付订单进入取消审核流程
    const cancelRequestTime = formatDateTime(new Date())
    await connection.query(
      `UPDATE drugorder 
       SET previous_status = status,
           status = '-2',
           cancel_request_time = ?
       WHERE order_no = ?`,
      [cancelRequestTime, orderNo]
    )

    res.send({
      code: 200,
      message: '取消申请已提交，请等待管理员审核',
      data: { orderNo, status: '-2', cancelRequestTime }
    })
  } catch (err) {
    console.error('申请取消订单失败:', err)
    res.send({ code: 500, message: '申请取消订单失败' })
  } finally {
    connection.release()
  }
}

// 管理端：获取取消申请列表
exports.getCancelRequests = async (req, res) => {
  const { page = 1, pageSize = 10 } = req.query
  const connection = await pool.getConnection()

  try {
    const countSql = `SELECT COUNT(*) as total FROM drugorder WHERE status = '-2'`
    const dataSql = `
      SELECT 
        o.*,
        u.username as user_name,
        u.mobile as user_phone
      FROM drugorder o
      LEFT JOIN users u ON o.user_id = u.user_id
      WHERE o.status = '-2'
      ORDER BY o.cancel_request_time DESC
      LIMIT ? OFFSET ?
    `

    const [countRows] = await connection.query(countSql)
    const total = countRows[0].total

    const offset = (parseInt(page) - 1) * parseInt(pageSize)
    const [rows] = await connection.query(dataSql, [parseInt(pageSize), offset])

    const orderNos = rows.map(order => order.order_no)

    if (orderNos.length > 0) {
      const placeholders = orderNos.map(() => '?').join(',')
      const itemsSql = `SELECT * FROM drugOrder_info WHERE order_no IN (${placeholders})`
      const [itemsRows] = await connection.query(itemsSql, orderNos)

      const orderItemsMap = {}
      itemsRows.forEach(item => {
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

      const ordersWithItems = rows.map(order => ({
        ...order,
        orderType: 'drug',
        items: orderItemsMap[order.order_no] || [],
      }))

      res.send({
        code: 200,
        message: '获取成功',
        data: {
          list: ordersWithItems,
          total,
        }
      })
    } else {
      res.send({
        code: 200,
        message: '获取成功',
        data: {
          list: [],
          total: 0,
        }
      })
    }
  } catch (err) {
    console.error('获取取消申请列表失败:', err)
    res.send({ code: 500, message: '获取取消申请列表失败' })
  } finally {
    connection.release()
  }
}

// 管理端：同意取消订单
exports.approveCancel = async (req, res) => {
  const { orderNo } = req.body
  const connection = await pool.getConnection()

  try {
    const [orderRows] = await connection.query(
      'SELECT order_no, status, previous_status FROM drugorder WHERE order_no = ?',
      [orderNo]
    )

    if (orderRows.length === 0) {
      return res.send({ code: 404, message: '订单不存在' })
    }

    const order = orderRows[0]
    if (String(order.status) !== '-2') {
      return res.send({ code: 400, message: '该订单不在取消申请中' })
    }

    await connection.query(
      `UPDATE drugorder 
       SET status = '-1',
           previous_status = NULL,
           cancel_request_time = NULL
       WHERE order_no = ?`,
      [orderNo]
    )

    res.send({
      code: 200,
      message: '已同意取消订单',
      data: { orderNo, status: '-1' }
    })
  } catch (err) {
    console.error('同意取消订单失败:', err)
    res.send({ code: 500, message: '同意取消订单失败' })
  } finally {
    connection.release()
  }
}

// 管理端：拒绝取消订单
exports.rejectCancel = async (req, res) => {
  const { orderNo } = req.body
  const connection = await pool.getConnection()

  try {
    const [orderRows] = await connection.query(
      'SELECT order_no, status, previous_status FROM drugorder WHERE order_no = ?',
      [orderNo]
    )

    if (orderRows.length === 0) {
      return res.send({ code: 404, message: '订单不存在' })
    }

    const order = orderRows[0]
    if (String(order.status) !== '-2') {
      return res.send({ code: 400, message: '该订单不在取消申请中' })
    }

    // 恢复原状态
    const previousStatus = order.previous_status || '1'
    await connection.query(
      `UPDATE drugorder 
       SET status = ?,
           previous_status = NULL,
           cancel_request_time = NULL
       WHERE order_no = ?`,
      [previousStatus, orderNo]
    )

    res.send({
      code: 200,
      message: '已拒绝取消申请，订单恢复正常状态',
      data: { orderNo, status: previousStatus }
    })
  } catch (err) {
    console.error('拒绝取消订单失败:', err)
    res.send({ code: 500, message: '拒绝取消订单失败' })
  } finally {
    connection.release()
  }
}

// 申请退款
exports.applyRefund = async (req, res) => {
  const { orderNo, refundType } = req.body
  const connection = await pool.getConnection()

  try {
    const [orderRows] = await connection.query(
      'SELECT order_no, status FROM drugorder WHERE order_no = ?',
      [orderNo]
    )

    if (orderRows.length === 0) {
      return res.send({ code: 404, message: '订单不存在' })
    }

    const order = orderRows[0]
    const status = String(order.status)
    if (!['1', '2', '3'].includes(status)) {
      return res.send({ code: 400, message: '当前订单状态不允许申请退款' })
    }

    const refundTime = formatDateTime(new Date())
    await connection.query(
      `UPDATE drugorder 
       SET refund_type = ?, refund_status = '1', refund_time = ? 
       WHERE order_no = ?`,
      [refundType, refundTime, orderNo]
    )

    res.send({
      code: 200,
      message: '退款申请已提交，请等待审核',
      data: { orderNo, refundType, refundStatus: '1', refundTime }
    })
  } catch (err) {
    console.error('退款申请失败:', err)
    res.send({ code: 500, message: '退款申请失败' })
  } finally {
    connection.release()
  }
}